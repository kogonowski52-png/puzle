extends "res://tests/monetization.gd"
func fail_level_four() -> void:
	main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
func retry_context(mode:String,level:=0) -> Dictionary:
	return {"boundary":"campaign_retry" if mode=="campaign" else mode+"_retry","source_level":level,"next_level":level,"next_mode":mode}
func run() -> void:
	await process_frame
	store=root.get_node("Store");ads=root.get_node("Ads");store.data=store.defaults()
	ads.automatic_limits = ads.Policy.LEGACY_LIMITS.duplicate()
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await create_timer(1).timeout
	var old_auto=InterstitialAd._plugin;var old_reward=RewardedAd._plugin;var old_loader=RewardedAdLoader._plugin;var old_adapter=ads.adapter
	InterstitialAd._plugin=native_auto;RewardedAd._plugin=native_reward;RewardedAdLoader._plugin=native_reward
	adapter=load("res://tests/reward_retry_probe.gd").new();adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true;ads.adapter=adapter
	adapter.interstitial_presented.connect(ads._automatic_was_presented)
	adapter.reward_presented.connect(func():ads.reward_presented.emit())
	adapter.reward_failed.connect(func():ads.last_reward=ads.previous_reward_time)
	adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	# Exact reported case: real level 4 moves lose twice, no direct completion counter edits.
	var quick_started:int=Time.get_ticks_msec()
	main.start_campaign(4);var first:String=main.run_key();fail_level_four()
	check(main.screen=="campaign_rescue" and store.data.monetization.completed==0,"failed attempt waits for restart-versus-continue choice")
	preload_auto(31);main.result_next("campaign",4)
	check(main.screen=="game" and main.model.campaign.level==4 and main.run_key()!=first,"first loss restarts the same level immediately")
	check(store.data.monetization.completed==1 and native_auto.shows==0,"first finalized loss counts once and cannot meet two-run threshold")
	var second:String=main.run_key();fail_level_four()
	store.save();store.load_data();main.play_campaign()
	check(main.run_key()==second and main.screen=="campaign_rescue" and store.data.monetization.active_seconds<60,"failed same-level save survives reload without waiting for time")
	main.result_next("campaign",4);await frames()
	check(ads.fullscreen and main.screen=="ad_transition" and native_auto.shows==1,"second same-level loss in less than 60 seconds shows only at Restart")
	var quick_elapsed:int=Time.get_ticks_msec()-quick_started
	check(quick_elapsed<60000,"two losses and automatic show path complete under 60 seconds of actual wall time")
	print("QUICK RETRY ACTUAL ELAPSED MS: ",quick_elapsed)
	check(store.data.monetization.completed==0 and store.data.monetization.active_seconds==0,"confirmed SDK show resets both thresholds")
	check(store.data.monetization.metrics.automatic==1,"duplicate showed callbacks record one automatic impression")
	var starts:int=int(store.data.tester.levels["4"].starts)
	main.result_next("campaign",4);main.campaign_next(5)
	check(int(store.data.tester.levels["4"].starts)==starts,"double clicks cannot start a board under the fullscreen ad")
	main._process(300);native_auto.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==4 and main.run_key()!=second,"close returns to a fresh attempt of the exact selected level")
	check(int(store.data.tester.levels["4"].starts)==starts+1 and store.data.monetization.completed==0,"duplicate dismiss starts exactly once and does not recount old run after reset")
	store.save();store.load_data();store.record_completed_run(second)
	check(store.data.monetization.completed==0,"durable completion deduplication survives save and fullscreen reset")
	# Rewarded continuation is mutually exclusive with automatic restart.
	main._process(.1);fail_level_four();var continued:String=main.run_key()
	store.data.monetization.completed=2;preload_auto(32);native_reward.mode="earned";ads.last_reward=-10000;adapter.load_rewarded();await frames()
	main.campaign_watch_ad();await frames()
	check(main.screen=="game" and main.run_key()==continued and main.model.campaign.rescue_used,"earned continuation resumes same attempt instead of starting a new one")
	check(native_auto.shows==1 and store.data.monetization.completed==0 and store.data.monetization.active_seconds<1,"rewarded path never emits automatic and its actual show resets the common gate")
	check(not continued in store.data.monetization.completed_ids,"continuation did not finalize the failed attempt")
	# Offline/no cached ad: no wait, no reset, later readiness does not interrupt play.
	ads.session_automatic=0;store.data.monetization.daily_automatic=0
	main.start_campaign(4);main._process(.1);fail_level_four();store.data.monetization.completed=1
	adapter.interstitial.destroy();adapter.interstitial=null
	main.result_next("campaign",4)
	check(main.screen=="game" and store.data.monetization.completed==2 and store.data.monetization.active_seconds<60,"uncached/offline ad skips immediately without resetting counters")
	check(ads.last_automatic_skip.contains("AdMob"),"not-ready skip has a concrete diagnostic reason")
	preload_auto(33);await frames()
	check(not ads.fullscreen and native_auto.shows==1,"late preload cannot appear on a running board")
	# SDK failed-to-show: release once and retain both gates plus exact SDK error.
	fail_level_four();native_auto.mode="failure";main.result_next("campaign",4);await frames()
	check(main.screen=="game" and not ads.fullscreen and store.data.monetization.completed==3,"failed show starts selected attempt and retains completion count")
	check(ads.last_automatic_skip.contains("com.google.android.gms.ads") and ads.last_automatic_skip.contains("0") and ads.last_automatic_skip.contains("SHOW_FAILURE_FIXTURE"),"status retains domain, code and message of failed automatic show")
	check(store.data.monetization.active_seconds<60 and store.data.monetization.reservations.is_empty(),"failed show neither resets active clock nor consumes a daily reservation")
	# Classic and Time Attack both use the same genuine result -> retry path.
	native_auto.mode="hold"
	for mode in ["classic","time"]:
		ads.session_automatic=0;store.data.monetization.daily_automatic=0;store.data.monetization.completed=1;store.data.monetization.active_seconds=0
		main.new_game(mode);main._process(.1);main.model.cells.fill(1)
		if mode=="time": main.model.remaining=0;main.finish()
		else: main.no_moves()
		preload_auto(40 if mode=="classic" else 41);main.result_next(mode);await frames()
		check(ads.fullscreen and main.screen=="ad_transition",mode+" result retry uses shared two-run gate with no time minimum")
		native_auto.close();await frames()
		check(main.screen=="game" and main.model.mode==mode and not main.model.ended and store.data.monetization.completed==0,mode+" dismissal starts once without recounting source attempt")
		check(store.data.monetization.followup.mode==mode and store.data.monetization.followup.run==main.run_key(),mode+" first-move attribution binds to correct destination mode")
	# Cold launch cannot lose the pending completion when a player starts again.
	main.start_campaign(4);fail_level_four();var cold_key:String=main.run_key();store.save();main.model=null;store.load_data()
	var prior:int=int(store.data.monetization.completed);main.start_campaign(4)
	check(cold_key in store.data.monetization.completed_ids and store.data.monetization.completed==prior+1,"a chosen fresh start finalizes a saved failure after cold launch")
	main.new_game("classic");main.model.cells.fill(1);main.no_moves();main.finish();var cold_classic:String=main.run_key();store.save();main.model=null;store.load_data()
	prior=int(store.data.monetization.completed);main.new_game("classic")
	check(cold_classic in store.data.monetization.completed_ids and store.data.monetization.completed==prior+1,"saved Classic result is counted exactly once when starting after cold launch")
	# A per-board durable marker also protects old saved results after ledger trimming.
	main.model.cells.fill(1);main.no_moves();main.finish();main.finalize_departed_run()
	var archived=main.model.snapshot();store.data.monetization.completed_ids=[];store.reset_fullscreen_gate()
	main.finalize_departed_run(Board.restore(archived))
	check(store.data.monetization.completed==0,"saved result remains finalized even after the bounded dedup ledger is trimmed")
	archived["completion_recorded"]="true"
	check(Board.restore(archived)==null,"invalid completion marker is rejected without trusting malformed saves")
	# Tutorial and entitlement exclusions override a ready cache and thresholds.
	eligible_state();preload_auto(42);var before:int=native_auto.shows
	store.data.tutorial_done=false;main.start_campaign(1);main.campaign_failure();main.result_next("campaign",1)
	check(main.screen=="game" and native_auto.shows==before and ads.last_automatic_skip.contains("samouczek"),"tutorial retry stays automatic-ad-free")
	store.data.tutorial_done=true;store.data.neon_plus=true;main.start_campaign(4);fail_level_four();eligible_state();main.result_next("campaign",4)
	check(main.screen=="game" and native_auto.shows==before and ads.last_automatic_skip=="Neon Plus","Neon Plus skips automatic retry with explicit reason")
	store.data.neon_plus=false;ads.session_automatic=0;store.data.monetization.daily_automatic=0
	# After the actual tutorial, levels 2 and 3 follow the same ordinary policy.
	for early in [2,3]:
		store.data.monetization.completed=1;store.data.monetization.active_seconds=0
		preload_auto(50+early);main.start_campaign(early);main.campaign_failure();main.result_next("campaign",early);await frames()
		check(ads.fullscreen,"post-tutorial early level "+str(early)+" follows ordinary two-run policy")
		native_auto.close();await frames()
	# No hidden 60/120 second or recent-reward delay; all modes use the same policy.
	eligible_state();preload_auto(60);ads.last_reward=Time.get_ticks_msec()/1000;store.data.monetization.active_seconds=0
	var called:={"n":0};ads.transition(func():called.n+=1,retry_context("campaign",4));await frames()
	check(ads.fullscreen and called.n==0,"zero active seconds and recent rewarded timestamp do not add an automatic cooldown")
	native_auto.close();await frames()
	check(called.n==1,"zero-time automatic advances selected destination exactly once")
	check(ads.details_text().contains(str(ProjectSettings.get_setting("application/config/version"))) and ads.automatic_status_text().contains("Próg czasu wyłączony") and ads.details_text().contains("Rewarded"),"diagnostics identify new version and disabled time threshold")
	check(ads.automatic_status_text().contains("/4") and ads.automatic_status_text().contains("/8"),"status exposes both automatic budgets")
	# Old saved skip reasons must not falsely report a time requirement after updating.
	store.data.monetization.erase("crystal_limits");store.data.monetization.last_skip="za mało czasu / not enough active time";var kept_coins:int=int(store.data.coins);store.save();store.load_data()
	check(not ads.last_automatic_skip.contains("za mało czasu") and store.data.coins==kept_coins,"upgrade removes stale time skip without changing progress")
	# Two real authored early-level wins now use ordinary rules after the tutorial.
	main.menu();main.model=null;store.data=store.defaults();ads.session_automatic=0;preload_auto(70)
	main.start_campaign(1)
	check(not store.data.tutorial_done,"fresh campaign begins with actual tutorial active")
	for level in [1,2]:
		for move in main.Campaign.definition(level).solution:
			main.apply_move(int(move.slot),Vector2i(int(move.at[0]),int(move.at[1])))
		await create_timer(.42).timeout
		check(main.screen=="campaign_result" and store.data.tutorial_done,"authored level "+str(level)+" wins with tutorial completed")
		main.campaign_next(level+1);await frames()
		if level==1: check(main.screen=="game" and main.model.campaign.level==2 and not ads.fullscreen,"first tutorial win proceeds to level 2 without automatic")
		else: check(main.screen=="ad_transition" and ads.fullscreen,"second win opens automatic before level 3, no three-level exemption")
	native_auto.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==3,"early-level automatic close starts level 3 exactly once")
	if adapter.interstitial!=null: adapter.interstitial.destroy();adapter.interstitial=null
	drop_reward();adapter.free();ads.adapter=old_adapter;InterstitialAd._plugin=old_auto;RewardedAd._plugin=old_reward;RewardedAdLoader._plugin=old_loader
	adapter=null;native_auto=null;native_reward=null
	for frame in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	print("AUTO RETRY CHECKS: %d passed; %d failures" % [checks-failures,failures]);quit(0 if failures==0 else 1)
