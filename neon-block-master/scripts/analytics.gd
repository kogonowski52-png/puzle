extends Node

const PATH := "user://crystal-analytics.jsonl"
const EVENTS := [
	"first_open","tutorial_complete","level_start","level_complete","level_fail","session_start",
	"rewarded_offer","rewarded_completed","interstitial_impression","shop_open","product_view",
	"purchase_started","purchase_success","purchase_cancelled"
]
const DIMENSIONS := ["mode","level","placement","product"]
const MAX_BYTES := 262144

func start_session() -> void:
	if not FileAccess.file_exists(PATH) and not FileAccess.file_exists(PATH+".previous"):
		record("first_open")
	record("session_start")

func record(event: String, dimensions := {}) -> void:
	if not AppConfig.feature("local_analytics") or not event in EVENTS: return
	if FileAccess.file_exists(PATH):
		var existing := FileAccess.open(PATH,FileAccess.READ)
		if existing!=null and existing.get_length()>=MAX_BYTES:
			existing.close()
			if DirAccess.rename_absolute(PATH,PATH+".previous")!=OK: return
	var file := FileAccess.open(PATH,FileAccess.READ_WRITE if FileAccess.file_exists(PATH) else FileAccess.WRITE)
	if file==null: return
	var payload := {"event":event,"date":Store.today()}
	for field in DIMENSIONS:
		var value = dimensions.get(field)
		if value is int or (value is String and value.length()<=48 and value.is_valid_ascii_identifier()):
			payload[field] = value
	file.seek_end()
	file.store_line(JSON.stringify(payload))
