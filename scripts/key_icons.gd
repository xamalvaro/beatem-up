class_name KeyIcons
extends RefCounted
## Draws keys and gamepad buttons, for the move list and the input display.

const PAPER := Color("e8eaf8")
const INK := Color("14142a")
const EDGE := Color("05050d")
const QUIET := Color("8d93bd")
const BLUE := Color("4fa3ff")
const RED := Color("ff6a4d")
const GREEN := Color("8fe08a")
const VIOLET := Color("c79bff")
const COLORS: Dictionary[String, Color] = {"S": BLUE, "D": RED, "E": GREEN, "T": GREEN, "A": VIOLET, "F": VIOLET, "Q": GREEN}
const KEYBOARD: Dictionary[String, String] = {"J": "SPACE", "TAB": "TAB", "ESC": "ESC"}
const GAMEPAD: Dictionary[String, String] = {"S": "X", "D": "Y", "J": "A", "E": "B", "T": "RB", "A": "LB", "TAB": "BACK", "ESC": "START", "F": "RT", "Q": "LT", "I": "RS"}
const GAP := 0.13
const ARROWS: Dictionary[String, Vector2i] = {
	"r": Vector2i(1, 0), "dr": Vector2i(1, 1), "d": Vector2i(0, 1), "dl": Vector2i(-1, 1),
	"l": Vector2i(-1, 0), "ul": Vector2i(-1, -1), "u": Vector2i(0, -1), "ur": Vector2i(1, -1)}
const ARROW_SHAPE: Array[Vector2] = [
	Vector2(-0.3, -0.1), Vector2(0.0, -0.1), Vector2(0.0, -0.29), Vector2(0.32, 0.0),
	Vector2(0.0, 0.29), Vector2(0.0, 0.1), Vector2(-0.3, 0.1)]

## The same as the dead zone of the actions.
const STICK_MOVED := 0.4

## Set by whichever the player touched last.
static var for_gamepad := false
static var bold: Font = _bold()


## Call with every input, so the pictures match what the player is holding.
static func notice(event: InputEvent) -> void:
	if event is InputEventKey:
		for_gamepad = false
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > STICK_MOVED:
		for_gamepad = true


static func arrow_for(direction: Vector2i) -> String:
	return ARROWS.find_key(direction) if direction in ARROWS.values() else ""


static func name_of(key: String, gamepad := for_gamepad) -> String:
	return GAMEPAD.get(key, key) if gamepad else KEYBOARD.get(key, key)


static func width_of(key: String, height: float, gamepad := for_gamepad) -> float:
	if key in ["+", "/", ">"]:
		return height * 0.55
	if key == "hold":
		return height * 1.45
	var letters := 1 if key in ARROWS else name_of(key, gamepad).length()
	return height * (1.0 if letters < 2 else 0.55 + 0.27 * letters)


static func row_width(keys: Array, height: float) -> float:
	var total := 0.0
	for key: String in keys:
		total += width_of(key, height) + height * GAP
	return total


## Draws one key with its top left corner at `at`. Returns how wide it is.
static func draw_key(canvas: CanvasItem, key: String, at: Vector2, height: float, gamepad := for_gamepad) -> float:
	var wide := width_of(key, height, gamepad)
	if key == "+" or key == "/":
		_text(canvas, key, Rect2(at, Vector2(wide, height)), height * 0.6, QUIET)
		return wide
	if key == "hold":
		_text(canvas, "HOLD", Rect2(at, Vector2(wide, height)), height * 0.5, QUIET)
		return wide
	if key == ">":
		var tip := at + Vector2(height * 0.42, height * 0.5)
		canvas.draw_colored_polygon([tip, tip + Vector2(-0.22, -0.22) * height, tip + Vector2(-0.22, 0.22) * height], QUIET)
		return wide
	var label := "" if key in ARROWS else name_of(key, gamepad)
	var box := Rect2(at, Vector2(wide, height))
	canvas.draw_rect(box.grow_side(SIDE_BOTTOM, height * 0.1), EDGE)
	canvas.draw_rect(box.grow(-height * 0.06), COLORS.get(key, PAPER))
	if key in ARROWS:
		var shape := PackedVector2Array()
		for point in ARROW_SHAPE:
			shape.append(box.get_center() + point.rotated(Vector2(ARROWS[key]).angle()) * height)
		canvas.draw_colored_polygon(shape, INK)
	else:
		_text(canvas, label, box, height * (0.56 if label.length() < 2 else 0.38), INK)
	return wide


## Draws keys next to each other. Returns the width of the whole row.
static func draw_row(canvas: CanvasItem, keys: Array, at: Vector2, height: float) -> float:
	var x := 0.0
	for key: String in keys:
		x += draw_key(canvas, key, at + Vector2(x, 0), height) + height * GAP
	return x


static func _text(canvas: CanvasItem, text: String, box: Rect2, size: float, color: Color) -> void:
	var font_size := maxi(roundi(size), 1)
	var baseline := box.get_center().y + (bold.get_ascent(font_size) - bold.get_descent(font_size)) / 2.0
	canvas.draw_string(bold, Vector2(box.position.x, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, font_size, color)


static func _bold() -> Font:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.8
	return font
