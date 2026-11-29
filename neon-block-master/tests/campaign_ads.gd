extends SceneTree
const SDKFixtures = preload("res://tests/v2.gd")
var checks := 0
var failures := 0
var main
func check(value: bool, description: String) -> void:
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL CAMPAIGN ADS: "+description)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	await process_frame
	var store=root.get_node("Store")
	var ads=root.get_node("Ads")
	var config=root.get_node("AppConfig")
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1).timeout
	var old_loader=RewardedAdLoader._plugin
	var old_reward=RewardedAd._plugin
	var previous_adapter=ads.adapter
	var sdk=SDKFixtures.RewardProbe.new()
	RewardedAdLoader._plugin=sdk
	RewardedAd._plugin=sdk
	for scenario in ["close","show_failure","earned"]:
		store.data=store.defaults()
		main.start_campaign(2)
		main.apply_move(0,Vector2i(0,5));main.apply_move(1,Vector2i(0,0));main.apply_move(2,Vector2i(2,2))
		var before=main.model.snapshot()
		var adapter=load("res://tests/reward_retry_probe.gd").new()
		adapter.initialized=true
		adapter.consent_ready=true
		ads.adapter=adapter
		ads.last_reward=-10000
		ads.fullscreen=false
		adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
		adapter.reward_presented.connect(func():ads.reward_presented.emit())
		adapter.reward_failed.connect(func():ads.last_reward=ads.previous_reward_time)
		adapter.changed.connect(func():ads.availability_changed.emit())
		sdk.mode="offline"
		adapter.load_rewarded()
		for frame in 4: await process_frame
		main.update_campaign_reward_button()
		check(main.campaign_reward_button.disabled,"ad action disabled while offline")
		main.campaign_watch_ad()
		check(store.data.tester.rescue.clicks==0 and main.model.snapshot()==before,"unavailable ad cannot count a click or change run")
		sdk.mode=scenario
		adapter.retry()
		for frame in 4: await process_frame
		main.update_campaign_reward_button()
		check(not main.campaign_reward_button.disabled,"retry after network recovery enables only a loaded reward")
		before.campaign.rescue_ready_offer_seen=true
		main.campaign_watch_ad()
		for frame in 7: await process_frame
		var expected:=1 if scenario=="earned" else 0
		var expected_shown:=0 if scenario=="show_failure" else 1
		var counters:Dictionary=store.data.tester.rescue
		check(counters.offers==1 and counters.clicks==1 and counters.shown==expected_shown and counters.awarded==expected,"offer/click/actual SDK presentation/earned have separate truthful counters")
		check(not ads.fullscreen,"SDK close or failure releases fullscreen")
		if expected==1:
			check(main.screen=="game" and main.model.score==before.score and main.model.campaign.rescue_used,"earned resumes same score/run with one saved rescue")
			var attempt:String=main.model.campaign.attempt
			store.load_data()
			check(not store.claim_campaign_rescue(attempt),"duplicate award after disk reload is rejected")
			main.model.moves=int(main.model.campaign.limit)
			main.campaign_failure()
			check(store.data.tester.rescue.offers==1 and main.model.campaign.rescue_used,"second failure does not offer another ad rescue")
		else:
			check(main.screen=="campaign_rescue" and main.model.snapshot()==before,"close without earned or show failure keeps failed run unchanged")
			check(not store.data.campaign.session.campaign.rescue_used,"close/show failure does not consume rescue")
		if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
		adapter.free()
		ads.adapter=null
		for frame in 4: await process_frame
	ads.adapter=previous_adapter
	RewardedAdLoader._plugin=old_loader
	RewardedAd._plugin=old_reward
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	print("CAMPAIGN ADS FIXTURE CHECKS: %d passed; %d failures" % [checks-failures,failures])
	quit(0 if failures==0 else 1)
