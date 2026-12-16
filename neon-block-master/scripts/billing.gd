extends Node
## Only the Android bridge verifies Play-signed purchases. Desktop never simulates payment.
signal changed
signal message(code: String)
const Catalog := preload("res://scripts/product_catalog.gd")
const PLUS := Catalog.PLUS
const PACK := Catalog.RESCUE
const TACTICAL := Catalog.TACTICAL
var active_product := ""
var native: Object
var products: Dictionary = {}
var state := "starting"
var busy := false
var configured := false
var pending := false
var restoring := false
var ownership_known := false

func _ready() -> void:
	call_deferred("initialize")

func initialize() -> void:
	if native!=null: return
	var config = JSON.parse_string(FileAccess.get_file_as_string("res://assets/billing_config.json"))
	configured = config is Dictionary and not str(config.get("public_key_base64","")).strip_edges().is_empty()
	if OS.get_name()!="Android":
		state = "android_only"
	elif not configured:
		state = "configuration_required"
	elif not Engine.has_singleton("NeonBilling"):
		state = "unavailable"
	else:
		native = Engine.get_singleton("NeonBilling")
		native.connect("billing_event",_native_event)
		native.start(str(config.public_key_base64))
	changed.emit()

func price(id: String) -> String:
	return str(products.get(id,{}).get("price",""))

func available(id: String) -> bool:
	return AppConfig.feature("play_offers") and native!=null and state=="ready" and not busy and products.has(id) and not price(id).is_empty()

func purchase(id: String, gate: RefCounted, answer: String) -> bool:
	if not available(id) or not Catalog.PRODUCTS.has(id): return false
	if gate==null or not gate.accept(answer): return false
	if id==PLUS and Store.data.neon_plus: return false
	busy = true
	active_product=id
	Analytics.record("purchase_started",{"product":id})
	Store.purchase_metric(id,"checkout");Store.save()
	changed.emit()
	native.buy(id)
	return true

func refresh_catalog() -> void:
	if native==null: return
	native.restore()

func restore() -> void:
	if native==null:
		message.emit(state)
		return
	restoring = true
	native.restore()

func _native_event(payload: String) -> void:
	var event = JSON.parse_string(payload)
	if not event is Dictionary: return
	match event.get("type",""):
		"connected":
			ownership_known=false
			state = "ready"
		"catalog":
			products.clear()
			for product in event.get("products",[]):
				if product is Dictionary and Catalog.PRODUCTS.has(product.get("id","")) and product.get("price","") is String:
					products[product.id] = product
		"verified":
			var id: String = str(event.get("id",""))
			var receipt: String = str(event.get("receipt",""))
			var already_delivered: bool = receipt in Store.data.billing_receipts
			# Save the entitlement and receipt atomically BEFORE asking Play to consume/ack.
			if Store.apply_verified_purchase(id,receipt):
				native.finish(receipt)
				if not already_delivered:
					Analytics.record("purchase_success",{"product":id})
					message.emit("delivered")
			else:
				busy = false
				message.emit("save_failed")
		"ownership":
			ownership_known=true
			# A successful authoritative query can revoke a refunded permanent product.
			# Offline/error responses never remove a cached entitlement.
			if event.get("plus",true)==false: Store.revoke_neon_plus()
			if event.get("permanent") is Array: Store.reconcile_cosmetic_purchases(event.permanent)
			pending = event.get("pending",false)==true
			busy = false
			if restoring: message.emit("restored")
			restoring = false
		"settled":
			busy = false
			pending = false
		"pending":
			busy = false
			pending = true
			if not active_product.is_empty():
				Store.purchase_metric(active_product,"pending")
				Store.save()
				active_product = ""
			message.emit("pending")
		"cancelled":
			if not active_product.is_empty():
				Analytics.record("purchase_cancelled",{"product":active_product})
				Store.purchase_metric(active_product,"cancelled")
				Store.save()
			active_product=""
			busy = false
			message.emit("cancelled")
		"error":
			busy = false
			restoring = false
			var code: String = str(event.get("code","unavailable"))
			if code in ["configuration_required","disconnected"]: state = code
			message.emit(code)
	changed.emit()

func automatic_entitlement_ready() -> bool:
	# A cold Android install must not show automatic ads to an owner before Play answers.
	return OS.get_name()!="Android" or not configured or ownership_known
