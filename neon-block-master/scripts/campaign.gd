extends RefCounted
## Data-driven chapter. Board.place is the only rule engine used for its solutions.
static var cached: Array = []
static var cached_chapters: Array = []

static func chapters() -> Array:
	if cached_chapters.is_empty():
		var index = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/index.json"))
		if index is Dictionary:
			for path in index.get("chapters",[]):
				var data = JSON.parse_string(FileAccess.get_file_as_string(path))
				if data is Dictionary: cached_chapters.append(data)
	return cached_chapters

static func levels() -> Array:
	if cached.is_empty():
		for chapter in chapters(): cached.append_array(chapter.get("levels",[]))
	return cached

static func star_rating(board) -> int:
	var par: int = definition(int(board.campaign.level)).solution.size()
	if board.campaign.rescue_used or board.moves > par+2: return 1
	return 3 if board.moves <= par else 2

static func definition(id: int) -> Dictionary:
	for entry in levels():
		if int(entry.id)==id: return entry
	return {}
static func begin(board, id: int) -> void:
	var level := definition(id)
	board.mode = "campaign"
	board.rng.seed = id
	board.campaign = {"level":id,"attempt":Crypto.new().generate_random_bytes(16).hex_encode(),"cursor":0,"limit":int(level.move_limit),"rows":0,"columns":0,"doubles":0,"markers":level.markers.duplicate(true),"collected":0,"failed":false,"offered":false,"rescue_used":false,"plan":{},"bonus_hammer":0,"hammer_hint_seen":false,"hammer_offer_seen":false,"rescue_ready_offer_seen":false}
	for y in 8:
		for x in 8: board.cells[y*8+x] = int(level.initial[y][x])
	canonicalize(board.campaign)
	board.deal()
static func deal(board) -> void:
	var pieces: Array = definition(int(board.campaign.level)).pieces
	board.hand.clear()
	for slot in 3:
		var index := int(board.campaign.cursor)
		board.hand.append({"shape":pieces[index].duplicate(true),"color":index%5+1} if index<pieces.size() else {})
		board.campaign.cursor = index+1
		if not board.hand[slot].is_empty():
			for point in board.hand[slot].shape:
				point[0] = int(point[0]); point[1] = int(point[1])
static func progress(board, result: Dictionary) -> void:
	var c: Dictionary = board.campaign
	c.rows += result.rows.size()
	c.columns += result.columns.size()
	if result.lines>=2: c.doubles += 1
	for cell in result.cleared:
		var marker: Array = [cell.x,cell.y]
		if marker in c.markers:
			c.markers.erase(marker)
			c.collected += 1
static func won(board) -> bool:
	var goal: Dictionary = definition(int(board.campaign.level)).goals
	for key in goal:
		if int(board.campaign.get("collected" if key=="markers" else key,0))<int(goal[key]): return false
	return true
static func failed(board) -> bool:
	return not won(board) and (board.moves>=int(board.campaign.limit) or not board.has_moves())
static func goals_text(board, language: String) -> String:
	var parts: PackedStringArray = []
	var names := {"rows":["Rzędy","Rows"],"columns":["Kolumny","Columns"],"markers":["Oznaczone pola","Marked cells"],"doubles":["Podwójne linie","Double clears"]}
	var goals: Dictionary = definition(int(board.campaign.level)).goals
	for key in goals:
		var current := mini(int(goals[key]),int(board.campaign.get("collected" if key=="markers" else key,0)))
		parts.append("%s %d/%d" % [names[key][0 if language=="pl" else 1],current,int(goals[key])])
	return " · ".join(parts)
static func missing_text(board, language: String) -> String:
	var parts: PackedStringArray = []
	var names := {"rows":["rząd","rzędy","rows"],"columns":["kolumna","kolumny","columns"],"markers":["oznaczone pole","oznaczone pola","marked cells"],"doubles":["podwójny ruch","podwójne ruchy","double clears"]}
	var goals: Dictionary = definition(int(board.campaign.level)).goals
	for key in goals:
		var left := maxi(0,int(goals[key])-int(board.campaign.get("collected" if key=="markers" else key,0)))
		if left>0: parts.append("%d %s" % [left,names[key][0 if left==1 else 1] if language=="pl" else names[key][2]])
	return ("Do celu: jeszcze " if language=="pl" else "Still needed: ")+" · ".join(parts)
static func rescue_plan(board) -> Dictionary:
	# Search actual legal shapes/placements; prefer immediate line/marker progress.
	var best: Dictionary = {}
	var best_value := -1
	for original in board.SHAPES:
		var shape: Array = original.duplicate(true)
		for rotation in 4:
			for y in 8:
				for x in 8:
					if not board.can_place(shape,Vector2i(x,y)): continue
					var filled: Array = board.cells.duplicate()
					for point in shape: filled[(y+int(point[1]))*8+x+int(point[0])] = 1
					var rows: Array = []
					var columns: Array = []
					for line in 8:
						var full_row := true
						var full_col := true
						for pos in 8:
							full_row = full_row and filled[line*8+pos]>0
							full_col = full_col and filled[pos*8+line]>0
						if full_row: rows.append(line)
						if full_col: columns.append(line)
					var value: int = (rows.size()+columns.size())*100+shape.size()
					for mark in board.campaign.markers:
						if int(mark[0]) in columns or int(mark[1]) in rows: value+=100
					if value>best_value:
						best_value=value
						best={"shape":shape.duplicate(true),"at":[x,y],"clear":[],"extra_moves":3}
			var height: int = board.shape_size(shape).y
			var turned: Array = []
			for point in shape: turned.append([height-1-int(point[1]),int(point[0])])
			shape = turned
	if best.is_empty():
		var clear: Array = []
		for y in range(5,8):
			for x in range(5,8): clear.append([x,y])
		best={"shape":board.SHAPES[-1].duplicate(true),"at":[5,5],"clear":clear,"extra_moves":3}
	return best
static func apply_rescue(board) -> bool:
	var c: Dictionary = board.campaign
	if not c.failed or c.rescue_used or c.plan.is_empty(): return false
	board.undo_state={}
	var plan: Dictionary = c.plan
	for point in plan.clear: board.cells[int(point[1])*8+int(point[0])] = 0
	if not board.can_place(plan.shape,Vector2i(int(plan.at[0]),int(plan.at[1]))): return false
	board.hand = [{"shape":plan.shape.duplicate(true),"color":4},{"shape":[[0,0]],"color":1},{"shape":[[0,0],[1,0]],"color":2}]
	c.limit = maxi(int(c.limit),board.moves)+int(plan.extra_moves)
	c.rescue_used = true
	c.failed = false
	c.plan = {}
	board.ended = false
	return true
static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	for key in ["level","cursor","limit","rows","columns","doubles","collected"]:
		var v = data.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v<0 or v>1000000 or int(v)!=v: return false
	if definition(int(data.level)).is_empty() or int(data.limit)<1: return false
	if not data.get("attempt") is String or data.attempt.length()!=32 or not data.attempt.is_valid_hex_number(): return false
	for key in ["failed","offered","rescue_used"]:
		if not data.get(key) is bool: return false
	if not data.get("markers") is Array or data.markers.size()>64: return false
	for point in data.markers:
		if not point is Array or point.size()!=2: return false
		for v in point:
			if not (v is int or v is float) or v<0 or v>7 or int(v)!=v: return false
	var bonus = data.get("bonus_hammer",0)
	if not (bonus is int or bonus is float) or not is_finite(float(bonus)) or bonus<0 or bonus>1 or int(bonus)!=bonus: return false
	for flag in ["hammer_hint_seen","hammer_offer_seen","rescue_ready_offer_seen"]:
		if not data.get(flag,false) is bool: return false
	var plan = data.get("plan")
	if not plan is Dictionary: return false
	if not plan.is_empty():
		if not plan.get("shape") is Array or plan.shape.is_empty() or plan.shape.size()>9: return false
		if not plan.get("at") is Array or plan.at.size()!=2 or not plan.get("clear") is Array or plan.clear.size()>9: return false
		for point in plan.shape+plan.clear+[plan.at]:
			if not point is Array or point.size()!=2: return false
			for v in point:
				if not (v is int or v is float) or v<0 or v>7 or int(v)!=v: return false
		if plan.get("extra_moves")!=3: return false
	return true

static func canonicalize(data: Dictionary) -> void:
	data.bonus_hammer = int(data.get("bonus_hammer",0))
	for flag in ["hammer_hint_seen","hammer_offer_seen","rescue_ready_offer_seen"]: data[flag] = data.get(flag,false)
	for key in ["level","cursor","limit","rows","columns","doubles","collected"]: data[key] = int(data[key])
	for point in data.markers:
		point[0] = int(point[0]); point[1] = int(point[1])
	if not data.plan.is_empty():
		for point in data.plan.shape+data.plan.clear+[data.plan.at]:
			point[0] = int(point[0]); point[1] = int(point[1])
		data.plan.extra_moves = int(data.plan.extra_moves)

static func next_level(completed: Array) -> int:
	for entry in levels():
		if not completed.any(func(id): return int(id)==int(entry.id)): return int(entry.id)
	return int(levels()[-1].id)

static func failure_text(board, language: String) -> String:
	if language!="pl": return missing_text(board,language)
	var names := {"rows":["rzędu","rzędów"],"columns":["kolumny","kolumn"],"markers":["oznaczonego pola","oznaczonych pól"],"doubles":["podwójnego ruchu","podwójnych ruchów"]}
	var parts: PackedStringArray = []
	var goals: Dictionary = definition(int(board.campaign.level)).goals
	for key in goals:
		var left := maxi(0,int(goals[key])-int(board.campaign.get("collected" if key=="markers" else key,0)))
		if left>0: parts.append("%d %s" % [left,names[key][0 if left==1 else 1]])
	return "Zabrakło "+" · ".join(parts)
