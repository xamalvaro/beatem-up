class_name BulletPickup
extends Node2D
## A box of bullets for his bag. They fit every gun but the bazooka.

const SHEET: Texture2D = preload("res://assets/guns/bullet_icons.png")
const REACH := 10.0
const BULLETS := 4
const BOB_TICKS := 24

var _tick := 0


func tick() -> void:
	_tick += 1
	queue_redraw()


func is_touching(hero: Hero) -> bool:
	return hero.on_ground() and absf(hero.position.x - position.x) <= REACH


func _draw() -> void:
	var up := _tick / BOB_TICKS % 2
	draw_rect(Rect2(-8, -8, 16, 8), Color("14100c"))
	draw_rect(Rect2(-7, -7, 14, 6), Color("5d6b3a"))
	draw_rect(Rect2(-7, -7, 14, 1), Color("8a9a58"))
	for i in 3:
		draw_texture_rect_region(SHEET, Rect2(-13 + i * 5, -20 - up, 16, 16), Rect2(0, 0, 16, 16))
