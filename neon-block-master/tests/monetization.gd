extends SceneTree
const Board=preload("res://scripts/board.gd")
const Policy=preload("res://scripts/ad_policy.gd")
const Fixtures=preload("res://tests/v2.gd")
var main
var store
var ads
var failures:=0
var checks:=0
class AutoSDK extends RefCounted:
	signal on_interstitial_ad_clicked(uid:int)
	signal on_interstitial_ad_dismissed_full_screen_content(uid:int)
	signal on_interstitial_ad_failed_to_show_full_screen_content(uid:int,error:Dictionary)
	signal on_interstitial_ad_impression(uid:int)
	signal on_interstitial_ad_showed_full_screen_content(uid:int)
	var mode:="hold"
	var shows:=0
	var current:=0
	func destroy(_uid): pass
	func show(uid):
		shows+=1;current=uid
		if mode=="failure": on_interstitial_ad_failed_to_show_full_screen_content.emit(uid,{"domain":"com.google.android.gms.ads","code":0,"message":"SHOW_FAILURE_FIXTURE","cause":{}})
		else:
			on_interstitial_ad_showed_full_screen_content.emit(uid)
			on_interstitial_ad_showed_full_screen_content.emit(uid)
	func close():
		on_interstitial_ad_dismissed_full_screen_content.emit(current)
		on_interstitial_ad_dismissed_full_screen_content.emit(current)
var native_auto=AutoSDK.new()
var native_reward=Fixtures.RewardProbe.new()
var adapter
func check(value:bool,message:String) -> void:
	checks+=1
	if not value: failures+=1;printerr("FAIL MONETIZATION: "+message)
func _initialize() -> void: call_deferred("run")
func frames() -> void:
	for frame in 9: await process_frame
func context(level:=4) -> Dictionary: return {"boundary":"campaign_win_next","source_level":level,"next_level":level+1}
func eligible_state() -> void:
	store.data.monetization.active_seconds=0.0;store.data.monetization.completed=2;store.data.tutorial_done=true
func preload_auto(uid:=1) -> void:
	if adapter.interstitial!=null: adapter.interstitial.destroy()
	adapter.interstitial=InterstitialAd.new(uid)
func drop_reward() -> void:
	if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
func run() -> void:
	await process_frame
	store=root.get_node("Store");ads=root.get_node("Ads")
	store.data=store.defaults()
	ads.automatic_limits = ads.Policy.LEGACY_LIMITS.duplicate()
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
	await create_timer(1).timeout
	var old_auto=InterstitialAd._plugin;var old_reward=RewardedAd._plugin;var old_loader=RewardedAdLoader._plugin;var old_adapter=ads.adapter
	InterstitialAd._plugin=native_auto;RewardedAd._plugin=native_reward;RewardedAdLoader._plugin=native_reward
	adapter=load("res://tests/reward_retry_probe.gd").new()
	adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true
	ads.adapter=adapter;ads.session_automatic=0;ads.fullscreen=false
	adapter.changed.connect(func():ads.availability_changed.emit())
	adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	adapter.interstitial_presented.connect(ads._automatic_was_presented)
	adapter.reward_presented.connect(func():ads.reward_presented.emit())
	adapter.reward_failed.connect(func():ads.last_reward=ads.previous_reward_time)
	# No minimum time; only the actual tutorial and Plus suppress eligible boundaries.
	eligible_state()
	check(ads.automatic_eligible(context()),"two completions at zero active seconds allow an eligible victory boundary")
	store.data.monetization.completed=1
	check(not ads.automatic_eligible(context()),"one completed run is insufficient")
	eligible_state()
	for elapsed in [0.0,0.01,59.99,60.0,119.99,120.0]:
		store.data.monetization.active_seconds=elapsed
		check(ads.automatic_eligible(context()),"automatic eligibility is independent of former 60/120 second thresholds at "+str(elapsed))
	store.data.tutorial_done=false
	check(not ads.automatic_eligible(context()),"actual tutorial remains protected regardless of the level")
	eligible_state()
	for level in [1,2,3]: check(ads.automatic_eligible(context(level)),"completed tutorial allows ordinary rules on early campaign level "+str(level))
	store.data.neon_plus=true
	check(not ads.automatic_eligible(context()),"Neon Plus disables automatic ads")
	store.data.neon_plus=false
	check(not ads.automatic_eligible({"boundary":"retry","source_level":4,"next_level":5}),"unsupported boundaries never trigger automatic ads")
	ads.session_automatic=4
	check(not ads.automatic_eligible(context()),"four automatic ads exhaust session budget")
	ads.session_automatic=0;store.data.monetization.daily_automatic=8
	check(not ads.automatic_eligible(context()),"eight automatic ads exhaust persisted daily budget")
	store.data.monetization.daily_automatic=0
	# Active gameplay only, shared across modes. Time outside play cannot satisfy gates.
	store.data.monetization.active_seconds=0.0
	main.start_campaign(4);main._process(10)
	check(is_equal_approx(float(store.data.monetization.active_seconds),10),"campaign active play accumulates")
	main.pause_game();main._process(500);main.shop();main._process(500)
	check(is_equal_approx(float(store.data.monetization.active_seconds),10),"pause and shop are excluded")
	main.game_screen();main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT);main._process(1000)
	check(is_equal_approx(float(store.data.monetization.active_seconds),10),"background time is excluded")
	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	main.new_game("time");main._process(10);main.new_game("daily");main._process(10)
	check(is_equal_approx(float(store.data.monetization.active_seconds),30),"Time Attack and Daily share the same active clock")
	ads.fullscreen=true;main._process(500);ads.fullscreen=false
	check(is_equal_approx(float(store.data.monetization.active_seconds),30),"fullscreen ad time is excluded")
	# A missing ad skips this opportunity synchronously. Later load must not show it.
	eligible_state();var destination:Dictionary={"called":0}
	check(not ads.transition(func():destination.called+=1,context()) and destination.called==1,"missing ad advances immediately with no loading wait")
	preload_auto();await frames()
	check(native_auto.shows==0 and not ads.fullscreen and ads.automatic_id.is_empty(),"late ready ad never interrupts the new board")
	# Real victory -> next button -> SDK showed -> close -> first legal move in next run.
	main.start_campaign(4);main.apply_move(0,Vector2i(5,5));await create_timer(.42).timeout
	eligible_state();main.campaign_next(5);await frames()
	check(ads.fullscreen and main.screen=="ad_transition","automatic ad runs only on victory-next boundary")
	check(store.data.monetization.metrics.automatic==1 and store.data.monetization.daily_automatic==1 and ads.session_automatic==1,"duplicate SDK showed event counts one impression and one cap slot")
	check(store.data.monetization.completed==0 and store.data.monetization.active_seconds==0,"any confirmed automatic impression resets both gates")
	main._process(1000)
	native_auto.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==5 and not ads.fullscreen,"close advances exactly once to the next board")
	check(store.data.monetization.followup.run==main.run_key(),"next run is linked durably to the automatic impression")
	store.save();store.load_data();main.play_campaign()
	main.apply_move(0,Vector2i(7,7));await create_timer(.42).timeout
	check(store.data.monetization.metrics.first_moves==1 and store.data.monetization.followup.is_empty(),"first next-run move is recorded once, including after restart")
	store.first_move(main.run_key())
	check(store.data.monetization.metrics.first_moves==1,"repeated first-move callback does not inflate retention")
	# Failed-to-show releases its reservation; no impression/reset is invented.
	eligible_state();native_auto.mode="failure";preload_auto(2);destination.called=0
	ads.transition(func():destination.called+=1,context(5));await frames()
	check(destination.called==1 and store.data.monetization.daily_automatic==1 and store.data.monetization.reservations.is_empty(),"show failure proceeds and releases unshown reservation")
	check(store.data.monetization.active_seconds==0 and store.data.monetization.completed>=2,"failed show does not falsely reset frequency counters")
	native_auto.mode="hold"
	# Persisted daily counts and uncertain reservations survive process/session restart.
	store.data.monetization.daily_automatic=8;store.save();store.load_data();ads.session_automatic=0
	check(not ads.automatic_eligible(context()),"new process/session cannot evade daily cap")
	store.data.monetization.daily_automatic=7
	check(store.reserve_automatic("a".repeat(32)),"reserve daily slot before SDK call")
	store.load_data()
	check(not ads.automatic_eligible(context()),"crash before SDK confirmation conservatively preserves a reserved slot")
	store.release_automatic("a".repeat(32));store.data.monetization.daily_automatic=0
	store.data.monetization.followup={"id":"test","run":"old-run","mode":"campaign","level":5}
	store.bind_followup("different-run","classic",0)
	check(store.data.monetization.metrics.left_without_move==1,"leaving next run without a move is distinct from unresolved retention")
	# Any rewarded ad shown (even closed without reward) resets shared auto gates.
	drop_reward();native_reward.mode="close";ads.last_reward=-10000;adapter.load_rewarded();await frames();eligible_state()
	ads.reward(func():check(false,"closed ad must not grant reward"),"rescue");await frames()
	check(store.data.monetization.active_seconds==0 and store.data.monetization.completed==0 and store.data.monetization.metrics.rescue==1,"closed rewarded rescue resets gates on actual show, not earned")
	check(ads.session_automatic==0 and store.data.monetization.daily_automatic==0,"rewarded impression does not consume automatic session/day budgets")
	eligible_state();ads.last_reward=Time.get_ticks_msec()/1000
	check(ads.automatic_eligible(context()),"recent rewarded cooldown is never an extra automatic time gate once two new runs finish")
	store.reset_fullscreen_gate()
	store.record_completed_run("continued-run")
	store.record_completed_run("continued-run")
	check(store.data.monetization.completed==1,"one run completion is counted once within a fullscreen interval")
	store.reset_fullscreen_gate();store.record_completed_run("continued-run")
	check(store.data.monetization.completed==0,"the same completed run cannot be recounted after a fullscreen reset")
	# Daily base is offline, optional +80 is a separate once-per-date durable receipt.
	main.model=null;store.data=store.defaults();drop_reward();native_reward.mode="offline";adapter.load_rewarded();await frames()
	main.new_game("daily");main.model.target=10;main.model.hand=[{"shape":[[0,0]],"color":1},{},{}];main.apply_move(0,Vector2i.ZERO)
	var day:String=main.model.day
	check(store.data.daily.get(day,false) and store.data.coins==90 and store.daily_double_offer(day).amount==80,"offline first Daily pays 80 base plus 10 record without an ad")
	check(store.data.result_bonus.is_empty() and main.daily_double_button.disabled,"Daily uses one explicit ad offer, not a second generic result bonus")
	var base_coins:int=int(store.data.coins)
	native_reward.mode="close";adapter.retry();ads.last_reward=-10000;await frames()
	main.claim_daily_with_ad(day);await frames()
	check(store.data.coins==base_coins and not store.daily_double_offer(day).claimed,"dismissal before earned does not grant Daily double")
	native_reward.mode="earned";ads.last_reward=-10000
	main.claim_daily_with_ad(day);await frames()
	check(store.data.coins==base_coins+80 and store.daily_double_offer(day).claimed,"earned adds exactly the shown 80 Daily coins once")
	check(store.data.monetization.metrics.daily_double==2 and store.data.monetization.metrics.daily_double_awards==1,"actual Daily shows and awarded bonus are distinct")
	check(not store.claim_daily_double(day),"duplicate earned event cannot double Daily twice")
	store.load_data();main.daily_screen()
	check(store.data.coins==base_coins+80 and main.daily_double_button.disabled and not store.claim_daily_double(day),"claimed Daily survives restart and is visible on Daily home")
	check(store.daily_reward(day)==0 and store.data.coins==base_coins+80,"replaying same Daily never repeats base or optional reward")
	check(not store.claim_daily_double("2000-01-01"),"stale-day reward cannot claim another day's bonus")
	# Owned hammer on failure is an explicit non-ad choice, with an atomic inventory spend.
	store.data.boosts.hammer=7;main.start_campaign(4)
	main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
	main.begin_failure_hammer()
	check(main.screen=="game" and main.hammer_aim and main.failure_hammer_mode,"owned hammer is selectable directly from defeat")
	main.use_hammer(Vector2i(0,7))
	check(store.data.boosts.hammer==7 and main.model.campaign.failed,"empty failure hammer selection does not spend")
	main.use_hammer(Vector2i(3,5))
	check(store.data.boosts.hammer==6 and not main.model.campaign.failed and main.model.campaign.collected==2 and main.model.campaign.limit>main.model.moves and main.model.has_moves(),"owned hammer clears chosen cells, advances marked goal and restores at least one move")
	check(not main.model.campaign.rescue_used,"owned inventory does not consume the voluntary ad rescue")
	store.load_data();main.play_campaign()
	check(store.data.boosts.hammer==6 and not main.model.campaign.failed,"inventory recovery persists across restart")
	# Plus suppresses automatic requests even with preloaded units and full thresholds.
	store.data.neon_plus=true;store.data.ad_free=true;eligible_state();ads.session_automatic=0;preload_auto(3);destination.called=0
	ads.transition(func():destination.called+=1,context());await frames()
	check(destination.called==1 and not ads.fullscreen and native_auto.shows==2,"Neon Plus proceeds without any automatic SDK show")
	# Exercise confirmed SDK shows: 4/session, 8/day across process restarts.
	main.menu();main.model=null;store.data=store.defaults();ads.session_automatic=0
	for session in 2:
		ads.session_automatic=0
		for slot in 4:
			eligible_state();preload_auto(10+session*4+slot);destination.called=0
			ads.transition(func():destination.called+=1,context());await frames()
			native_auto.close();await frames()
			check(destination.called==1 and store.data.monetization.daily_automatic==session*4+slot+1,"confirmed automatic SDK impressions consume exact shared daily slots")
		eligible_state()
		check(not ads.automatic_eligible(context()),"fifth automatic opportunity in the same session is skipped")
		store.save();store.load_data()
	ads.session_automatic=0;eligible_state()
	check(not ads.automatic_eligible(context()) and store.data.monetization.metrics.automatic==8,"a third process still cannot show a ninth daily automatic ad")
	store.data.monetization.day="2000-01-01"
	check(ads.automatic_eligible(context()) and store.data.monetization.daily_automatic==0,"a new local day opens a new persisted budget")
	store.data.monetization.day="2999-01-01";store.data.monetization.daily_automatic=8
	check(not ads.automatic_eligible(context()),"rolling local clock backwards cannot reopen daily capacity")
	native_reward.mode="earned";ads.last_reward=-10000;adapter.load_rewarded();await frames();ads.session_automatic=4
	var received:={"n":0};ads.reward(func():received.n+=1,"pack");await frames()
	check(received.n==1 and store.data.monetization.daily_automatic==8 and ads.session_automatic==4,"automatic caps do not block or charge a voluntary rewarded ad")
	# A legitimately accepted ad may finish across midnight; its receipt remains payable once.
	var accepted:="b".repeat(32)
	store.data.daily["2000-01-01"]=true
	store.data.monetization.daily_double["2000-01-01"]={"amount":80,"claimed":false,"offered":true,"request":accepted}
	check(store.claim_daily_double("2000-01-01",accepted) and not store.claim_daily_double("2000-01-01",accepted),"accepted Daily earned receipt survives date rollover and remains exactly once")
	drop_reward()
	if adapter.interstitial!=null: adapter.interstitial.destroy();adapter.interstitial=null
	adapter.free();ads.adapter=old_adapter;InterstitialAd._plugin=old_auto;RewardedAd._plugin=old_reward;RewardedAdLoader._plugin=old_loader
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	print("MONETIZATION CHECKS: %d passed; %d failures" % [checks-failures,failures])
	quit(0 if failures==0 else 1)
