class_name BandagePickup
extends Node2D
## Heals the hero on touch, and waits on the street while they are at full health.

const SHEET: Texture2D = preload("res://assets/item animations/Bandage.png")
const REACH := 10.0
const HEAL := 35
const BOB_TICKS := 24

var _tick := 0


func is_touching(hero: Hero) -> bool:
	return hero.on_ground() and absf(hero.position.x - position.x) <= REACH


func tick() -> void:
	_tick += 1
	queue_redraw()


func _draw() -> void:
	var frame := _tick / BOB_TICKS % 2
	draw_texture_rect_region(SHEET, Rect2(-16, -29, 32, 32), Rect2(0, frame * 32, 32, 32))
