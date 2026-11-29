extends "res://tests/monetization.gd"
const Rules=preload("res://scripts/booster_rules.gd")
const BillingFixture=preload("res://tests/billing.gd")
func classic():
	var b=Board.new();b.begin("classic");b.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
	b.hand=[{"shape":[[0,0]],"color":1},{"shape":[[0,0],[0,1],[1,1]],"color":2},{"shape":[[0,0],[1,0]],"color":3}]
	return b
func store_board(b) -> void:
	store.save_board(b);store.save()
func find_button(prefix:String):
	for item in main.ui.find_children("*","Button",true,false):
		if item.text.begins_with(prefix): return item
	return null
func run() -> void:
	await process_frame;store=root.get_node("Store");ads=root.get_node("Ads");store.data=store.defaults()
	# Old player inventories and premium purchases survive one-time trial migration.
	var historical=store.defaults();historical.erase("tactical");historical.erase("booster_metrics");historical.erase("purchase_metrics");historical.boosts={"hammer":7,"shuffle":19};historical.coins=234;historical.neon_plus=true
	store.data=historical;check(store.save(),"old progress remains valid before tactical migration");store.load_data()
	check(store.data.tactical.rotate==1 and store.data.tactical.trial_granted and store.data.boosts.hammer==7 and store.data.boosts.shuffle==19 and store.data.coins==234 and store.data.neon_plus,"migration grants exactly one trial rotation without changing old purchases or coins")
	var b=classic();store_board(b)
	check(not store.apply_tactical(b.run_id,"rotate",0) and store.data.tactical.rotate==1,"single square cannot consume rotation")
	check(store.apply_tactical(b.run_id,"rotate",1) and store.data.tactical.rotate==0,"asymmetric rotation commits only once")
	store.load_data();check(store.data.tactical.rotate==0 and not store.apply_tactical(b.run_id,"rotate",1),"reload does not replenish the one-time trial")
	for shape in Board.SHAPES:
		var turned=shape.duplicate(true)
		for i in 4: turned=Board.rotated(turned)
		check(Board.shape_key(shape)==Board.shape_key(turned),"four normalized turns recover original geometry")
	# Simultaneous row+column clear, third-slot deal, combo and RNG restore exactly.
	b=classic();b.cells.fill(0)
	for i in 7: b.cells[i]=1;b.cells[(i+1)*8+7]=1
	b.hand=[{},{},{"shape":[[0,0]],"color":4}];b.combo=2
	var before=b.snapshot(false);var result=b.place(2,Vector2i(7,0));var dealt=b.hand.duplicate(true)
	check(result.lines==2 and b.combo==3 and b.hand.all(func(p):return not p.is_empty()),"test move actually clears two axes and deals three fresh pieces")
	check(b.undo_move() and b.snapshot(false)==before,"Undo restores all cells, hand, score, combo, queue and RNG")
	b.place(2,Vector2i(7,0));check(b.hand==dealt,"replaying undone refill draws exactly the same three figures")
	store.data=store.defaults();store.data.tactical.undo=2;store_board(b)
	var coins:int=int(store.data.coins)
	check(store.apply_tactical(b.run_id,"undo"),"owned undo is atomic with board restoration")
	store.load_data();check(store.data.tactical.undo==1 and not store.saved_board(b.run_id).can_undo() and not store.apply_tactical(b.run_id,"undo") and store.data.coins==coins,"reload cannot refund or reuse a consumed undo or mint coins")
	var malformed=b.snapshot();malformed.undo_state=malformed.duplicate(true);check(Board.restore(malformed)==null,"nested undo snapshots are rejected without unbounded recursion")
	for mode in ["time","daily"]:
		b=Board.new();b.begin(mode);b.place(0,Vector2i.ZERO);check(not b.can_undo(),"Undo disabled in "+mode)
	b=classic();b.place(0,Vector2i.ZERO);check(b.rotate_piece(1) and not b.can_undo(),"other tool commits invalidate old undo history rather than reimbursing spent tools")
	for definition in main_campaign_levels():
		var campaign_board=Board.new();campaign_board.Campaign.begin(campaign_board,int(definition.id))
		for move in definition.solution:
			var checkpoint=campaign_board.snapshot(false)
			campaign_board.place(int(move.slot),Vector2i(int(move.at[0]),int(move.at[1])))
			check(campaign_board.undo_move() and campaign_board.snapshot(false)==checkpoint,"Undo restores actual goals/queue on campaign level "+str(definition.id))
			campaign_board.place(int(move.slot),Vector2i(int(move.at[0]),int(move.at[1])))
	var failed_store=load("res://tests/billing_failed_store.gd").new();failed_store.data=failed_store.defaults();var fail_board=classic();failed_store.save_board(fail_board)
	var unchanged=failed_store.data.duplicate(true)
	check(not failed_store.apply_tactical(fail_board.run_id,"rotate",1) and failed_store.data==unchanged,"failed disk save rolls back tactical spend and orientation atomically")
	failed_store.free()
	# Refill rewards are per attempt, inventory-only and share a cap across kinds.
	store.data=store.defaults();store.data.tactical.rotate=0;b=classic();b.place(0,Vector2i.ZERO);store_board(b)
	var token:String=store.begin_refill(b.run_id,"rotate")
	check(not token.is_empty() and store.claim_refill(b.run_id,"rotate",token) and not store.claim_refill(b.run_id,"rotate",token),"earned rotation increments exactly one despite duplicate callback")
	check(store.data.tactical.rotate==1 and store.saved_board(b.run_id).refill_receipts.size()==1,"reward grants inventory without applying the rotation")
	check(store.apply_tactical(b.run_id,"rotate",1),"player independently chooses rewarded rotation use")
	b=store.saved_board(b.run_id);b.place(2,Vector2i(4,4));store_board(b)
	token=store.begin_refill(b.run_id,"undo");check(store.claim_refill(b.run_id,"undo",token),"second shared refill may select Undo instead of Rotate")
	check(store.apply_tactical(b.run_id,"undo") and store.saved_board(b.run_id).refill_receipts.size()==2,"Undo preserves two-refill limit instead of rolling back earned receipts")
	b=store.saved_board(b.run_id);b.place(2,Vector2i(4,4));store_board(b)
	store.load_data();check(Rules.useful(store.saved_board(b.run_id),"undo") and store.begin_refill(b.run_id,"undo").is_empty(),"restart cannot bypass shared two-refill cap even when Undo is useful")
	# Controller: victory is undoable before reward accounting, then cannot be farmed.
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await create_timer(1).timeout
	store.data=store.defaults();store.data.tactical.undo=3;main.start_campaign(1);var win_before=main.model.snapshot(false)
	main.apply_move(0,Vector2i(5,7));await create_timer(.42).timeout
	check(main.screen=="campaign_result" and not main.model.ended and store.data.coins==0 and store.data.campaign.completed.is_empty(),"winning result waits for acceptance before coins and completion")
	main.open_tactical("undo");main.use_panel_booster("undo")
	check(main.screen=="game" and main.model.snapshot(false)==win_before and store.data.tactical.undo==2 and store.data.coins==0,"campaign Undo restores goals and initial hand before settlement")
	main.apply_move(0,Vector2i(5,7));await create_timer(.42).timeout
	check(main.commit_campaign_result() and store.data.coins==20 and store.data.campaign.completed==[1],"accepting replayed victory grants its ordinary reward exactly once")
	check(not store.apply_tactical(main.run_key(),"undo") and main.commit_campaign_result() and store.data.coins==20,"settled win cannot be undone or farmed")
	# Rotation preview cancellation leaves both hand and inventory unchanged.
	main.new_game("classic");main.model.hand=classic().hand;main.checkpoint();store.data.tactical.rotate=1;store.save()
	var hand=main.model.hand.duplicate(true);main.open_tactical("rotate");main.use_panel_booster("rotate");main.rotation_preview(1)
	check(main.screen=="rotate_preview" and main.model.hand==hand and store.data.tactical.rotate==1,"preview does not mutate or spend before confirmation")
	main.return_booster_board();check(main.model.hand==hand and store.data.tactical.rotate==1,"cancelled preview costs nothing")
	main.use_panel_booster("rotate");main.rotation_preview(1);find_button("Potwierdź").pressed.emit()
	check(main.screen=="game" and main.model.hand[1].shape==Board.rotated(hand[1].shape) and store.data.tactical.rotate==0,"confirmation rotates precisely selected tray slot once")
	# Actual adapter callbacks: dismissal, offline, duplicated earned, reload and late callbacks.
	var old_reward=RewardedAd._plugin;var old_loader=RewardedAdLoader._plugin;var old_adapter=ads.adapter
	RewardedAd._plugin=native_reward;RewardedAdLoader._plugin=native_reward
	adapter=load("res://tests/reward_retry_probe.gd").new();adapter.initialized=true;adapter.consent_ready=true;adapter.webview_ready=true;ads.adapter=adapter
	adapter.changed.connect(func():ads.availability_changed.emit());adapter.visibility.connect(func(active):ads.fullscreen=active;ads.fullscreen_changed.emit(active));adapter.reward_presented.connect(func():ads.reward_presented.emit());adapter.reward_failed.connect(func():ads.last_reward=ads.previous_reward_time)
	main.new_game("classic");main.model.hand=classic().hand;main.apply_move(0,Vector2i.ZERO);store.data.tactical.undo=0;main.checkpoint()
	native_reward.mode="close";ads.last_reward=-10000;adapter.load_rewarded();await frames();main.open_tactical("undo")
	var saved_hand=main.model.hand.duplicate(true);main.watch_booster_refill();await frames()
	check(store.data.tactical.undo==0 and main.model.refill_receipts.is_empty() and main.model.hand==saved_hand and main.screen=="tactical","dismissed ad keeps board and inventory, with immediate return option")
	check(store.data.booster_metrics.undo.shown==1 and store.data.booster_metrics.undo.awarded==0,"shown and earned booster metrics remain separate")
	drop_reward();native_reward.mode="offline";adapter.retry();ads.last_reward=-10000;await frames();main.watch_booster_refill();await frames()
	check(not ads.fullscreen and store.data.tactical.undo==0 and main.screen=="tactical","offline ad does not trap player or grant an item")
	native_reward.mode="earned";adapter.retry();await frames();main.watch_booster_refill();await frames()
	check(store.data.tactical.undo==1 and main.model.refill_receipts.size()==1 and main.model.hand==saved_hand,"earned duplicated callback grants one item and preserves current board")
	check(store.data.booster_metrics.undo.shown==2 and store.data.booster_metrics.undo.awarded==1,"per-kind metrics record two shows but only one reward")
	store.load_data();check(store.data.tactical.undo==1 and store.saved_board(main.run_key()).refill_receipts.size()==1,"earned item and cap persist across relaunch")
	main.use_panel_booster("undo");check(store.data.tactical.undo==0 and main.model.moves==0,"rewarded Undo is used only after player explicitly chooses Use")
	main.new_game("time");main.open_tactical("rotate");var remaining:float=main.model.remaining;main._process(100)
	check(main.model.remaining==remaining and not Rules.useful(main.model,"undo"),"Time Attack is paused in panel and Undo remains unavailable")
	root.get_node("Sound").set_ad_active(true);check(root.get_node("Sound").music.stream_paused,"game audio is paused during fullscreen ad");root.get_node("Sound").set_ad_active(false)
	# Billing: exact new payload, parent's choice, unavailable offer hidden and restoration.
	var billing=root.get_node("Billing");var previous_native=billing.native;var native=BillingFixture.NativeProbe.new();billing.native=native;billing.state="ready";billing.busy=false
	billing._native_event(JSON.stringify({"type":"catalog","products":[{"id":billing.TACTICAL,"price":"4,99 zł"},{"id":billing.PACK,"price":"6,99 zł"},{"id":billing.PLUS,"price":"14,99 zł"}]}))
	main.premium_shop();check(main.ui.find_children("*","Button",true,false).any(func(node):return node.text=="Kup za 4,99 zł"),"tactical purchase price comes from returned Billing catalog")
	main.parent_purchase(billing.TACTICAL);check(main.screen=="parent_gate","new product routes through existing parent gate")
	var gate=load("res://scripts/parent_gate.gd").new();var rotations:int=int(store.data.tactical.rotate);var undos:int=int(store.data.tactical.undo);var legacy_pack=store.data.boosts.duplicate()
	check(billing.purchase(billing.TACTICAL,gate,str(gate.left*gate.right)) and native.buys==[billing.TACTICAL],"correct parent challenge launches new product checkout once")
	billing._native_event('{"type":"cancelled"}');check(store.data.tactical.rotate==rotations and store.data.tactical.undo==undos,"cancelled tactical purchase grants nothing")
	billing._native_event('{"type":"pending"}');check(store.data.tactical.rotate==rotations and store.data.tactical.undo==undos,"pending tactical payment never grants early")
	billing._native_event('{"type":"error","code":"disconnected"}');check(not billing.busy and store.data.tactical.rotate==rotations and store.data.tactical.undo==undos,"interrupted tactical checkout retains inventory without inventing a transaction")
	billing._native_event('{"type":"connected"}')
	billing._native_event(JSON.stringify({"type":"verified","id":billing.TACTICAL,"receipt":"f".repeat(64)}));store.load_data();billing._native_event(JSON.stringify({"type":"verified","id":billing.TACTICAL,"receipt":"f".repeat(64)}))
	check(store.data.tactical.rotate==rotations+5 and store.data.tactical.undo==undos+3 and store.data.boosts==legacy_pack,"verified tactical pack grants 5/3 once after reload, without changing existing paid hammers/shuffles")
	check(store.data.purchase_metrics[billing.TACTICAL].opened==1 and store.data.purchase_metrics[billing.TACTICAL].checkout==1 and store.data.purchase_metrics[billing.TACTICAL].confirmed==1,"offer opening, checkout and verified transaction are distinct local counters")
	billing.products.erase(billing.TACTICAL);main.premium_shop();check(not main.ui.find_children("*","Button",true,false).any(func(node):return node.text=="Kup za 4,99 zł"),"unavailable tactical offer hides its purchase button")
	billing.native=previous_native;billing.products={};billing.busy=false
	drop_reward();adapter.free();ads.adapter=old_adapter;RewardedAd._plugin=old_reward;RewardedAdLoader._plugin=old_loader;adapter=null;native_reward=null;native_auto=null
	for i in 5: await process_frame
	main.queue_free();root.get_node("Sound").shutdown();await create_timer(.15).timeout
	print("TACTICS CHECKS: %d passed; %d failures" % [checks-failures,failures]);quit(0 if failures==0 else 1)

func main_campaign_levels() -> Array:
	return load("res://scripts/campaign.gd").levels()
