extends RefCounted

const GOLD := Color("f6d69d")
const DISPLAY := preload("res://assets/crystal/display.ttf")
const OBSERVATORY := preload("res://assets/crystal/observatory.webp")
const TERRACES := preload("res://assets/crystal/campaign-terraces.webp")
const VICTORY := preload("res://assets/crystal/victory.webp")
const ACTION := preload("res://assets/crystal/action.png")
const ACTION_HOVER := preload("res://assets/crystal/action_hover.png")
const ACTION_PRESSED := preload("res://assets/crystal/action_pressed.png")
const CONTROL := preload("res://assets/crystal/control.png")
const CONTROL_HOVER := preload("res://assets/crystal/control_hover.png")
const DISABLED := preload("res://assets/crystal/control_disabled.png")
const CARD := preload("res://assets/crystal/card.png")

const OBJECTS := {
	"map":preload("res://assets/crystal/objects/map.webp"),
	"modes":preload("res://assets/crystal/objects/modes.webp"),
	"daily":preload("res://assets/crystal/objects/daily.webp"),
	"chest":preload("res://assets/crystal/objects/chest.webp"),
	"watch":preload("res://assets/crystal/objects/watch.webp"),
	"island":preload("res://assets/crystal/objects/island.webp"),
	"crown":preload("res://assets/crystal/objects/crown.webp"),
	"starter_pack":preload("res://assets/crystal/objects/starter_pack.webp"),
	"crystals_500":preload("res://assets/crystal/objects/crystals_500.webp"),
	"crystals_1200":preload("res://assets/crystal/objects/crystals_1200.webp"),
	"crystals_3500":preload("res://assets/crystal/objects/crystals_3500.webp"),
	"seasonal_premium_pack":preload("res://assets/crystal/objects/seasonal_premium_pack.webp"),
}

static func surface(texture: Texture2D) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		box.set_texture_margin(side, 31)
		box.set_content_margin(side, 14)
	for side in [SIDE_TOP, SIDE_BOTTOM]:
		box.set_texture_margin(side, 18)
		box.set_content_margin(side, 5)
	return box

static func draw_gem(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var outer := PackedVector2Array([
		Vector2(.12,0),Vector2(.88,0),Vector2(1,.12),Vector2(1,.88),
		Vector2(.88,1),Vector2(.12,1),Vector2(0,.88),Vector2(0,.12)
	])
	for index in outer.size(): outer[index] = rect.position + outer[index]*rect.size
	var center := rect.get_center()
	var inner := PackedVector2Array()
	inner.resize(outer.size())
	for index in outer.size(): inner[index] = center.lerp(outer[index],.68)
	canvas.draw_colored_polygon(outer,color.darkened(.41))
	for index in outer.size():
		var next := (index+1)%outer.size()
		var tint: float = [.62,.34,-.03,.22,.46,.12,-.19,.32][index]
		var bevel := color.lightened(tint) if tint>=0 else color.darkened(-tint)
		canvas.draw_colored_polygon(PackedVector2Array([outer[index],outer[next],inner[next],inner[index]]),bevel)
	canvas.draw_colored_polygon(inner,color.darkened(.34))
	canvas.draw_colored_polygon(PackedVector2Array([inner[0],inner[1],inner[2],inner[6]]),color.darkened(.13))
	canvas.draw_colored_polygon(PackedVector2Array([inner[2],inner[3],inner[4],inner[6]]),color.darkened(.27))
	outer.append(outer[0])
	canvas.draw_polyline(outer,color.lightened(.61),1.25,true)
	canvas.draw_line(outer[0],outer[1],color.lightened(.83),1.7,true)
