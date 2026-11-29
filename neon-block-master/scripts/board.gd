class_name PuzzleBoard
extends RefCounted
## Pure deterministic rules. Cell values are palette indices (0 means empty).
const Campaign = preload("res://scripts/campaign.gd")
const SIZE := 8
const SHAPES := [
	[[0,0]], [[0,0],[1,0]], [[0,0],[1,0],[2,0]],
	[[0,0],[1,0],[2,0],[3,0]], [[0,0],[1,0],[2,0],[3,0],[4,0]],
	[[0,0],[1,0],[0,1],[1,1]], [[0,0],[0,1],[1,1]],
	[[0,0],[0,1],[0,2],[1,2]], [[0,0],[1,0],[2,0],[1,1]],
	[[1,0],[2,0],[0,1],[1,1]], [[0,0],[1,0],[1,1],[2,1]],
	[[0,0],[1,0],[2,0],[0,1],[1,1],[2,1]],
	[[0,0],[1,0],[2,0],[0,1],[1,1],[2,1],[0,2],[1,2],[2,2]]]
var cells: Array = []
var hand: Array = []
var score := 0
var combo := 0
var moves := 0
var lines := 0
var run_id := ""
var completion_recorded := false
var undo_state: Dictionary = {}
var refill_receipts: Array = []
var refill_request: Dictionary = {}
var refill_offers: Array = []
var mode := "classic"
var remaining := 180.0
var day := ""
var target := 1600
var ended := false
var revived := false
var campaign: Dictionary = {}
var rng := RandomNumberGenerator.new()

func _init() -> void:
	cells.resize(64)
	cells.fill(0)

func begin(game_mode: String, date: String = "") -> void:
	mode = game_mode
	day = date
	if mode == "daily":
		rng.seed = date.hash()
		target = 1400 + (date.hash() % 5) * 200
	else:
		rng.randomize()
	deal()

static func shape_size(shape: Array) -> Vector2i:
	var size := Vector2i.ONE
	for p in shape:
		size.x = maxi(size.x, int(p[0]) + 1)
		size.y = maxi(size.y, int(p[1]) + 1)
	return size

func can_place(shape: Array, at: Vector2i) -> bool:
	if shape.is_empty(): return false
	for p in shape:
		var x := at.x + int(p[0])
		var y := at.y + int(p[1])
		if x < 0 or y < 0 or x >= SIZE or y >= SIZE: return false
		if cells[y * SIZE + x] != 0: return false
	return true

func fits(shape: Array) -> bool:
	for y in SIZE:
		for x in SIZE:
			if can_place(shape, Vector2i(x,y)): return true
	return false

func has_moves() -> bool:
	for piece in hand:
		if not piece.is_empty() and fits(piece.shape): return true
	return false

func deal() -> void:
	if mode=="campaign":
		Campaign.deal(self)
		return
	hand.clear()
	for i in 3:
		var shape: Array = SHAPES[rng.randi_range(0, SHAPES.size()-1)].duplicate(true)
		for rotation in rng.randi_range(0,3):
			var rotated: Array = []
			var h := shape_size(shape).y
			for p in shape: rotated.append([h-1-int(p[1]), int(p[0])])
			shape = rotated
		hand.append({"shape":shape, "color":rng.randi_range(1,5)})
	# At least one playable piece at a refill, if any shape can fit.
	# Existing pieces are never replaced after individual placements.
	if not has_moves():
		var candidates: Array = []
		for shape in SHAPES:
			if fits(shape): candidates.append(shape)
		if not candidates.is_empty():
			hand[0].shape = candidates[rng.randi_range(0,candidates.size()-1)].duplicate(true)

func place(index: int, at: Vector2i) -> Dictionary:
	if mode=="campaign" and (campaign.failed or Campaign.won(self)): return {}
	if ended or index < 0 or index >= hand.size() or hand[index].is_empty(): return {}
	var piece: Dictionary = hand[index]
	if not can_place(piece.shape, at): return {}
	if mode in ["campaign","classic"] and not completion_recorded: undo_state=snapshot(false)
	var placed: Array = []
	for p in piece.shape:
		var x := at.x+int(p[0])
		var y := at.y+int(p[1])
		cells[y*SIZE+x] = piece.color
		placed.append({"x":x,"y":y,"color":piece.color})
	var rows: Array = []
	var columns: Array = []
	for y in SIZE:
		var full := true
		for x in SIZE:
			if cells[y*SIZE+x] == 0: full = false
		if full: rows.append(y)
	for x in SIZE:
		var full := true
		for y in SIZE:
			if cells[y*SIZE+x] == 0: full = false
		if full: columns.append(x)
	var cleared: Array = []
	for y in SIZE:
		for x in SIZE:
			if y in rows or x in columns:
				cleared.append({"x":x,"y":y,"color":cells[y*SIZE+x]})
	for c in cleared: cells[c.y*SIZE+c.x] = 0
	var count := rows.size() + columns.size()
	combo = combo + 1 if count > 0 else 0
	var points: int = piece.shape.size()*10 + count*100 + maxi(0,count-1)*75 + maxi(0,combo-1)*50
	score += points
	moves += 1
	lines += count
	var seconds := 0
	if mode == "time" and count >= 2:
		seconds = mini(15, count*3)
		remaining += seconds
	hand[index] = {}
	if hand.all(func(p): return p.is_empty()): deal()
	var result := {"points":points,"lines":count,"cleared":cleared,"seconds":seconds,"placed":placed,"rows":rows,"columns":columns}
	if mode=="campaign": Campaign.progress(self,result)
	return result

func revive() -> bool:
	if revived or mode in ["daily","campaign"] or (mode == "time" and remaining <= 0): return false
	undo_state={}
	revived = true
	ended = false
	# Explicit reward: clear the central four rows, then deal a new hand.
	for y in range(2,6):
		for x in SIZE: cells[y*SIZE+x] = 0
	deal()
	return true

func shuffle_hand() -> bool:
	if ended or mode in ["daily","campaign"] or cells.all(func(v): return v != 0): return false
	undo_state={}
	deal()
	return true

func hammer(at: Vector2i) -> Array:
	if mode=="campaign" and (campaign.failed or int(campaign.get("bonus_hammer",0))<1 or Campaign.won(self)): return []
	if ended or mode=="daily" or at.x < 0 or at.y < 0 or at.x >= SIZE or at.y >= SIZE: return []
	var cleared: Array = []
	for y in range(maxi(0,at.y-1),mini(SIZE,at.y+2)):
		for x in range(maxi(0,at.x-1),mini(SIZE,at.x+2)):
			if cells[y*SIZE+x] != 0:
				cleared.append({"x":x,"y":y,"color":cells[y*SIZE+x]})
				cells[y*SIZE+x] = 0
	if not cleared.is_empty(): undo_state={}
	if mode=="campaign" and not cleared.is_empty():
		campaign.bonus_hammer = 0
		for cell in cleared:
			var point: Array = [cell.x,cell.y]
			if point in campaign.markers:
				campaign.markers.erase(point)
				campaign.collected += 1
	return cleared

func snapshot(with_undo := true) -> Dictionary:
	var result := {"cells":cells.duplicate(),"hand":hand.duplicate(true),"score":score,"combo":combo,
		"moves":moves,"lines":lines,"mode":mode,"remaining":remaining,"day":day,"target":target,
		"ended":ended,"revived":revived,"run_id":run_id,"completion_recorded":completion_recorded,"rng_state":str(rng.state),"rng_seed":str(rng.seed),"campaign":campaign.duplicate(true),"refill_receipts":refill_receipts.duplicate(),"refill_request":refill_request.duplicate(),"refill_offers":refill_offers.duplicate()}
	if with_undo: result["undo_state"]=undo_state.duplicate(true)
	return result

static func restore(data: Dictionary, allow_undo := true) -> PuzzleBoard:
	if not data.get("cells") is Array or data.cells.size() != 64: return null
	for v in data.cells:
		if not (v is float or v is int) or v < 0 or v > 5 or int(v) != v: return null
	if not data.get("hand") is Array or data.hand.size() != 3: return null
	for piece in data.hand:
		if not piece is Dictionary: return null
		if piece.is_empty(): continue
		if not piece.get("shape") is Array or piece.shape.is_empty() or piece.shape.size() > 9: return null
		var color_value = piece.get("color")
		if not (color_value is int or color_value is float): return null
		if color_value < 1 or color_value > 5 or int(color_value) != color_value: return null
		var seen: Array = []
		for p in piece.shape:
			if not p is Array or p.size() != 2: return null
			for v in p:
				if not (v is float or v is int) or v < 0 or v > 4 or int(v) != v: return null
			if p in seen: return null
			seen.append(p)
	if not data.get("mode","") in ["classic","time","daily","campaign"]: return null
	if data.mode=="campaign" and not Campaign.valid(data.get("campaign")): return null
	for key in ["score","combo","moves","lines","target","remaining"]:
		var v = data.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v < 0 or v > 1000000000: return null
	if not data.get("day","") is String: return null
	if not data.get("rng_seed","") is String or not data.get("rng_state","") is String: return null
	if not data.rng_seed.is_valid_int() or not data.rng_state.is_valid_int(): return null
	if not data.get("ended") is bool or not data.get("revived") is bool: return null
	if not data.get("run_id","") is String or not data.get("completion_recorded",false) is bool: return null
	var previous=data.get("undo_state",{})
	if not previous is Dictionary or (not allow_undo and not previous.is_empty()): return null
	var undo_board=null
	if not previous.is_empty():
		undo_board=restore(previous,false)
		if undo_board==null or undo_board.mode!=data.mode or undo_board.moves+1!=int(data.moves) or undo_board.ended or undo_board.completion_recorded: return null
		if data.mode=="campaign" and undo_board.campaign.attempt!=data.campaign.attempt: return null
		if data.mode!="campaign" and undo_board.run_id!=data.get("run_id",""): return null
	var receipts=data.get("refill_receipts",[])
	if not receipts is Array or receipts.size()>2: return null
	for receipt in receipts:
		if not receipt is String or receipt.length()!=32 or not receipt.is_valid_hex_number(): return null
	if receipts.size()==2 and receipts[0]==receipts[1]: return null
	var request=data.get("refill_request",{})
	if not request is Dictionary: return null
	if not request.is_empty():
		if not request.get("id") is String or request.id.length()!=32 or not request.id.is_valid_hex_number() or not request.get("kind") in ["rotate","undo","hammer","shuffle"]: return null
	var offers=data.get("refill_offers",[])
	if not offers is Array or offers.size()>8: return null
	for offer in offers:
		if not offer is String or offer.length()>24: return null
	var b := PuzzleBoard.new()
	b.undo_state=undo_board.snapshot(false) if undo_board!=null else {}
	b.refill_receipts=receipts.duplicate();b.refill_request=request.duplicate();b.refill_offers=offers.duplicate()
	b.run_id=data.get("run_id","")
	b.completion_recorded=data.get("completion_recorded",false)
	b.cells = data.cells.duplicate()
	b.hand = data.hand.duplicate(true)
	# JSON numbers are floats. Restore the same canonical integer grid/figures.
	for index in b.cells.size(): b.cells[index] = int(b.cells[index])
	for piece in b.hand:
		if piece.is_empty(): continue
		piece.color = int(piece.color)
		for point in piece.shape:
			point[0] = int(point[0])
			point[1] = int(point[1])
	for key in ["score","combo","moves","lines","target"]: b.set(key, int(data[key]))
	b.campaign = data.get("campaign",{}).duplicate(true)
	if data.mode=="campaign": Campaign.canonicalize(b.campaign)
	b.mode = data.mode
	b.remaining = float(data.remaining)
	b.day = data.day
	b.ended = data.ended
	b.revived = data.revived
	b.rng.seed = int(data.rng_seed)
	b.rng.state = int(data.rng_state)
	return b


static func rotated(shape: Array) -> Array:
	var result: Array=[]
	var height:=shape_size(shape).y
	for point in shape: result.append([height-1-int(point[1]),int(point[0])])
	return result

static func shape_key(shape: Array) -> String:
	var points: PackedStringArray=[]
	for point in shape: points.append("%d,%d" % [int(point[0]),int(point[1])])
	points.sort()
	return ";".join(points)

func can_rotate(index: int) -> bool:
	if ended or completion_recorded or mode=="daily" or index<0 or index>=hand.size() or hand[index].is_empty(): return false
	if mode=="campaign" and (campaign.failed or Campaign.won(self)): return false
	return shape_key(hand[index].shape)!=shape_key(rotated(hand[index].shape))

func rotate_piece(index: int) -> bool:
	if not can_rotate(index): return false
	hand[index].shape=rotated(hand[index].shape)
	undo_state={}
	return true

func can_undo() -> bool:
	return mode in ["campaign","classic"] and not ended and not completion_recorded and not undo_state.is_empty()

func undo_move() -> bool:
	if not can_undo(): return false
	var previous=restore(undo_state,false)
	if previous==null: return false
	for key in ["cells","hand","score","combo","moves","lines","campaign"]: set(key,previous.get(key))
	rng.seed=previous.rng.seed; rng.state=previous.rng.state
	undo_state={}
	return true
