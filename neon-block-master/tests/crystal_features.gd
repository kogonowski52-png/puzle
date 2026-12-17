extends SceneTree

var checks := 0
var failures := 0
const Catalog = preload("res://scripts/product_catalog.gd")

func _initialize() -> void: call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL CRYSTAL: "+message)

func run() -> void:
	await create_timer(.2).timeout
	var store := root.get_node("Store")
	var ads := root.get_node("Ads")
	var billing := root.get_node("Billing")
	var config := root.get_node("AppConfig")
	store.data = store.defaults()
	var old: Dictionary = store.data.duplicate(true)
	old.erase("crystals")
	old.erase("crystal_progress")
	old.campaign.erase("stars")
	old.coins = 73
	var file := FileAccess.open(store.PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	store.load_data()
	check(store.data.coins==73 and store.data.crystals==0 and store.data.campaign.stars.is_empty(),"2.1 wallet and campaign migrate without changing balances")
	check(store.apply_verified_purchase("crystals_500","a".repeat(64)),"verified crystal pack saves")
	check(store.data.crystals==500 and store.data.coins==73,"paid balance is separate from coins")
	check(store.select_crystal_theme("prism") and store.data.crystals==0,"crystals unlock a permanent cosmetic")
	store.load_data()
	check(store.apply_verified_purchase("crystals_500","a".repeat(64)) and store.data.crystals==0,"replay after reload cannot regrant spent crystals")
	check(store.data.theme=="prism" and store.select_crystal_theme("prism"),"owned crystal theme persists and reselecting is free")
	check(not store.select_crystal_theme("sapphire"),"unowned Play entitlement cannot be equipped")
	check(store.apply_verified_purchase(Catalog.STARTER,"b".repeat(64)) and store.select_crystal_theme("sapphire"),"starter restores a permanent theme")
	store.reconcile_cosmetic_purchases([])
	check(store.data.theme=="neon" and "prism" in store.data.themes,"authoritative removal affects only the refunded Play theme")
	check(store.apply_verified_purchase(Catalog.STARTER,"b".repeat(64)) and "sapphire" in store.data.themes,"restored entitlement can be reapplied without a duplicate receipt")
	check(store.data.billing_receipts.size()==2,"restoring does not append another receipt")
	var rollback = load("res://tests/billing_failed_store.gd").new()
	rollback.data = rollback.defaults()
	check(not rollback.apply_verified_purchase("crystals_3500","c".repeat(64)) and rollback.data.crystals==0 and rollback.data.billing_receipts.is_empty(),"failed save rolls back crystals and receipt")
	rollback.free()
	billing._native_event(JSON.stringify({"type":"catalog","products":[{"id":"crystals_1200","price":"14,99 zł"}]}))
	check(billing.price("crystals_1200")=="14,99 zł" and not billing.available("crystals_1200"),"catalog price is accepted without pretending desktop can buy")

	for number in 5: store.record_completed_run("offline-test-"+str(number))
	store.record_completed_run("offline-test-4")
	check(store.data.crystal_progress.week_runs==5 and store.reward_ready("weekly"),"unique completed runs qualify for the weekly chest")
	var before: int = store.data.coins
	check(store.claim_progress_reward("weekly"),"weekly reward saves")
	store.load_data()
	check(not store.claim_progress_reward("weekly") and store.data.coins==before+60,"reloading cannot repeat the weekly reward")
	var date: String = store.today()
	check(store.claim_rewarded_chest(date),"earned chest commits once")
	check(not store.claim_rewarded_chest(date),"duplicate earned callbacks do not pay twice")
	store.load_data()
	check(not store.rewarded_chest_available(date),"today's chest stays closed after restart")
	store.data.login = "2999-01-01"
	check(store.login_reward()==0,"clock rollback cannot reopen a login reward")
	store.data.crystal_progress.week += 1
	check(not store.claim_progress_reward("weekly"),"clock rollback does not reopen weekly payout")

	var boundary := {"boundary":"campaign_win_next"}
	store.data.tutorial_done = true
	store.data.monetization.completed = 1
	store.data.monetization.active_seconds = 0.0
	check(not ads.automatic_eligible(boundary),"one completed run is below the automatic ad threshold")
	store.data.monetization.completed = 2
	check(ads.automatic_eligible(boundary),"two completed runs admit a natural break without a time threshold")
	check(not ads.automatic_eligible({"boundary":"active_play"}),"automatic ads cannot appear during play")
	ads.session_automatic = 3
	check(ads.automatic_eligible(boundary),"the fourth automatic ad of a session is eligible")
	ads.session_automatic = 4
	check(not ads.automatic_eligible(boundary),"automatic session cap is four")
	ads.session_automatic = 0
	store.data.monetization.daily_automatic = 7
	check(ads.automatic_eligible(boundary),"the eighth automatic ad of a day is eligible")
	store.data.monetization.daily_automatic = 8
	check(not ads.automatic_eligible(boundary),"automatic daily cap is eight")
	store.data.monetization.daily_automatic = 0
	config.features.automatic_ads = false
	check(not ads.automatic_eligible(boundary),"automatic feature can be turned off")
	config.features.automatic_ads = true
	store.data.neon_plus = true
	check(not ads.automatic_eligible(boundary),"Neon Plus takes precedence")
	var metrics := root.get_node("Analytics")
	config.features.local_analytics = false
	metrics.record("shop_open")
	check(not FileAccess.file_exists(metrics.PATH),"local analytics can be disabled")
	config.features.local_analytics = true
	metrics.start_session()
	metrics.record("purchase_started",{"product":"crystals_1200","receipt":"private"})
	var events := FileAccess.get_file_as_string(metrics.PATH)
	check("first_open" in events and "session_start" in events and "crystals_1200" in events and not "private" in events,"local analytics emits allowlisted fields and excludes receipts")
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	print("CRYSTAL FEATURE CHECKS: %d passed; %d failures" % [checks-failures,failures])
	quit(0 if failures==0 else 1)
