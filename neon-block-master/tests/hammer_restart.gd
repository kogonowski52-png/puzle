extends SceneTree
const Fixtures = preload("res://tests/v2.gd")
const Board = preload("res://scripts/board.gd")
var checks := 0
var failures := 0
var main
func check(value: bool, message: String) -> void:
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL HAMMER RESTART: "+message)
func _initialize() -> void: call_deferred("run")
func wait_frames() -> void:
	for frame in 7: await process_frame
func free_button() -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text=="Zagraj ponownie za darmo": return node
	return null
func run() -> void:
	await process_frame
	var store=root.get_node("Store")
	var ads=root.get_node("Ads")
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1).timeout
	var old_adapter=ads.adapter
	var old_loader=RewardedAdLoader._plugin
	var old_reward=RewardedAd._plugin
	var sdk=Fixtures.RewardProbe.new()
	RewardedAdLoader._plugin=sdk;RewardedAd._plugin=sdk
	for scenario in ["offline","close","show_failure","earned"]:
		store.data=store.defaults()
		store.data.boosts.hammer=7
		store.data.neon_plus=true;store.data.ad_free=true
		var adapter=load("res://tests/reward_retry_probe.gd").new()
		adapter.initialized=true;adapter.consent_ready=true
		ads.adapter=adapter;ads.last_reward=-10000;ads.fullscreen=false
		adapter.changed.connect(func():ads.availability_changed.emit())
		adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
		adapter.reward_presented.connect(func():ads.reward_presented.emit())
		adapter.reward_failed.connect(func():ads.last_reward=ads.previous_reward_time)
		sdk.mode="earned";adapter.load_rewarded();await wait_frames()
		main.start_campaign(4)
		main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
		check(main.screen=="campaign_rescue" and not main.model.campaign.rescue_used,"level 4 first failure offers only continuation")
		main.campaign_watch_ad();await wait_frames()
		check(main.screen=="game" and main.model.campaign.rescue_used,"earned continuation restores original level-4 attempt")
		if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
		sdk.mode="offline";adapter.load_rewarded();await wait_frames()
		main.apply_move(0,Vector2i(0,1));main.apply_move(1,Vector2i(7,7));main.apply_move(2,Vector2i(4,7))
		check(main.screen=="campaign_rescue" and main.model.campaign.rescue_used,"three actual moves lose level 4 after its rescue")
		check(main.campaign_reward_button.text=="▶ Zacznij z młotkiem 3×3" and main.campaign_reward_button.disabled,"one hammer offer stays disabled without a loaded ad")
		check(store.data.tester.hammer_restart.offers==0,"offline offer does not count as an available impression")
		check(free_button()!=null and not free_button().disabled,"free restart is always available")
		var source_attempt:String=main.model.campaign.attempt
		var failed=main.model.snapshot()
		main.campaign_watch_ad()
		check(store.data.tester.hammer_restart.clicks==0,"offline click cannot start reward or change counters")
		if scenario=="offline":
			free_button().pressed.emit()
			check(main.screen=="game" and main.model.moves==0 and main.model.campaign.bonus_hammer==0,"offline free restart starts immediately without bonus")
			check(not store.claim_campaign_hammer_restart(source_attempt),"late old reward cannot overwrite free restart")
		else:
			sdk.mode=scenario;ads.last_reward=-10000;adapter.retry();await wait_frames()
			check(not main.campaign_reward_button.disabled and store.data.tester.hammer_restart.offers==1,"network recovery loads and counts one available hammer offer")
			main.campaign_rescue_screen()
			check(store.data.tester.hammer_restart.offers==1,"rebuilding same ready offer does not inflate impressions")
			failed=main.model.snapshot()
			main.campaign_watch_ad();await wait_frames()
			var expected:=1 if scenario=="earned" else 0
			var metrics:Dictionary=store.data.tester.hammer_restart
			check(metrics.offers==1 and metrics.clicks==1 and metrics.shown==(0 if scenario=="show_failure" else 1) and metrics.awarded==expected,"hammer impressions, clicks, SDK shows and rewarded new attempts stay separate")
			check(store.data.tester.rescue.clicks==1 and store.data.tester.rescue.shown==1 and store.data.tester.rescue.awarded==1,"hammer events do not modify continuation metrics")
			if scenario=="earned":
				check(main.screen=="game" and main.model.campaign.attempt!=source_attempt and main.model.campaign.level==4 and main.model.moves==0 and main.model.score==0,"earned starts a fresh instance of the same level")
				var initial=Board.new();main.Campaign.begin(initial,4)
				check(main.model.cells==initial.cells and main.model.hand==initial.hand and main.model.campaign.collected==0,"new board, figures and goal match authored level 4")
				check(main.model.campaign.bonus_hammer==1 and store.data.boosts.hammer==7,"one scoped hammer is distinct from seven owned hammers")
				check(not store.claim_campaign_hammer_restart(source_attempt),"duplicate earned callback cannot grant twice")
				store.load_data();main.play_campaign()
				check(main.model.campaign.bonus_hammer==1 and not store.claim_campaign_hammer_restart(source_attempt),"restart persists bonus and receipt without granting again")
				main.select_hammer()
				check(main.hammer_aim and main.model.campaign.hammer_hint_seen and main.game_instruction.visible,"first use explains player-selected 3x3 area")
				var canceled:=InputEventScreenTouch.new()
				canceled.index=9;canceled.pressed=true
				canceled.position=main.stage.get_global_transform()*(main.view.ORIGIN+Vector2(3.5,5.5)*main.view.CELL)
				main._input(canceled)
				canceled.pressed=false;canceled.canceled=true;main._input(canceled)
				check(not main.hammer_touch and main.model.campaign.bonus_hammer==1,"cancelled tool gesture does not spend or leave an armed touch")
				main.use_hammer(Vector2i(-1,0));main.use_hammer(Vector2i(0,0))
				check(main.model.campaign.bonus_hammer==1,"outside or empty area does not consume bonus")
				main.use_hammer(Vector2i(3,5))
				check(main.model.campaign.bonus_hammer==0 and main.model.cells[5*8+3]==0 and main.model.campaign.collected==2,"chosen 3x3 clears cells and marked targets and spends exactly once")
				check(store.data.boosts.hammer==7 and main.model.moves==0 and main.model.score==0,"bonus use preserves purchased inventory, score and move budget")
				store.load_data();main.play_campaign()
				var after=main.model.snapshot();main.use_hammer(Vector2i(1,5))
				check(main.model.snapshot()==after and main.model.campaign.bonus_hammer==0,"consumed bonus cannot return after closing game")
			else:
				check(main.screen=="campaign_rescue" and main.model.snapshot()==failed,"close without earned or show failure leaves same failure screen")
				free_button().pressed.emit()
				check(main.screen=="game" and main.model.campaign.bonus_hammer==0,"free restart remains immediate after interrupted ad")
		check(store.data.boosts.hammer==7 and store.data.neon_plus,"all paths preserve owned inventory and Neon Plus")
		if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
		adapter.free();ads.adapter=null
		await wait_frames()
	# Existing 2.0 saves have neither trial bonus nor the new metric table.
	var old=store.defaults()
	old.boosts.hammer=7;old.neon_plus=true;old.coins=111;old.best.classic=987
	var old_board=Board.new();main.Campaign.begin(old_board,4);old_board.score=190
	old.campaign.session=old_board.snapshot()
	for field in ["bonus_hammer","hammer_hint_seen","hammer_offer_seen","rescue_ready_offer_seen"]: old.campaign.session.campaign.erase(field)
	old.tester.erase("hammer_restart");old.tester.rescue.erase("available_offers")
	var file=FileAccess.open(store.PATH,FileAccess.WRITE);file.store_string(JSON.stringify(old));file.close()
	store.load_data();main.play_campaign()
	check(main.model.mode=="campaign" and main.model.campaign.level==4 and main.model.score==190 and main.model.campaign.bonus_hammer==0,"existing 2.0 run migrates without fabricating a trial bonus")
	check(store.data.boosts.hammer==7 and store.data.neon_plus and store.data.coins==111 and store.data.best.classic==987,"existing 2.0 inventory, ownership, coins and records survive migration")
	ads.adapter=old_adapter;RewardedAdLoader._plugin=old_loader;RewardedAd._plugin=old_reward
	main.queue_free();root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	print("HAMMER RESTART CALLBACK CHECKS: %d passed; %d failures" % [checks-failures,failures])
	quit(0 if failures==0 else 1)
