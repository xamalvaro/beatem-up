class_name Acid
extends Node2D
## Acid in flight. It sinks slowly, hurts the hero, and can be jumped or
## parried. Parried acid flies back and hits the first zombie it meets.

const SHEET: Texture2D = preload("res://assets/spitter/acid.png")
const SIZE := 16.0
const SPEED := 2.3
const RETURN_SPEED := 4.6
const SINK := 0.012
const DAMAGE := 8
const RADIUS := 4.0
const FRAME_TICKS := 4
const SPLASH_TICKS := 27
## Center of the blob in the flying drawings, and of the burst.
const FLYING_MIDDLE := Vector2(10, 7)
const BURST_MIDDLE := Vector2(7, 6)

static var _splash: Array[Cel] = [_drawing(3, 3), _drawing(4, 4), _drawing(5, 6), _drawing(6, 14)]

var direction := 1
## Sent back by a parry, so it hits zombies instead of the hero.
var is_returned := false
var is_splashing := false
var _sinking := 0.0
var _tick := 0


func _init(from: Vector2, p_direction: int) -> void:
	position = from
	direction = p_direction
	z_index = 1


func tick() -> void:
	_tick += 1
	queue_redraw()
	if is_splashing:
		return
	position.x += (RETURN_SPEED if is_returned else SPEED) * direction
	if not is_returned:
		_sinking += SINK
		position.y += _sinking
	if position.y >= -RADIUS:
		splash()


func box() -> Rect2:
	return Rect2(position - Vector2.ONE * RADIUS, Vector2.ONE * RADIUS * 2.0)


func send_back(new_direction: int) -> void:
	direction = new_direction
	is_returned = true


func splash() -> void:
	is_splashing = true
	_tick = 0


func is_gone() -> bool:
	return is_splashing and _tick >= SPLASH_TICKS


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(direction, 1))
	if not is_splashing:
		_draw_cel(_tick / FRAME_TICKS % 3, -FLYING_MIDDLE)
		return
	var cel := Cel.at(_splash, _tick)
	# The puddle lies on the ground. The burst hangs where it hit.
	var at := Vector2(-SIZE / 2.0, -SIZE - position.y) if cel.column >= 5 else -BURST_MIDDLE
	_draw_cel(cel.column, at)


func _draw_cel(column: int, at: Vector2) -> void:
	draw_texture_rect_region(SHEET, Rect2(at, Vector2(SIZE, SIZE)), Rect2(column * SIZE, 0, SIZE, SIZE))


static func _drawing(column: int, ticks: int) -> Cel:
	return Cel.new(SHEET, 0, column, ticks)
