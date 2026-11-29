extends "res://tests/gui_v2.gd"
const Mono=preload("res://tests/monetization.gd")
const BillingFixture=preload("res://tests/billing.gd")
var output:="/workspace/artifacts/neon-block-master-2.1.0-tactics-screenshots"
func frames() -> void:
	for i in 9: await process_frame
func find_button(prefix:String):
	for node in main.ui.find_children("*","Button",true,false):
		if node.text.begins_with(prefix): return node
	return null
func shot(name:String) -> void:
	main.label(main.ui,"TEST SDK / Billing · bez emisji Google i płatności",12,Vector2(36,1257),Vector2(648,20),main.MUTED)
	await create_timer(.3).timeout;await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(output);root.get_texture().get_image().save_png(output+"/"+name+".png");print("TACTICAL SCREENSHOT ",name)
func run() -> void:
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store");var ads=root.get_node("Ads");store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await create_timer(1).timeout
	main.background.motion=false
	var old_adapter=ads.adapter;var old_reward=RewardedAd._plugin;var old_loader=RewardedAdLoader._plugin
	var native_reward=Mono.Fixtures.RewardProbe.new();native_reward.mode="earned"
	RewardedAd._plugin=native_reward;RewardedAdLoader._plugin=native_reward
	var adapter=load("res://tests/reward_retry_probe.gd").new();adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true;ads.adapter=adapter
	adapter.changed.connect(func():ads.availability_changed.emit());adapter.reward_presented.connect(func():ads.reward_presented.emit());adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active))
	adapter.load_rewarded();await frames()
	main.new_game("classic");main.model.hand=[{"shape":[[0,0]],"color":1},{"shape":[[0,0],[0,1],[1,1]],"color":2},{"shape":[[0,0],[1,0]],"color":3}];main.checkpoint()
	await shot("01-board-boosters-entry")
	await click(find_button("Boostery ·").get_rect().get_center())
	check(main.screen=="tactical","real compact button opens four-item panel")
	check(main.ui.find_children("*","TextureRect",true,false).filter(func(icon):return icon.texture!=null and icon.texture.resource_path.begins_with("res://assets/ui/")).all(func(icon):return icon.size.x<=64 and icon.size.y<=64),"booster icons fit their reserved card space")
	await shot("02-four-boosters-panel")
	main.use_panel_booster("rotate")
	await touch(main.view.tray_rect(1).get_center(),2,true);await touch(main.view.tray_rect(1).get_center(),2,false)
	check(main.screen=="rotate_preview" and store.data.tactical.rotate==1,"real tray selection opens preview without spending")
	await shot("03-rotation-preview")
	await click(find_button("Anuluj —").get_rect().get_center());check(main.screen=="game" and store.data.tactical.rotate==1,"real cancellation returns with free trial intact")
	main.use_panel_booster("rotate");await touch(main.view.tray_rect(1).get_center(),3,true);await touch(main.view.tray_rect(1).get_center(),3,false)
	await click(find_button("Potwierdź obrót").get_rect().get_center());check(store.data.tactical.rotate==0 and main.screen=="game","real confirmation spends exactly one rotation")
	main.apply_move(0,Vector2i.ZERO);main.open_tactical("undo")
	await shot("04-single-contextual-ad-refill")
	check(main.booster_offer.text.contains("1 cofnięcie") and not main.booster_offer.disabled,"one ready ad offer names exact requested item")
	await click(main.booster_offer.get_rect().get_center());await frames()
	check(store.data.tactical.undo==1 and main.model.moves==1 and main.screen=="tactical","real earned offer grants inventory without using it")
	await shot("05-earned-item-use-is-separate")
	main.use_panel_booster("undo");check(main.model.moves==0 and main.model.score==0 and store.data.tactical.undo==0,"explicit Use restores previous board and spends one undo")
	# Real shop state first: no Play catalog means the new purchase button is hidden.
	var billing=root.get_node("Billing");var old_native=billing.native;var old_products=billing.products.duplicate(true);var old_state=billing.state
	main.premium_shop();await shot("06-shop-real-no-play-catalog")
	var native=BillingFixture.NativeProbe.new();billing.native=native;billing.state="ready";billing.busy=false
	billing._native_event(JSON.stringify({"type":"catalog","products":[{"id":billing.PLUS,"price":"14,99 zł"},{"id":billing.PACK,"price":"6,99 zł"},{"id":billing.TACTICAL,"price":"4,99 zł"}]}))
	main.premium_shop();check(main.ui.find_children("*","TextureRect",true,false).filter(func(icon):return icon.texture!=null and icon.texture.resource_path.begins_with("res://assets/ui/")).all(func(icon):return icon.size.x<=64 and icon.size.y<=64),"product icon does not cover labels or checkout")
	await shot("07-shop-test-catalog-plus-rescue")
	var scroll:ScrollContainer=main.ui.find_children("*","ScrollContainer",true,false)[0]
	scroll.scroll_vertical=660;await frames();await shot("08-shop-test-catalog-tactical")
	var purchase=find_button("Kup za 4,99 zł")
	check(purchase!=null,"new tactical product displays only returned test catalog price")
	if purchase!=null:
		var global_point:Vector2=purchase.global_position+purchase.size*main.stage.scale/2
		await click(main.stage.get_global_transform().affine_inverse()*global_point)
	check(main.screen=="parent_gate","real tactical shop button opens parent gate")
	await shot("09-parent-gate")
	billing.native=old_native;billing.products=old_products;billing.state=old_state;billing.busy=false
	for resolution in [Vector2i(1080,2400),Vector2i(800,1280),Vector2i(1600,2560)]:
		root.size=resolution;main.open_tactical("undo");await shot("panel-"+str(resolution.x)+"x"+str(resolution.y))
		var end:Vector2=main.stage.position+Vector2(720,1280)*main.stage.scale
		check(end.x<=root.get_visible_rect().size.x+.1 and end.y<=root.get_visible_rect().size.y+.1,"booster layout fits "+str(resolution))
	root.size=Vector2i(720,1280);store.data.settings.language="en";main.tactical_panel("rotate");await shot("panel-en")
	main.premium_shop();var english:ScrollContainer=main.ui.find_children("*","ScrollContainer",true,false)[0];english.scroll_vertical=660;await frames();await shot("shop-en")
	if adapter.rewarded!=null: adapter.rewarded.destroy();adapter.rewarded=null
	adapter.free();ads.adapter=old_adapter;RewardedAd._plugin=old_reward;RewardedAdLoader._plugin=old_loader;adapter=null;native_reward=null;native=null
	for i in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
