extends "res://tests/capture_v2.gd"
const Campaign=preload("res://scripts/campaign.gd")
func run() -> void:
	output=OS.get_environment("NEON_CAPTURE_OUTPUT")
	if output.is_empty(): output="/workspace/artifacts/neon-block-master-2.0-campaign-screenshots"
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(720,1280)
	var store=root.get_node("Store")
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1).timeout
	main.background.motion=false
	main.background.queue_redraw()
	main.menu()
	await shot("01-home")
	main.start_campaign(1)
	var touch:=InputEventScreenTouch.new()
	touch.index=1;touch.pressed=true
	touch.position=main.stage.get_global_transform()*main.view.tray_rect(0).get_center()
	main._input(touch)
	var motion:=InputEventScreenDrag.new()
	motion.index=1
	motion.position=main.stage.get_global_transform()*(main.view.ORIGIN+Vector2(6.5,8)*main.view.CELL+Vector2(0,main.view.DRAG_LIFT))
	main._input(motion)
	if main.view.anchor!=Vector2i(5,7): quit(1);return
	await shot("02-level-drag-bottom")
	touch.pressed=false;touch.position=motion.position
	main._input(touch)
	await shot("03-level-victory",.5)
	main.start_campaign(2)
	main.apply_move(0,Vector2i(0,5));main.apply_move(1,Vector2i(0,0));main.apply_move(2,Vector2i(2,2))
	await shot("04-rescue-real-board")
	# Complete all ten levels with the actual game engine, then capture real unlock UI.
	for level in Campaign.levels():
		main.start_campaign(int(level.id))
		for step in level.solution:
			main.apply_move(int(step.slot),Vector2i(int(step.at[0]),int(step.at[1])))
		await create_timer(.42).timeout
		if not main.model.ended or not Campaign.won(main.model): quit(1);return
		print("RENDERED CAMPAIGN LEVEL COMPLETE ",int(level.id))
	await shot("05-ion-unlocked")
	store.purchase("ion",-1)
	main.start_campaign(10)
	await shot("06-ion-level-ten")
	for date in ["2026-01-01","2026-01-03","2026-02-15","2026-05-10","2026-11-29"]: store.daily_reward(date)
	store.save()
	main.daily_screen()
	await shot("07-daily-stamps-tidal")
	main.premium_shop()
	await shot("08-neon-plus-real-preview")
	main.tester_screen()
	await shot("09-local-diagnostics")
	for item in [["phone-20-9",Vector2i(1080,2400)],["tablet-7",Vector2i(800,1280)],["tablet-10",Vector2i(1600,2560)]]:
		root.size=item[1]
		main.start_campaign(10)
		await shot("layout-"+item[0])
		var area:Vector2=root.get_visible_rect().size
		var end:Vector2=main.stage.position+Vector2(720,1280)*main.stage.scale
		if main.stage.position.x<-.1 or main.stage.position.y<-.1 or end.x>area.x+.1 or end.y>area.y+.1: quit(1);return
		print("CAMPAIGN LAYOUT FIT ",item[0]," ",area)
	root.size=Vector2i(720,1280)
	store.data.settings.language="en"
	main.menu();await shot("layout-en-home")
	main.start_campaign(10);await shot("layout-en-level-ten")
	main.start_campaign(2)
	main.apply_move(0,Vector2i(0,5));main.apply_move(1,Vector2i(0,0));main.apply_move(2,Vector2i(2,2))
	await shot("layout-en-rescue")
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	quit()
