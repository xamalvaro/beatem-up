class_name ParryMeter
extends Node2D
## A small bar over the hero's head that fills up until he can parry again.

const SIZE := Vector2(18, 3)
const ABOVE := 40.0
const COLOR := Color(0.62, 0.86, 1.0)
const EDGE := Color("0a0814")
const EMPTY := Color("3a3c6b")
## It blinks white this long once the parry is back.
const READY_TICKS := 12

var _hero: Hero
var _ready_left := 0
var _was_waiting := false


func _init(hero: Hero) -> void:
	_hero = hero
	z_index = 2
	visible = false


func tick() -> void:
	var waiting := _hero.parry_cooldown > 0
	if _was_waiting and not waiting:
		_ready_left = READY_TICKS
	_was_waiting = waiting
	_ready_left = maxi(_ready_left - 1, 0)
	position = _hero.position + Vector2(-SIZE.x / 2.0, -ABOVE)
	visible = waiting or _ready_left > 0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE).grow(1.0), EDGE)
	draw_rect(Rect2(Vector2.ZERO, SIZE), EMPTY)
	if _ready_left > 0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color.WHITE)
		return
	var filled := 1.0 - float(_hero.parry_cooldown) / Hero.PARRY_COOLDOWN
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE.x * filled, SIZE.y)), COLOR)
