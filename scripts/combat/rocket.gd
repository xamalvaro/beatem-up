class_name Rocket
extends Node2D
## The bazooka's rocket. It flies straight and blows up on the first zombie or
## at the edge of the screen.

const SHEET: Texture2D = preload("res://assets/guns/rocket.png")
const SIZE := Vector2(32, 16)
const MIDDLE := Vector2(20, 7)
const START_SPEED := 1.5
const PUSH := 0.25
const BLAST_RADIUS := 85.0
const FRAME_TICKS := 4

var direction := 1
var hit: Hit
var _speed := START_SPEED
var _tick := 0


func _init(from: Vector2, p_direction: int, p_hit: Hit) -> void:
	position = from
	direction = p_direction
	hit = p_hit
	z_index = 1


func tick() -> void:
	_tick += 1
	_speed += PUSH
	position.x += _speed * direction
	queue_redraw()


## Covers the whole step it just flew, so it can't skip past a zombie.
func hit_box() -> Rect2:
	var back := _speed + 4.0
	return Rect2(position.x - (back if direction > 0 else 4.0), position.y - 4.0, back + 4.0, 8.0)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(direction, 1))
	draw_texture_rect_region(SHEET, Rect2(-MIDDLE, SIZE), Rect2(Vector2(_tick / FRAME_TICKS % 3 * SIZE.x, 0), SIZE))
