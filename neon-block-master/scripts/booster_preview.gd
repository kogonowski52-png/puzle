extends Control
var kind := "rotate"
var before_shape: Array=[]
var after_shape: Array=[]
var phase := 0.0
func _ready() -> void: mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(delta: float) -> void:
	phase+=delta;queue_redraw()
func piece(shape: Array, at: Vector2, cell: float, tint: Color) -> void:
	for p in shape:
		var rect:=Rect2(at+Vector2(p[0],p[1])*cell,Vector2.ONE*(cell-4))
		var box:=StyleBoxFlat.new();box.bg_color=tint;box.border_color=tint.lightened(.5);box.set_border_width_all(2);box.set_corner_radius_all(6)
		draw_style_box(box,rect)
func _draw() -> void:
	var cell:=minf(36,size.y/4)
	var shape: Array=before_shape if not before_shape.is_empty() else [[0,0],[0,1],[1,1]]
	var turned: Array=after_shape if not after_shape.is_empty() else load("res://scripts/board.gd").rotated(shape)
	if kind=="undo":
		piece([[0,1],[1,1],[2,1]],Vector2(size.x*.15,size.y*.25),cell,Color("63e8e0"))
		piece([[0,0]],Vector2(size.x*.15+cell,size.y*.25),cell,Color(1,.45,.7,.25+.7*absf(sin(phase*2))))
		piece([[0,1],[1,1],[2,1]],Vector2(size.x*.65,size.y*.25),cell,Color("63e8e0"))
	else:
		piece(shape,Vector2(size.x*.15,size.y*.2),cell,Color("b79aff"))
		piece(turned,Vector2(size.x*.65,size.y*.2),cell,Color("63e8e0"))
	var mid:=Vector2(size.x*.5,size.y*.5)
	draw_line(mid-Vector2(22,0),mid+Vector2(22,0),Color("eff3ff"),4,true)
	draw_line(mid+Vector2(22,0),mid+Vector2(9,-12),Color("eff3ff"),4,true)
	draw_line(mid+Vector2(22,0),mid+Vector2(9,12),Color("eff3ff"),4,true)
