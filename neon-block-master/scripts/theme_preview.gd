extends Control
## The same filled block colours and bevels used on the board; never a store mock.
var theme_id := "ion"
const View = preload("res://scripts/board_view.gd")
func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var colors: Array = View.PALETTES.get(theme_id,View.PALETTES.neon)
	var cell := minf(size.x/8,size.y/2)
	for x in 8:
		for y in 2:
			var color: Color = colors[(x+y)%5]
			var box := StyleBoxFlat.new()
			box.bg_color = color.darkened(.12)
			box.border_color = color.lightened(.4)
			box.set_border_width_all(1)
			box.set_corner_radius_all(7)
			var rect := Rect2(Vector2(x,y)*cell+Vector2(3,3),Vector2.ONE*(cell-6))
			draw_style_box(box,rect)
			draw_line(rect.position+Vector2(6,4),rect.position+Vector2(rect.size.x-6,4),Color(1,1,1,.48),2,true)
