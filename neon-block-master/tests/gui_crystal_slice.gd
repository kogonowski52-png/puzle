extends "res://tests/gui_campaign.gd"

func physical(point: Vector2) -> Vector2:
	return root.get_stretch_transform()*main.stage.get_global_transform()*point

func mouse_button(point: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = physical(point)
	Input.parse_input_event(event)
	await process_frame

func click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = physical(point)
	Input.parse_input_event(motion)
	await process_frame
	await mouse_button(point,true)
	await mouse_button(point,false)

func touch(point: Vector2, index: int, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = down
	event.position = physical(point)
	Input.parse_input_event(event)
	await process_frame

func drag_real(slot: int, at: Vector2i) -> void:
	var shape: Array = main.model.hand[slot].shape
	var size := Vector2(main.view.Board.shape_size(shape))
	await touch(main.view.tray_rect(slot).get_center(),4,true)
	var target: Vector2 = main.view.ORIGIN+Vector2(at)*main.view.CELL+Vector2(size.x*.5,size.y)*main.view.CELL+Vector2(0,main.view.DRAG_LIFT)
	var motion := InputEventScreenDrag.new()
	motion.index = 4
	motion.position = physical(target)
	Input.parse_input_event(motion)
	await process_frame
	check(main.view.anchor==at,"touch is mapped to cell "+str(at))
	await touch(target,4,false)
	await create_timer(.4).timeout

func capture(name: String) -> void:
	var directory := OS.get_environment("CRYSTAL_CAPTURES")
	if directory.is_empty(): return
	DirAccess.make_dir_recursive_absolute(directory)
	await create_timer(.30).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.get_size() == root.size,"capture resolution "+str(root.size))
	check(image.save_png(directory.path_join(name+".png"))==OK,"saved "+name)

func run() -> void:
	var store := root.get_node("Store")
	store.data = store.defaults()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.background.motion = false
	root.size = Vector2i(1080,2400)
	await create_timer(.8).timeout
	var initial_coins := int(store.data.coins)
	await capture("01-menu-1080x2400")
	var crystal: bool = main.has_method("campaign_map")
	if crystal:
		await real_click("Mapa kampanii")
		check(main.screen=="campaign_map","menu opens campaign map")
		await capture("02-mapa-1080x2400")
		await real_click("1")
	else:
		await real_click("Graj — poziom 1")
	check(main.screen=="game","campaign opens first level")
	await capture("03-plansza-1080x2400")
	await drag_real(0,Vector2i(5,7))
	await create_timer(.45).timeout
	check(main.screen=="campaign_result","legal touch wins first level")
	await capture("04-zwyciestwo-1080x2400")
	if crystal:
		await real_click("Odbierz monety i otwórz sklep")
		check(main.screen=="shop","confirmed reward opens shop")
		check(store.data.coins==initial_coins+20,"reward grants exactly 20 coins")
		await capture("05-sklep-1080x2400")
		await real_click("NEON PLUS")
		check(main.screen=="premium","shop opens real Play catalog screen")
		await capture("06-premium-1080x2400")
		await real_click("‹")
		check(main.screen=="campaign_result","shop returns to confirmed reward")
		check(store.data.coins==initial_coins+20,"returning cannot grant the same reward twice")
	await real_click("Graj — poziom 2")
	check(store.data.coins==initial_coins+20,"continuing keeps the one-time reward")
	await drag_real(0,Vector2i(0,5))
	await drag_real(1,Vector2i(0,0))
	await drag_real(2,Vector2i(2,2))
	check(main.screen=="campaign_rescue","legal moves can reach defeat")
	await capture("07-porazka-1080x2400")
	await real_click("Zagraj ponownie za darmo")
	check(main.screen=="game" and main.model.moves==0,"free retry restores a fresh board")
	root.size = Vector2i(1600,2560)
	await create_timer(.4).timeout
	await capture("08-plansza-1600x2560")
	await drag_real(0,Vector2i(6,5))
	await create_timer(.45).timeout
	check(main.screen=="campaign_result","tablet touch wins second level after retry")
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	quit(0 if failures==0 else 1)
