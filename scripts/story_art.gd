class_name StoryArt
extends RefCounted
## Drawing helpers the story scenes share. tools/draw_story.py makes the pictures.

const DUMPSTER: Texture2D = preload("res://assets/story/dumpster.png")
const HUMAN_CHIEF: Texture2D = preload("res://assets/story/human_chief.png")
const RECRUITS: Texture2D = preload("res://assets/story/recruits.png")
const SHADOW := Color(0.02, 0.01, 0.05, 0.35)


## Light that fades to nothing, so it has no edge.
static var _glow := _make_glow()


static func _make_glow() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.3, 0.6, 0.85, 1.0])
	fade.colors = PackedColorArray([
		Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.0)])
	var light := GradientTexture2D.new()
	light.gradient = fade
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	light.width = 304
	light.height = 256
	return light


## Draws one cel with its feet at `feet`, facing 1 or -1.
static func cel(canvas: CanvasItem, drawing: Cel, feet: Vector2, facing := 1, color := Color.WHITE, has_shadow := true) -> void:
	if has_shadow:
		shadow(canvas, feet, 9.0 if drawing.size < 64 else 16.0)
	var size := Vector2(drawing.size, drawing.size)
	var is_flipped := (facing < 0) != drawing.mirrored
	region(canvas, drawing.sheet, feet, Rect2(Vector2(drawing.column, drawing.row) * drawing.size, size), Vector2(drawing.middle, drawing.size - drawing.below), is_flipped, color)


static func shadow(canvas: CanvasItem, feet: Vector2, reach: float) -> void:
	canvas.draw_rect(Rect2(feet + Vector2(-reach, -1), Vector2(reach * 2.0, 2)), SHADOW)
	canvas.draw_rect(Rect2(feet + Vector2(2.0 - reach, -2), Vector2(reach * 2.0 - 4.0, 4)), SHADOW)


## The Chief before he turned. He has the same size and places as the boss.
static func human_chief(tick: int, walks: bool) -> Cel:
	var drawing := Cel.at(Chief._stride if walks else Chief._standing, tick, true)
	var human := Cel.new(HUMAN_CHIEF, drawing.row, drawing.column)
	human.size = drawing.size
	human.middle = drawing.middle
	human.below = drawing.below
	return human


static func flame(canvas: CanvasItem, place: Rect2, tick: int, color := Color.WHITE) -> void:
	var frame := tick / StreetBackdrop.FLAME_TICKS % StreetBackdrop.FLAME_FRAMES
	canvas.draw_texture_rect_region(StreetBackdrop.FLAMES, place, Rect2(Vector2(frame * StreetBackdrop.FLAME_SIZE.x, 0), StreetBackdrop.FLAME_SIZE), color)


static func glow(canvas: CanvasItem, place: Rect2, color: Color) -> void:
	canvas.draw_texture_rect(_glow, place, false, color)


## The flames stand behind its front edge.
static func dumpster(canvas: CanvasItem, feet: Vector2, tick: int) -> void:
	var strength := 0.34 + 0.03 * sin(tick * 0.21) + 0.03 * sin(tick * 0.13)
	glow(canvas, Rect2(feet + Vector2(-76, -90), Vector2(152, 128)), Color(1.0, 0.48, 0.14, strength))
	for i in 5:
		var tall := 24.0 + 9.0 * (1.0 - absf(i - 2.0) / 2.0)
		flame(canvas, Rect2(feet + Vector2(-25 + i * 8, -25 - tall), Vector2(17, tall)), tick + i * 13)
	canvas.draw_texture(DUMPSTER, feet + Vector2(-28, -33))
	for i in 7:
		var age := float((tick + i * 23) % 120) / 120.0
		var at := feet + Vector2(i * 31 % 44 - 22 + sin(age * 9.0 + i) * 5.0, -34.0 - age * 62.0)
		canvas.draw_rect(Rect2(at.round(), Vector2.ONE), Color(1.0, 0.7, 0.3, 1.0 - age))


## Draws part of a sheet so that its `pivot` lands on `at`. A negative width
## mirrors a picture without moving its left edge, so that edge is worked out first.
static func region(canvas: CanvasItem, sheet: Texture2D, at: Vector2, part: Rect2, pivot: Vector2, is_flipped: bool, color := Color.WHITE) -> void:
	var size := part.size
	var left := at.x - (size.x - pivot.x if is_flipped else pivot.x)
	canvas.draw_texture_rect_region(sheet, Rect2(left, at.y - pivot.y, -size.x if is_flipped else size.x, size.y), part, color)
