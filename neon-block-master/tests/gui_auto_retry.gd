extends "res://tests/gui_v2.gd"
const Mono=preload("res://tests/monetization.gd")
var output:="/workspace/artifacts/neon-block-master-2.0.4-automatic-screenshots"
func frames() -> void:
	for frame in 9: await process_frame
func fail_level() -> void:
	main.apply_move(0,Vector2i(0,0));main.apply_move(1,Vector2i(4,0));main.apply_move(2,Vector2i(7,0))
func find_button(prefix:String) -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text.begins_with(prefix): return node
	return null
func shot(name:String) -> void:
	main.label(main.ui,"TEST callbacków SDK • bez emisji Google",12,Vector2(36,1257),Vector2(648,20),main.MUTED)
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
	var quick_started:int=Time.get_ticks_msec()
	main.start_campaign(4);fail_level()
	await shot("01-first-loss-level-4")
	await click(find_button("Zagraj ponownie").get_rect().get_center())
	check(main.screen=="game" and store.data.monetization.completed==1 and sdk.shows==0,"first real Restart click counts one loss and starts without an ad")
	fail_level();await shot("02-second-loss-level-4")
	await click(find_button("Zagraj ponownie").get_rect().get_center());await frames()
	check(main.screen=="ad_transition" and ads.fullscreen and sdk.shows==1,"second real Restart click in less than 60 seconds enters native automatic show path")
	var quick_elapsed:int=Time.get_ticks_msec()-quick_started
	check(quick_elapsed<60000,"two actual Restart clicks and native show path finish under 60 seconds wall time")
	print("GUI QUICK RETRY ACTUAL ELAPSED MS: ",quick_elapsed)
	sdk.close();await frames()
	check(main.screen=="game" and main.model.campaign.level==4 and store.data.monetization.metrics.automatic==1,"double SDK close returns to level 4 once")
	await shot("03-level-4-after-close")
	# A ready cache is used only at the break; absent cache must retain the run counter.
	fail_level();await click(find_button("Zagraj ponownie").get_rect().get_center())
	fail_level();await click(find_button("Zagraj ponownie").get_rect().get_center())
	check(main.screen=="game" and not ads.fullscreen and store.data.monetization.completed==2 and ads.last_automatic_skip.contains("AdMob"),"missing cached ad starts immediately and preserves two finished runs")
	main.ad_status();await shot("04-status-time-disabled")
	check(main.ad_state_label.text.contains("Próg czasu wyłączony") and main.ad_state_label.text.contains("/4") and main.ad_state_label.text.contains("/8") and main.ad_state_label.text.contains("Rewarded"),"rendered status shows disabled time, both automatic caps and separate rewarded")
	# Loading later never covers this board; a fresh result is required.
	adapter.interstitial=InterstitialAd.new(91);main.play_campaign();await frames()
	check(sdk.shows==1 and not ads.fullscreen,"late cached ad does not interrupt resumed play")
	store.data.neon_plus=true;fail_level();await click(find_button("Zagraj ponownie").get_rect().get_center())
	check(main.screen=="game" and not ads.fullscreen and sdk.shows==1 and ads.last_automatic_skip=="Neon Plus","real Restart click with Neon Plus never shows automatic ad")
	main.ad_status();await shot("05-status-neon-plus")
	for resolution in [Vector2i(1080,2400),Vector2i(800,1280),Vector2i(1600,2560)]:
		root.size=resolution;main.ad_status();await shot("status-"+str(resolution.x)+"x"+str(resolution.y))
	root.size=Vector2i(720,1280);store.data.settings.language="en";main.ad_status();await shot("status-en")
	if adapter.interstitial!=null: adapter.interstitial.destroy();adapter.interstitial=null
	adapter.free();ads.adapter=old_adapter;InterstitialAd._plugin=old_plugin;adapter=null;sdk=null
	for frame in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
