extends "res://tests/gui_v2.gd"
const Fixtures = preload("res://tests/v2.gd")
var output := "/workspace/artifacts/neon-block-master-2.0.1-hammer-screenshots"
func shot(name: String, fixture := false) -> void:
	if fixture: main.label(main.ui,"TEST callbacków SDK • bez emisji reklamy Google",12,Vector2(36,1257),Vector2(648,20),main.MUTED)
	await create_timer(.3).timeout
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(output)
	root.get_texture().get_image().save_png(output+"/"+name+".png")
	print("HAMMER SCREENSHOT ",name)
func run() -> void:
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store");var ads=root.get_node("Ads")
	store.data=store.defaults();store.data.boosts.hammer=7
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
	await create_timer(1).timeout
	main.background.motion=false;main.background.queue_redraw()
	main.start_campaign(4)
	main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
	check(store.claim_campaign_rescue(main.model.campaign.attempt),"fixture restores previously used continuation")
	main.play_campaign()
	main.apply_move(0,Vector2i(0,1));main.apply_move(1,Vector2i(7,7));main.apply_move(2,Vector2i(4,7))
	check(main.screen=="campaign_rescue" and main.model.campaign.rescue_used,"actual level-4 moves reach second failure")
	await shot("01-failure-unavailable")
	var old_loader=RewardedAdLoader._plugin;var old_reward=RewardedAd._plugin;var old_adapter=ads.adapter
	var sdk=Fixtures.RewardProbe.new();RewardedAdLoader._plugin=sdk;RewardedAd._plugin=sdk
	var adapter=load("res://tests/reward_retry_probe.gd").new()
	adapter.initialized=true;adapter.consent_ready=true
	ads.adapter=adapter;ads.last_reward=-10000;ads.fullscreen=false
	adapter.changed.connect(func():ads.availability_changed.emit())
	adapter.reward_presented.connect(func():ads.reward_presented.emit())
	adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	sdk.mode="earned";adapter.load_rewarded()
	for frame in 7: await process_frame
	main.update_campaign_reward_button()
	check(not main.campaign_reward_button.disabled,"loaded ad enables hammer offer")
	await shot("02-failure-ready-fixture",true)
	await click(main.campaign_reward_button.get_rect().get_center())
	for frame in 7: await process_frame
	check(main.screen=="game" and main.model.campaign.bonus_hammer==1 and main.model.score==0 and main.model.moves==0,"real UI click plus earned fixture starts fresh board with one scoped hammer")
	await shot("03-new-attempt-hammer",true)
	await click(main.hammer_button.get_rect().get_center())
	check(main.hammer_aim and main.model.campaign.hammer_hint_seen,"real tool click shows first-use hint")
	var target:Vector2=main.view.ORIGIN+Vector2(3.5,5.5)*main.view.CELL
	await touch(target,4,true)
	await shot("04-hammer-aim",true)
	await touch(target,4,false)
	check(main.model.campaign.bonus_hammer==0 and main.model.campaign.collected==2 and store.data.boosts.hammer==7,"engine touch uses chosen 3x3 once and leaves purchased inventory untouched")
	await shot("05-after-hammer",true)
	for resolution in [Vector2i(1080,2400),Vector2i(800,1280),Vector2i(1600,2560)]:
		root.size=resolution
		main.model.campaign.failed=true;main.model.campaign.rescue_used=true;main.checkpoint();main.campaign_rescue_screen()
		await shot("layout-"+str(resolution.x)+"x"+str(resolution.y),true)
		var end:Vector2=main.stage.position+Vector2(720,1280)*main.stage.scale
		check(end.x<=root.get_visible_rect().size.x+.1 and end.y<=root.get_visible_rect().size.y+.1,"failure screen fits phone/tablet "+str(resolution))
	root.size=Vector2i(720,1280);store.data.settings.language="en"
	main.campaign_rescue_screen();await shot("layout-en-failure",true)
	if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
	adapter.free();ads.adapter=old_adapter;RewardedAdLoader._plugin=old_loader;RewardedAd._plugin=old_reward
	adapter=null;sdk=null
	for frame in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
