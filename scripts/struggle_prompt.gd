class_name StrugglePrompt
extends Node2D
## The mashing button and meter over the hero's head during a grab.

const SHEET: Texture2D = preload("res://assets/UI animations/StruggleButtonMash.png")
const METER := Vector2(24, 3)

var _hero: Hero
var _tick := 0


func _init(hero: Hero) -> void:
	_hero = hero
	z_index = 3


func tick() -> void:
	visible = _hero.state == Hero.State.GRABBED
	_tick += 1
	position = _hero.position + Vector2(0, -44)
	queue_redraw()


func _draw() -> void:
	var cell := _tick / 5 % 4
	var source := Rect2(cell % 2 * 32, cell / 2 * 32, 32, 32)
	draw_texture_rect_region(SHEET, Rect2(-8, -16, 16, 16), source)
	var meter := Rect2(-METER / 2.0 + Vector2(0, 5), METER)
	draw_rect(meter.grow(1.0), Color(0.04, 0.03, 0.08))
	draw_rect(Rect2(meter.position, Vector2(METER.x * _hero.struggle, METER.y)), Color(1.0, 0.84, 0.35))
