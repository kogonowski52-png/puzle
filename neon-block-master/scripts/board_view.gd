extends Control
## Draw-only canvas: input is managed by the screen controller in logical units.
const Board = preload("res://scripts/board.gd")
const Crystal = preload("res://scripts/crystal_style.gd")
const ORIGIN := Vector2(36,190)
const CELL := 81.0
const DRAG_LIFT := 44.0
const TRAY_Y := 938.0
const TRAY_HEIGHT := 170.0
var model: PuzzleBoard
var active := false
var show_tray := true
var rotate_slots: Array=[]
var drag := -1
var pointer := Vector2.ZERO
var anchor := Vector2i.ZERO
var particles: Array = []
var flash := 0.0
var age := 0.0
var styles: Dictionary = {}
var hammer_preview := Vector2i(-1,-1)
var landings: Array = []
var line_waves: Array = []
var rescue_preview: Dictionary = {}
const PALETTES := {
	"neon":[Color("51d9ff"),Color("b18aff"),Color("ff73b9"),Color("38e4d0"),Color("9be76b")],
	"aurora":[Color("74f8d2"),Color("66c2ff"),Color("a7f58d"),Color("d1bbff"),Color("67e5b8")],
	"sunset":[Color("ffb26f"),Color("ff768f"),Color("d896ff"),Color("ffe392"),Color("fe83cf")],
	"plasma":[Color("ffe176"),Color("88aaff"),Color("ff77dd"),Color("6dfff1"),Color("c1ff85")],
	"ion":[Color("ffb64e"),Color("ff6e96"),Color("ae88ff"),Color("63e6fa"),Color("ffe879")],
	"tidal":[Color("52f5d0"),Color("64c9ff"),Color("919cff"),Color("b2f8ee"),Color("6fe7a2")],
	"cyber_galaxy":[Color("b59bff"),Color("52eeff"),Color("ff88dc"),Color("8bafff"),Color("d8c0ff")]}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func palette() -> Array:
	return PALETTES.get(Store.data.theme, PALETTES.neon)

func block(rect: Rect2, color: Color, filled := true) -> void:
	if not filled:
		if not styles.has("empty"):
			var socket := StyleBoxFlat.new()
			socket.bg_color = Color("10192c")
			socket.border_color = Color("2c3b5a")
			socket.set_border_width_all(1)
			socket.set_corner_radius_all(8)
			styles.empty = socket
		draw_style_box(styles.empty,rect)
		return

	var outer := PackedVector2Array([
		Vector2(.12,0),Vector2(.88,0),Vector2(1,.12),Vector2(1,.88),
		Vector2(.88,1),Vector2(.12,1),Vector2(0,.88),Vector2(0,.12)
	])
	for index in outer.size(): outer[index] = rect.position + outer[index]*rect.size
	var center := rect.get_center()
	var inner := PackedVector2Array()
	inner.resize(outer.size())
	for index in outer.size(): inner[index] = center.lerp(outer[index],.68)
	draw_colored_polygon(outer,color.darkened(.41))
	for index in outer.size():
		var next := (index+1)%outer.size()
		var tint: float = [.62,.34,-.03,.22,.46,.12,-.19,.32][index]
		var bevel := color.lightened(tint) if tint>=0 else color.darkened(-tint)
		draw_colored_polygon(PackedVector2Array([outer[index],outer[next],inner[next],inner[index]]),bevel)
	draw_colored_polygon(inner,color.darkened(.34))
	draw_colored_polygon(PackedVector2Array([inner[0],inner[1],inner[2],inner[6]]),color.darkened(.13))
	draw_colored_polygon(PackedVector2Array([inner[2],inner[3],inner[4],inner[6]]),color.darkened(.27))
	outer.append(outer[0])
	draw_polyline(outer,color.lightened(.61),1.25,true)
	draw_line(outer[0],outer[1],color.lightened(.83),1.7,true)

func tray_rect(index: int) -> Rect2:
	return Rect2(30+index*224,TRAY_Y,212,TRAY_HEIGHT)

func piece_origin(index: int) -> Vector2:
	var s := Board.shape_size(model.hand[index].shape)
	return tray_rect(index).get_center()-Vector2(s)*tray_cell_size(index)/2

func tray_cell_size(index: int) -> float:
	var dimensions := Vector2(Board.shape_size(model.hand[index].shape))
	var available := tray_rect(index).size-Vector2(32,32)
	return minf(38,minf(available.x/dimensions.x,available.y/dimensions.y))

func anchor_inside_board() -> bool:
	if drag<0: return false
	var dimensions := Board.shape_size(model.hand[drag].shape)
	return anchor.x>=0 and anchor.y>=0 and anchor.x+dimensions.x<=8 and anchor.y+dimensions.y<=8

func held_piece_origin() -> Vector2:
	var dimensions := Vector2(Board.shape_size(model.hand[drag].shape))*tray_cell_size(drag)
	var origin := pointer-Vector2(dimensions.x/2,dimensions.y+24)
	return Vector2(clampf(origin.x,30,690-dimensions.x),clampf(origin.y,150,TRAY_Y+TRAY_HEIGHT-dimensions.y))

func drag_origin() -> Vector2:
	var shape: Array = model.hand[drag].shape
	var dimensions := Vector2(Board.shape_size(shape))*CELL
	return pointer-Vector2(dimensions.x/2,dimensions.y+DRAG_LIFT)

func update_anchor() -> void:
	anchor = Vector2i(((drag_origin()-ORIGIN)/CELL+Vector2(0.5,0.5)).floor())

func _process(delta: float) -> void:
	age += delta
	flash = maxf(0,flash-delta)
	var had_particles := not particles.is_empty() or not landings.is_empty() or not line_waves.is_empty()
	for p in particles:
		p.life -= delta
		p.pos += p.vel*delta
		p.vel.y += 100*delta
	particles = particles.filter(func(p): return p.life > 0)
	for landing in landings: landing.life -= delta
	landings = landings.filter(func(p): return p.life>0)
	for wave in line_waves: wave.age += delta
	line_waves = line_waves.filter(func(p): return p.age<.32)
	if active and (drag >= 0 or had_particles): queue_redraw()

func land(placed: Array) -> void:
	for square in placed: landings.append({"x":square.x,"y":square.y,"life":.14})
	queue_redraw()

func reset_effects() -> void:
	landings.clear()
	line_waves.clear()
	particles.clear()
	flash = 0
	rescue_preview = {}
	queue_redraw()

func burst(cleared: Array, rows: Array = [], columns: Array = []) -> void:
	flash = 0.35
	for row in rows: line_waves.append({"axis":"row","index":row,"age":0.0})
	for column in columns: line_waves.append({"axis":"column","index":column,"age":0.0})
	for c in cleared:
		for i in 5:
			var a := randf()*TAU
			particles.append({"pos":ORIGIN+Vector2(c.x+0.5,c.y+0.5)*CELL,"vel":Vector2(cos(a),sin(a))*randf_range(40,200),"life":randf_range(.3,.8),"color":palette()[maxi(0,int(c.color)-1)]})
	while particles.size()>512: particles.pop_front()
	queue_redraw()

func _draw() -> void:
	if not active or model == null: return
	if not styles.has("frame"):
		styles.frame = Crystal.surface(Crystal.CARD)
		styles.tray = Crystal.surface(Crystal.CARD)
		styles.selected = Crystal.surface(Crystal.ACTION)
	draw_style_box(styles.frame,Rect2(ORIGIN-Vector2(12,12),Vector2.ONE*(CELL*8+24)))
	for y in 8:
		for x in 8:
			var value := int(model.cells[y*8+x])
			block(Rect2(ORIGIN+Vector2(x,y)*CELL+Vector2(4,4),Vector2.ONE*(CELL-8)),palette()[maxi(0,value-1)],value>0)
	if model.mode=="campaign":
		for point in model.campaign.markers:
			var center := ORIGIN+(Vector2(point[0],point[1])+Vector2(.5,.5))*CELL
			draw_circle(center,11,Color("fff1af"),false,2,true)
			draw_line(center-Vector2(15,0),center+Vector2(15,0),Color("fff1af"),2,true)
			draw_line(center-Vector2(0,15),center+Vector2(0,15),Color("fff1af"),2,true)
	if not rescue_preview.is_empty():
		for point in rescue_preview.clear:
			draw_rect(Rect2(ORIGIN+Vector2(point[0],point[1])*CELL+Vector2(3,3),Vector2.ONE*(CELL-6)),Color(1,.55,.25,.6),true)
		for point in rescue_preview.shape:
			var at := Vector2(point[0]+rescue_preview.at[0],point[1]+rescue_preview.at[1])
			draw_rect(Rect2(ORIGIN+at*CELL+Vector2(4,4),Vector2.ONE*(CELL-8)),Color("71f6a1"),false,4,true)
	if hammer_preview.x>=0 and hammer_preview.y>=0:
		for y in range(maxi(0,hammer_preview.y-1),mini(8,hammer_preview.y+2)):
			for x in range(maxi(0,hammer_preview.x-1),mini(8,hammer_preview.x+2)):
				draw_rect(Rect2(ORIGIN+Vector2(x,y)*CELL+Vector2(2,2),Vector2.ONE*(CELL-4)),Color(1,.7,.25,.28))
	if drag >= 0:
		var valid := model.can_place(model.hand[drag].shape,anchor)
		var color := Color("71f6a1") if valid else Color("ff5c86")
		for p in model.hand[drag].shape:
			var cell := anchor+Vector2i(int(p[0]),int(p[1]))
			if cell.x >= 0 and cell.y >= 0 and cell.x < 8 and cell.y < 8:
				var preview_rect := Rect2(ORIGIN+Vector2(cell)*CELL+Vector2(4,4),Vector2.ONE*(CELL-8))
				draw_rect(preview_rect,Color(color,.16),true)
				draw_rect(preview_rect,Color(color,.9),false,3,true)
				if not valid:
					var center := preview_rect.get_center()
					draw_line(center-Vector2(8,8),center+Vector2(8,8),color,2,true)
					draw_line(center-Vector2(8,-8),center+Vector2(8,-8),color,2,true)
	for i in (3 if show_tray else 0):
		draw_style_box(styles.selected if i in rotate_slots else styles.tray,tray_rect(i))
		if i >= model.hand.size() or model.hand[i].is_empty() or drag == i: continue
		var piece: Dictionary = model.hand[i]
		var tray_cell := tray_cell_size(i)
		for p in piece.shape:
			block(Rect2(piece_origin(i)+Vector2(p[0],p[1])*tray_cell+Vector2(2,2),Vector2.ONE*(tray_cell-4)),palette()[int(piece.color)-1])
	if drag >= 0 and not anchor_inside_board():
		var held_cell := tray_cell_size(drag)
		for p in model.hand[drag].shape:
			block(Rect2(held_piece_origin()+Vector2(p[0],p[1])*held_cell+Vector2(2,2),Vector2.ONE*(held_cell-4)),palette()[int(model.hand[drag].color)-1])
	for landing in landings:
		var alpha := float(landing.life)/.14
		var rect := Rect2(ORIGIN+Vector2(landing.x,landing.y)*CELL+Vector2(4,4),Vector2.ONE*(CELL-8))
		draw_rect(rect,Color(1,1,1,alpha*.28),true)
	for wave in line_waves:
		var progress := float(wave.age)/.32
		var alpha := (1-progress)*.9
		var center := ORIGIN+Vector2(CELL*.5,CELL*.5)
		if wave.axis=="row":
			var start := center+Vector2(0,int(wave.index)*CELL)
			draw_line(start-Vector2(CELL*.4,0),start+Vector2(CELL*7.4,0),Color(.4,1,.95,alpha*.22),CELL*.65,true)
			var head := start+Vector2(progress*CELL*7,0)
			draw_line(head-Vector2(CELL*.65,0),head+Vector2(CELL*.4,0),Color(.85,1,1,alpha),7,true)
		else:
			var start := center+Vector2(int(wave.index)*CELL,0)
			draw_line(start-Vector2(0,CELL*.4),start+Vector2(0,CELL*7.4),Color(.7,.5,1,alpha*.22),CELL*.65,true)
			var head := start+Vector2(0,progress*CELL*7)
			draw_line(head-Vector2(0,CELL*.65),head+Vector2(0,CELL*.4),Color(.9,.85,1,alpha),7,true)
	for p in particles:
		var c: Color = p.color
		c.a = minf(1,p.life*2)
		if Store.data.effect == "nova":
			draw_line(p.pos-Vector2(7,0),p.pos+Vector2(7,0),c,2,true)
			draw_line(p.pos-Vector2(0,7),p.pos+Vector2(0,7),c,2,true)
			draw_circle(p.pos,2,c,true,-1,true)
		elif Store.data.effect == "orbit": draw_arc(p.pos,5,0,TAU,10,c,2,true)
		else: draw_circle(p.pos,3.5,c,true,-1,true)
