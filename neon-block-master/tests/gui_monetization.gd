extends "res://tests/gui_v2.gd"
const Mono=preload("res://tests/monetization.gd")
const Fixtures=preload("res://tests/v2.gd")
var output:="/workspace/artifacts/neon-block-master-2.0.2-monetization-screenshots"
func frames() -> void:
	for frame in 9: await process_frame
func find_button(prefix:String) -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text.begins_with(prefix): return node
	return null
func shot(name:String) -> void:
	main.label(main.ui,"TEST callbacków SDK i zegara • bez emisji Google",12,Vector2(36,1257),Vector2(648,20),main.MUTED)
	await create_timer(.3).timeout;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(output)
	root.get_texture().get_image().save_png(output+"/"+name+".png")
	print("MONETIZATION SCREENSHOT ",name)
func run() -> void:
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store");var ads=root.get_node("Ads")
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await create_timer(1).timeout
	main.background.motion=false;main.background.queue_redraw()
	var old_adapter=ads.adapter;var old_auto=InterstitialAd._plugin;var old_reward=RewardedAd._plugin;var old_loader=RewardedAdLoader._plugin
	var native_auto=Mono.AutoSDK.new();var native_reward=Fixtures.RewardProbe.new()
	InterstitialAd._plugin=native_auto;RewardedAd._plugin=native_reward;RewardedAdLoader._plugin=native_reward
	var adapter=load("res://tests/reward_retry_probe.gd").new()
	adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true;ads.adapter=adapter
	adapter.changed.connect(func():ads.availability_changed.emit())
	adapter.interstitial_presented.connect(ads._automatic_was_presented)
	adapter.reward_presented.connect(func():ads.reward_presented.emit())
	adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	adapter.interstitial=InterstitialAd.new(1)
	main.start_campaign(4);main.apply_move(0,Vector2i(5,5));await create_timer(.42).timeout
	store.data.monetization.active_seconds=300;store.data.monetization.completed=3
	await shot("01-victory-before-next")
	await click(find_button("Graj — poziom 5").get_rect().get_center());await frames()
	check(ads.fullscreen and main.screen=="ad_transition" and store.data.monetization.metrics.automatic==1,"real Next click waits for a ready interstitial only at result boundary")
	native_auto.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==5,"closing automatic opens next level")
	await shot("02-next-board-after-automatic")
	await touch(main.view.tray_rect(0).get_center(),3,true)
	var target:Vector2=main.view.ORIGIN+Vector2(7.5,8)*main.view.CELL+Vector2(0,main.view.DRAG_LIFT)
	var drag:=InputEventScreenDrag.new();drag.index=3;drag.position=main.stage.get_global_transform()*target
	Input.parse_input_event(drag);await process_frame;await touch(target,3,false);await create_timer(.42).timeout
	check(store.data.monetization.metrics.first_moves==1,"engine-delivered first move is attributed to automatic ad follow-up")
	native_reward.mode="earned";ads.last_reward=-10000;adapter.load_rewarded();await frames()
	main.new_game("daily");main.model.target=10;main.model.hand=[{"shape":[[0,0]],"color":1},{},{}];main.apply_move(0,Vector2i.ZERO)
	await shot("03-daily-double-offer")
	var before:int=int(store.data.coins)
	await click(main.daily_double_button.get_rect().get_center());await frames()
	check(store.data.coins==before+80 and store.daily_double_offer(main.model.day).claimed,"real Daily offer click grants exact displayed amount only on earned")
	await shot("04-daily-double-received")
	store.data.boosts.hammer=7
	main.start_campaign(4);main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
	await shot("05-failure-owned-hammer")
	await click(find_button("Użyj posiadanego młotka").get_rect().get_center())
	check(main.hammer_aim and main.failure_hammer_mode,"owned hammer is selected from defeat without an ad")
	var cell:Vector2=main.view.ORIGIN+Vector2(3.5,5.5)*main.view.CELL
	await touch(cell,4,true);await touch(cell,4,false)
	check(store.data.boosts.hammer==6 and main.model.has_moves() and not main.model.campaign.failed,"engine touch spends owned hammer once and restores a playable hand")
	await shot("06-owned-hammer-continued")
	main.premium_shop();await shot("07-store-real-desktop-state")
	main.tester_screen();await shot("08-local-only-diagnostics")
	for resolution in [Vector2i(1080,2400),Vector2i(800,1280),Vector2i(1600,2560)]:
		root.size=resolution;main.daily_screen();await shot("layout-"+str(resolution.x)+"x"+str(resolution.y))
		var end:Vector2=main.stage.position+Vector2(720,1280)*main.stage.scale
		check(end.x<=root.get_visible_rect().size.x+.1 and end.y<=root.get_visible_rect().size.y+.1,"Daily layout fits "+str(resolution))
	root.size=Vector2i(720,1280);store.data.settings.language="en";main.daily_screen();await shot("layout-en-daily")
	if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
	adapter.free();ads.adapter=old_adapter;InterstitialAd._plugin=old_auto;RewardedAd._plugin=old_reward;RewardedAdLoader._plugin=old_loader
	adapter=null;native_auto=null;native_reward=null
	for frame in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
