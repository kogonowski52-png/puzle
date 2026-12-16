extends RefCounted

const GOLD := Color("f6d69d")
const DISPLAY := preload("res://assets/crystal/display.ttf")
const OBSERVATORY := preload("res://assets/crystal/observatory.webp")
const ACTION := preload("res://assets/crystal/action.png")
const ACTION_HOVER := preload("res://assets/crystal/action_hover.png")
const ACTION_PRESSED := preload("res://assets/crystal/action_pressed.png")
const CONTROL := preload("res://assets/crystal/control.png")
const CONTROL_HOVER := preload("res://assets/crystal/control_hover.png")
const DISABLED := preload("res://assets/crystal/control_disabled.png")
const CARD := preload("res://assets/crystal/card.png")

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
