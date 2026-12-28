class_name StrugglePrompt
extends Node2D
## Over the hero's head: the mashing button during a grab, or a call to kick
## the axe free.

const SHEET: Texture2D = preload("res://assets/UI animations/StruggleButtonMash.png")
const METER := Vector2(24, 3)
const KICK := "KICK!"

var _hero: Hero
var _tick := 0


func _init(hero: Hero) -> void:
	_hero = hero
	z_index = 3
	visible = false


func tick() -> void:
	visible = _hero.state == Hero.State.GRABBED or _hero.state == Hero.State.STUCK
	_tick += 1
	position = _hero.position + Vector2(0, -44)
	queue_redraw()


func _draw() -> void:
	if _hero.state == Hero.State.STUCK:
		var color := Color(1.0, 0.84, 0.35) if _tick / 6 % 2 == 0 else Color.WHITE
		draw_string_outline(ThemeDB.fallback_font, Vector2(-20, 4), KICK, HORIZONTAL_ALIGNMENT_CENTER, 40, 8, 3, Color(0.04, 0.03, 0.08))
		draw_string(ThemeDB.fallback_font, Vector2(-20, 4), KICK, HORIZONTAL_ALIGNMENT_CENTER, 40, 8, color)
		return
	var cell := _tick / 5 % 4
	var source := Rect2(cell % 2 * 32, cell / 2 * 32, 32, 32)
	draw_texture_rect_region(SHEET, Rect2(-8, -16, 16, 16), source)
	var meter := Rect2(-METER / 2.0 + Vector2(0, 5), METER)
	draw_rect(meter.grow(1.0), Color(0.04, 0.03, 0.08))
	draw_rect(Rect2(meter.position, Vector2(METER.x * _hero.struggle, METER.y)), Color(1.0, 0.84, 0.35))
