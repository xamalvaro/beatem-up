class_name MenuScreen
extends CanvasLayer
## What the full-screen menus share: colors, boxes and text on a 1280x720 page.

const GOLD := Color("ffd65a")
const TEXT := Color("eef0ff")
const SOFT := Color("b9bee0")
const CARD := Color("171732b0")
const CARD_EDGE := Color("2c2d55")
const GOLD_CARD := Color("2b2133c0")
const GOLD_EDGE := Color("e0a92e")

var _canvas := Node2D.new()


func _init() -> void:
	layer = 5
	# Laid out on a 1280x720 page.
	_canvas.scale = Vector2(0.25, 0.25)
	_canvas.draw.connect(_draw_page)
	add_child(_canvas)


func _draw_page() -> void:
	pass


func _box(box: Rect2, gold: bool) -> void:
	_canvas.draw_rect(box, GOLD_CARD if gold else CARD)
	_canvas.draw_rect(box, GOLD_EDGE if gold else CARD_EDGE, false, 2.0)


func _write(text: String, at: Vector2, size: int, color: Color, font: Font = KeyIcons.bold) -> void:
	_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_picture(sheet: Texture2D, part: Rect2, at: Vector2, zoom: float) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(at, part.size * zoom), part)
