extends Control
## The same filled block colours and bevels used on the board; never a store mock.
var theme_id := "ion"
const Crystal = preload("res://scripts/crystal_style.gd")
const View = preload("res://scripts/board_view.gd")
func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var colors: Array = View.PALETTES.get(theme_id,View.PALETTES.neon)
	var cell := minf(size.x/8,size.y/2)
	var start := (size-Vector2(8,2)*cell)/2
	for x in 8:
		for y in 2:
			var color: Color = colors[(x+y)%colors.size()]
			var rect := Rect2(start+Vector2(x,y)*cell+Vector2(3,3),Vector2.ONE*(cell-6))
			Crystal.draw_gem(self,rect,color)
