class_name AxePickup
extends Node2D
## A fireman axe lying on the street.

const SHEET: Texture2D = preload("res://assets/item animations/FiremanAxe.png")
const REACH := 20.0
const BOB_TICKS := 24

var in_reach := false
## Swings that have already hit with it.
var wear := 0
## Clean hits since it last got stuck. A bloody axe stays bloody.
var blood := 0
var _tick := 0


func tick(hero: Hero) -> void:
	_tick += 1
	in_reach = hero.on_ground() and not hero.carries_axe() and absf(hero.position.x - position.x) <= REACH
	queue_redraw()


func _draw() -> void:
	var frame := _tick / BOB_TICKS % 2
	draw_texture_rect_region(SHEET, Rect2(-16, -29, 32, 32), Rect2(0, frame * 32, 32, 32))
	if in_reach:
		var arrow := PackedVector2Array([Vector2(-4, -38), Vector2(4, -38), Vector2(0, -32)])
		draw_colored_polygon(arrow, Color(1.0, 0.84, 0.35))
