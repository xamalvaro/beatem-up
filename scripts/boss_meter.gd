class_name BossMeter
extends Node2D
## The Chief's name and health along the bottom of the screen. The marks
## show where he catches fire and where he gets the hose. While he is stunned the frame lights up.

const SIZE := Vector2(196, 4)
const BAR_AT := Vector2(50, 2)
const BACK := Color(0.04, 0.03, 0.08)
const CALM := Color(0.84, 0.19, 0.19)
const BURNING := Color(1.0, 0.52, 0.12)
const WET := Color(0.36, 0.66, 0.95)
const LOST := Color(1.0, 0.93, 0.75)
const NAME := "THE CHIEF"
const NAME_SIZE := 8
## Lost health stays visible for a moment, then shrinks this much per tick.
const SHRINK := 0.004

var _chief: Chief
var _shown := 1.0


func _init() -> void:
	visible = false


func follow(chief: Chief) -> void:
	_chief = chief
	visible = true


func tick() -> void:
	if not is_instance_valid(_chief):
		visible = false
		return
	_shown = maxf(_shown - SHRINK, _share())
	queue_redraw()


func _share() -> float:
	return 0.0 if _chief.is_beaten() else float(_chief.health) / _chief.full_health


func _draw() -> void:
	if not is_instance_valid(_chief):
		return
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(0, 7), NAME, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, 3, BACK)
	draw_string(font, Vector2(0, 7), NAME, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE)
	var bar := Rect2(BAR_AT, SIZE)
	draw_rect(bar.grow(1), MenuScreen.GOLD if _chief.is_stunned() else BACK)
	draw_rect(bar, BACK)
	draw_rect(Rect2(bar.position, Vector2(SIZE.x * _shown, SIZE.y)), LOST)
	draw_rect(Rect2(bar.position, Vector2(SIZE.x * _share(), SIZE.y)), _color())
	for share: float in [Chief.FIRE_SHARE, Chief.HOSE_SHARE]:
		draw_rect(Rect2(bar.position + Vector2(SIZE.x * share, 0), Vector2(1, SIZE.y)), BACK)


func _color() -> Color:
	if _chief.has_hose:
		return WET
	return BURNING if _chief.is_burning else CALM
