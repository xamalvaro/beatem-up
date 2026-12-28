class_name GunPickup
extends Node2D
## A gun lying on the street, with the bullets that are still in it.

const SHEET: Texture2D = preload("res://assets/guns/pickups.png")
const SIZE := Vector2(32, 16)
const REACH := 20.0
const BOB_TICKS := 24
const FALL_HEIGHT := 190.0

var gun: Gun
var in_reach := false
var _tick := 0
var _fall_speed := 0.0


func _init(p_gun: Gun) -> void:
	gun = p_gun


func tick(hero: Hero) -> void:
	_tick += 1
	if position.y < 0.0:
		_fall_speed += Fighter.GRAVITY / 2.0
		position.y = minf(position.y + _fall_speed, 0.0)
	in_reach = position.y == 0.0 and hero.on_ground() and absf(hero.position.x - position.x) <= REACH
	queue_redraw()


func fall_from_the_sky() -> void:
	position.y = -FALL_HEIGHT


func _draw() -> void:
	var bob := _tick / BOB_TICKS % 2 if position.y == 0.0 else 0
	draw_texture_rect_region(SHEET, Rect2(Vector2(-16, -15 - bob), SIZE), Rect2(Vector2(gun.picture * SIZE.x, 0), SIZE))
	if in_reach:
		var arrow := PackedVector2Array([Vector2(-4, -28), Vector2(4, -28), Vector2(0, -22)])
		draw_colored_polygon(arrow, Color(1.0, 0.84, 0.35))
