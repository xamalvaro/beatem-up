class_name Hydrant
extends Node2D
## The hydrant near the end of the street, with a hose on it until the Chief
## tears it off.

const SHEET: Texture2D = preload("res://assets/chief/hydrant.png")
const SIZE := 32.0
const MIDDLE := 12.0
const DRIP_TICKS := 9

var _tick := 0
var _has_hose := true


func lose_hose() -> void:
	_has_hose = false


func tick() -> void:
	_tick += 1
	queue_redraw()


func _draw() -> void:
	var frame := 0 if _has_hose else 1 + _tick / DRIP_TICKS % 3
	draw_texture_rect_region(SHEET, Rect2(-MIDDLE, -SIZE, SIZE, SIZE), Rect2(frame * SIZE, 0, SIZE, SIZE))
