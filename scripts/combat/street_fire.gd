class_name StreetFire
extends Node2D
## Flames the burning Chief leaves on the street. They start small, so there is
## a moment to step away, and can be jumped over.

const SHEET: Texture2D = preload("res://assets/chief/ground_fire.png")
const SIZE := Vector2(16, 24)
const DAMAGE := 5
const LIFE := 200
const FLARE_UP_TICKS := 20
const DIE_DOWN_TICKS := 24
const FRAME_TICKS := 5
const BURNING_FRAMES := 4
const HALF_WIDTH := 4.0
const HEIGHT := 12.0

var _tick := 0


func _init(x: float) -> void:
	position.x = x


func tick() -> void:
	_tick += 1
	queue_redraw()


func is_hot() -> bool:
	return _tick >= FLARE_UP_TICKS and _tick < LIFE


func is_gone() -> bool:
	return _tick >= LIFE + DIE_DOWN_TICKS


func die_down() -> void:
	_tick = maxi(_tick, LIFE)


func box() -> Rect2:
	return Rect2(position.x - HALF_WIDTH, -HEIGHT, HALF_WIDTH * 2.0, HEIGHT)


func _draw() -> void:
	var frame := _tick / FRAME_TICKS % BURNING_FRAMES
	if _tick >= LIFE:
		frame = BURNING_FRAMES + mini((_tick - LIFE) * 2 / DIE_DOWN_TICKS, 1)
	var grown := clampf(float(_tick) / FLARE_UP_TICKS, 0.3, 1.0)
	var size := Vector2(SIZE.x, SIZE.y * grown)
	draw_texture_rect_region(SHEET, Rect2(Vector2(-size.x / 2.0, -size.y), size), Rect2(Vector2(frame * SIZE.x, 0), SIZE))
