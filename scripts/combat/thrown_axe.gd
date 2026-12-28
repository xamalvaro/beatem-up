class_name ThrownAxe
extends Node2D
## An axe in flight. It kills the first zombie it meets and is then gone.

const SPEED := 5.5
const RANGE := 320.0
const FLIGHT_HEIGHT := 18.0
const SPIN_TICKS := 3
## The axe from the follow-through frame, so it stays the size it had in hand.
const PICTURE := Rect2(91, 45, 12, 10)

var direction := 1
var done := false
var _travelled := 0.0
var _tick := 0


func _init(from: Vector2, p_direction: int) -> void:
	direction = p_direction
	position = from + Vector2(10.0 * p_direction, -FLIGHT_HEIGHT)


func tick() -> void:
	_tick += 1
	position.x += SPEED * direction
	_travelled += SPEED
	done = done or _travelled >= RANGE
	queue_redraw()


## Covers the whole step it just flew, so it can't skip past a zombie, and
## reaches down to one lying on the ground.
func hit_box() -> Rect2:
	return Rect2(position.x - (SPEED + 4.0 if direction > 0 else 4.0), position.y - 6.0, SPEED + 8.0, FLIGHT_HEIGHT + 6.0)


func _draw() -> void:
	# Quarter turns keep the pixels crisp.
	draw_set_transform(Vector2.ZERO, _tick / SPIN_TICKS * PI / 2.0 * direction, Vector2(direction, 1))
	draw_texture_rect_region(HeroMoves.SWINGS, Rect2(-PICTURE.size / 2.0, PICTURE.size), PICTURE)
