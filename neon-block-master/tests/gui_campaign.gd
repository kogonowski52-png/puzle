extends "res://tests/gui_v2.gd"
func find_button(prefix: String) -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text.begins_with(prefix): return node
	return null
func real_click(prefix: String) -> void:
	var b:=find_button(prefix)
	check(b!=null,"visible action: "+prefix)
	if b!=null:
		await create_timer(.32).timeout
		await click(b.get_rect().get_center())
func drag_real(slot: int, at: Vector2i) -> void:
	var size: Vector2 = Vector2(main.view.Board.shape_size(main.model.hand[slot].shape))
	await touch(main.view.tray_rect(slot).get_center(),4,true)
	var target: Vector2 = main.view.ORIGIN+Vector2(at)*main.view.CELL+Vector2(size.x*.5,size.y)*main.view.CELL+Vector2(0,main.view.DRAG_LIFT)
	var motion:=InputEventScreenDrag.new()
	motion.index=4
	motion.position=main.stage.get_global_transform()*target
	Input.parse_input_event(motion)
	await process_frame
	check(main.view.anchor==at,"engine touch preview matches "+str(at))
	await touch(target,4,false)
	await create_timer(.3).timeout
func run() -> void:
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store")
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1).timeout
	await real_click("Graj — poziom 1")
	check(main.screen=="game" and main.model.mode=="campaign","one real click starts level one")
	await drag_real(0,Vector2i(5,7))
	await create_timer(.4).timeout
	check(main.screen=="campaign_result","real touch completes level one")
	await real_click("Graj — poziom 2")
	await drag_real(0,Vector2i(0,5))
	await drag_real(1,Vector2i(0,0))
	await drag_real(2,Vector2i(2,2))
	check(main.screen=="campaign_rescue","real touch mistakes reach rescue")
	check(find_button("Zagraj ponownie za darmo")!=null and not main.campaign_reward_button.disabled==root.get_node("Ads").reward_available(),"free retry is available and ad readiness is truthful")
	await real_click("Zagraj ponownie za darmo")
	check(main.screen=="game" and main.model.score==0 and main.model.moves==0,"one real click retries without payment or ad")
	await drag_real(0,Vector2i(6,5))
	await create_timer(.4).timeout
	check(main.screen=="campaign_result","level two is won through its real controller")
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
