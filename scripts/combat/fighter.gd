class_name Fighter
extends Node2D
## Shared body for the hero and zombies: position on the ground line, gravity,
## the hit freeze, and drawing. The ground is y = 0 and up is negative.

const GRAVITY := 0.3

var velocity := Vector2.ZERO
var facing := 1
var hitstop := 0
var half_width := 6.0
var height := 28.0
var _flash := 0
var _cel: Cel
var _jitter := 0.0


func on_ground() -> bool:
	return position.y >= 0.0


func body_box() -> Rect2:
	return Rect2(position.x - half_width, position.y - height, half_width * 2.0, height)


## Moves one tick. Returns true on the tick the fighter lands.
func move_body(friction := 0.0) -> bool:
	var was_airborne := position.y < 0.0 or velocity.y < 0.0
	if was_airborne:
		velocity.y += GRAVITY
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction)
	position += velocity
	if position.y >= 0.0:
		position.y = 0.0
		velocity.y = 0.0
		return was_airborne
	return false


## Call every tick. Returns true while the hit freeze holds this fighter still.
func tick_hitstop() -> bool:
	_flash = maxi(_flash - 1, 0)
	if hitstop <= 0:
		_jitter = 0.0
		return false
	hitstop -= 1
	return true


func flash() -> void:
	_flash = 4


func show_cel(cel: Cel) -> void:
	_cel = cel
	queue_redraw()


func _draw() -> void:
	if _cel == null:
		return
	var feet_shadow := Rect2(-9, -position.y - 1, 18, 2)
	draw_rect(feet_shadow, Color(0, 0, 0, 0.35))
	var flipped := (facing < 0) != _cel.mirrored
	draw_set_transform(Vector2(_jitter, 0), 0.0, Vector2(-1 if flipped else 1, 1))
	var source := Rect2(_cel.column * Cel.SIZE, _cel.row * Cel.SIZE, Cel.SIZE, Cel.SIZE)
	var tint := Color(8, 8, 8) if _flash > 0 else Color.WHITE
	draw_texture_rect_region(_cel.sheet, Rect2(-16, -32, 32, 32), source, tint)
