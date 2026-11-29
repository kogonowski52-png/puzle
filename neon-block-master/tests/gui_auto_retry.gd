extends "res://tests/gui_v2.gd"
const Mono=preload("res://tests/monetization.gd")
var output:="/workspace/artifacts/neon-block-master-2.0.3-auto-retry-screenshots"
func frames() -> void:
	for frame in 9: await process_frame
func fail_level() -> void:
	main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
func find_button(prefix:String) -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text.begins_with(prefix): return node
	return null
func shot(name:String) -> void:
	main.label(main.ui,"TEST callbacków SDK i zegara • bez emisji Google",12,Vector2(36,1257),Vector2(648,20),main.MUTED)
	await create_timer(.3).timeout;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(output);root.get_texture().get_image().save_png(output+"/"+name+".png")
	print("AUTO RETRY SCREENSHOT ",name)
func run() -> void:
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store");var ads=root.get_node("Ads");store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await create_timer(1).timeout
	main.background.motion=false;main.background.queue_redraw()
	var old_adapter=ads.adapter;var old_plugin=InterstitialAd._plugin
	var sdk=Mono.AutoSDK.new();InterstitialAd._plugin=sdk
	var adapter=load("res://tests/reward_retry_probe.gd").new()
	adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true;adapter.interstitial=InterstitialAd.new(90);ads.adapter=adapter
	adapter.interstitial_presented.connect(ads._automatic_was_presented)
	adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	main.start_campaign(4);main._process(61);fail_level()
	await shot("01-first-loss-level-4")
	await click(find_button("Zagraj ponownie").get_rect().get_center())
	check(main.screen=="game" and store.data.monetization.completed==1 and sdk.shows==0,"first real Restart click counts one loss and starts without an ad")
	main._process(61);fail_level();await shot("02-second-loss-level-4")
	await click(find_button("Zagraj ponownie").get_rect().get_center());await frames()
	check(main.screen=="ad_transition" and ads.fullscreen and sdk.shows==1,"second real Restart click with 122 active seconds enters native automatic show path")
	sdk.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==4 and store.data.monetization.metrics.automatic==1,"double SDK close returns to level 4 once")
	await shot("03-level-4-after-close")
	# Status records an actual under-threshold transition with no counter fabrication.
	main._process(85);fail_level();await click(find_button("Zagraj ponownie").get_rect().get_center())
	main._process(.01);fail_level();await click(find_button("Zagraj ponownie").get_rect().get_center())
	check(ads.last_automatic_skip.contains("za mało czasu"),"real retry with two runs but 85 seconds records precise skip reason")
	main.ad_status();await shot("04-status-separate-ad-types")
	check(main.ad_state_label.text.contains("85/120 s") and main.ad_state_label.text.contains("Rewarded"),"rendered status separates automatic and rewarded states")
	for resolution in [Vector2i(1080,2400),Vector2i(800,1280),Vector2i(1600,2560)]:
		root.size=resolution;main.ad_status();await shot("status-"+str(resolution.x)+"x"+str(resolution.y))
	root.size=Vector2i(720,1280);store.data.settings.language="en";main.ad_status();await shot("status-en")
	adapter.free();ads.adapter=old_adapter;InterstitialAd._plugin=old_plugin;adapter=null;sdk=null
	for frame in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
