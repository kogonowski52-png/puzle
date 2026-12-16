extends SceneTree
const Board = preload("res://scripts/board.gd")
const Campaign = preload("res://scripts/campaign.gd")
var checks := 0
var failures := 0
var main
var store
func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL CAMPAIGN: "+description)
func _initialize() -> void: call_deferred("run")
func touch(down: bool, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index=8
	event.pressed=down
	event.position=main.stage.get_global_transform()*pos
	main._input(event)
func drag_piece(slot: int, at: Vector2i) -> void:
	var shape: Array = main.model.hand[slot].shape
	var dimensions := Vector2(Board.shape_size(shape))
	touch(true,main.view.tray_rect(slot).get_center())
	var target: Vector2 = main.view.ORIGIN+Vector2(at)*main.view.CELL+Vector2(dimensions.x*.5,dimensions.y)*main.view.CELL+Vector2(0,main.view.DRAG_LIFT)
	var motion := InputEventScreenDrag.new()
	motion.index=8
	motion.position=main.stage.get_global_transform()*target
	main._input(motion)
	check(main.view.anchor==at,"touch preview targets exact campaign destination")
	touch(false,target)
func button_start(prefix: String) -> Button:
	for node in main.ui.get_children():
		if node is Button and node.text.begins_with(prefix): return node
	return null
func run() -> void:
	await process_frame
	store=root.get_node("Store")
	store.data=store.defaults()
	var campaigns := Campaign.levels()
	check(campaigns.size()==50 and Campaign.chapters().size()==5,"campaign has fifty levels in five worlds")
	var distinct_maps: Dictionary = {}
	for level in campaigns:
		var board=Board.new()
		Campaign.begin(board,int(level.id))
		var geometry := str(level.initial.map(func(row): return row.map(func(cell): return cell!=0)))
		check(not distinct_maps.has(geometry),"starting geometry is unique")
		distinct_maps[geometry] = true
		check(not Campaign.won(board),"level does not begin already won")
		check(Board.restore(board.snapshot())!=null,"new level save is valid")
		var moves: Array=[]
		for move in level.solution:
			var result: Dictionary=board.place(int(move.slot),Vector2i(int(move.at[0]),int(move.at[1])))
			check(not result.is_empty(),"authored solution is legal in actual Board.place")
			moves.append(board.score)
			var restored=Board.restore(JSON.parse_string(JSON.stringify(board.snapshot())))
			check(restored!=null and restored.snapshot()==board.snapshot(),"mid-level JSON save restores exact goals, board, hand and queue")
			board=restored
		check(Campaign.won(board) and not Campaign.failed(board),"authored solution wins within free move limit")
		print("CAMPAIGN LEVEL ",int(level.id)," SOLVED / ",board.moves," moves / ",board.score," points")
		check(store.complete_campaign(board),"victory is saved atomically")
		check(not store.complete_campaign(board),"repeated completion callback cannot grant again")
		check(int(store.data.campaign.stars[str(int(level.id))])==3,"authored route earns three stars")
		if int(level.id)==10:
			check("ion" in store.data.themes and int(store.data.campaign.next)==11,"world one preserves ION and unlocks world two")
	check(store.data.campaign.completed.size()==50 and "ion" in store.data.themes,"five worlds are beatable without purchases")
	check(store.purchase("ion",-1),"earned theme can actually be selected")
	store.load_data()
	check(store.data.theme=="ion" and store.data.campaign.completed.size()==50 and store.data.campaign.stars.size()==50,"theme, rating and progress persist after reload")
	# First complete player flow, using the real scene and touch controller.
	store.data=store.defaults()
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.1).timeout
	var play:=button_start("Graj — poziom 1")
	check(play!=null,"home gives one obvious level-one action")
	play.pressed.emit()
	check(main.screen=="game" and main.model.mode=="campaign","one tap starts campaign instead of mode chooser or shop")
	drag_piece(0,Vector2i(5,7))
	await create_timer(.42).timeout
	check(main.screen=="campaign_result" and not main.model.ended and int(store.data.campaign.next)==1,"level-one win waits for acceptance so Undo can precede rewards")
	button_start("Graj — poziom 2").pressed.emit()
	var attempt: String=main.model.campaign.attempt
	drag_piece(0,Vector2i(0,5))
	drag_piece(1,Vector2i(0,0))
	drag_piece(2,Vector2i(2,2))
	check(main.screen=="campaign_rescue" and main.model.campaign.failed,"level-two mistakes reach actual failure/rescue screen")
	check(store.data.tester.rescue.offers==1 and store.data.tester.rescue.awarded==0,"offer is counted without inventing earned rewards")
	var same=main.model.snapshot()
	var legacy=Board.new()
	legacy.begin("classic")
	store.data.session=legacy.snapshot()
	store.save()
	store.load_data()
	main.play_campaign()
	check(main.model.snapshot()==same and main.screen=="campaign_rescue","restart restores same failed attempt and rescue preview")
	check(store.data.tester.rescue.offers==1,"reopening an offer does not double-count it")
	check(store.claim_campaign_rescue(attempt),"earned transaction restores the same attempt")
	var rescued=Board.restore(store.data.campaign.session)
	check(rescued!=null and rescued.has_moves() and rescued.score==same.score and rescued.campaign.attempt==attempt and rescued.campaign.rescue_used,"rescue keeps score/goal/run and guarantees a legal move")
	check(not store.claim_campaign_rescue(attempt),"duplicate SDK earned callback cannot grant second rescue")
	store.load_data()
	check(not store.claim_campaign_rescue(attempt),"relaunch cannot grant second rescue")
	check(Board.restore(store.data.session).snapshot()==legacy.snapshot(),"campaign and rescue preserve the old Classic save")
	main.play_campaign()
	var plan: Dictionary=same.campaign.plan
	drag_piece(0,Vector2i(int(plan.at[0]),int(plan.at[1])))
	await create_timer(.42).timeout
	check(main.screen=="campaign_result","concrete level-two rescue makes real progress and wins")
	main.start_campaign(2)
	drag_piece(0,Vector2i(0,5));drag_piece(1,Vector2i(0,0));drag_piece(2,Vector2i(2,2))
	var old: String=main.model.campaign.attempt
	button_start("Zagraj ponownie za darmo").pressed.emit()
	check(main.screen=="game" and main.model.campaign.attempt!=old and not main.model.campaign.rescue_used,"free retry immediately creates a fresh attempt")
	check(not store.claim_campaign_rescue(old),"late callback from an abandoned attempt cannot change a new attempt")
	# Recover a crash between the last valid move checkpoint and victory bookkeeping.
	main.start_campaign(1)
	main.model.place(0,Vector2i(5,7))
	main.checkpoint()
	main.menu()
	main.play_campaign()
	await create_timer(.42).timeout
	check(main.screen=="campaign_result" and not main.model.ended and main.model.can_undo(),"saved winning move reopens before settlement and remains undoable")
	# A completely full grid receives an explicit 3x3 clearance, not a bogus fitted piece.
	main.start_campaign(2)
	main.model.cells.fill(2)
	main.campaign_failure()
	check(main.model.campaign.plan.clear.size()==9,"full board plan discloses exactly nine highlighted cells")
	var full_attempt: String=main.model.campaign.attempt
	check(store.claim_campaign_rescue(full_attempt),"full-board plan is a valid earned transaction")
	rescued=Board.restore(store.data.campaign.session)
	check(rescued.cells.count(0)==9 and rescued.has_moves(),"full board rescue actually frees the shown area and fits")
	# Daily stamps are cumulative unique completed dates, not a fragile streak.
	store.data=store.defaults()
	for date in ["2026-01-01","2026-01-03","2026-02-15","2026-04-20"]: store.daily_reward(date)
	check(store.daily_stamps()==4 and not "tidal" in store.data.themes,"four different days do not unlock early")
	store.daily_reward("2026-04-20")
	check(store.daily_stamps()==4,"replaying the same day never duplicates a stamp")
	store.daily_reward("2026-11-29")
	check(store.daily_stamps()==5 and "tidal" in store.data.themes,"five non-consecutive days unlock TIDAL")
	check(store.purchase("tidal",-1),"Daily reward theme is usable")
	store.save();store.load_data()
	check(store.daily_stamps()==5 and store.data.theme=="tidal","stamps and Daily theme persist")
	# Existing 1.5 data gains campaign defaults without losing paid ownership or balances.
	var old_save=store.defaults()
	old_save.erase("campaign");old_save.erase("tester")
	old_save.neon_plus=true;old_save.ad_free=true
	old_save.themes.append("cyber_galaxy");old_save.effects.append("nova")
	old_save.coins=123;old_save.boosts={"hammer":7,"shuffle":9};old_save.best.classic=9876
	var f=FileAccess.open(store.PATH,FileAccess.WRITE);f.store_string(JSON.stringify(old_save));f.close()
	store.load_data()
	check(store.data.neon_plus and store.data.coins==123 and store.data.boosts.hammer==7 and store.data.best.classic==9876 and store.data.campaign.next==1,"1.5 save migrates campaign and keeps purchases/inventory/records")
	main.queue_free()
	root.get_node("Sound").shutdown()
	await create_timer(.15).timeout
	print("CAMPAIGN CHECKS: %d passed; %d failures" % [checks-failures,failures])
	quit(0 if failures==0 else 1)
