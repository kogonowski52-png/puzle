extends Control

const CAVERN := preload("res://assets/crystal/observatory.webp")
var time := 0.0
var motion := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	if motion:
		time += delta
		queue_redraw()

func _draw() -> void:
	var area := size if size.x>0 else Vector2(720,1280)
	var ratio := maxf(area.x/CAVERN.get_width(),area.y/CAVERN.get_height())
	var art_size := CAVERN.get_size()*ratio
	var glow := Color(.27,.29,.48) if Store.data.theme != "cyber_galaxy" else Color(.36,.26,.61)
	draw_texture_rect(CAVERN,Rect2((area-art_size)/2,art_size),false,glow)
	draw_rect(Rect2(Vector2.ZERO,area),Color(.018,.029,.071,.68))
	for i in 25:
		var position := Vector2(fposmod(i*137.1+29,720)/720*area.x,fposmod(i*91.7+time*(2+i%3),1280)/1280*area.y)
		draw_circle(position,1.0 if i%3 else 1.8,Color(.64,.77,1,.20+.09*sin(time+i)))
