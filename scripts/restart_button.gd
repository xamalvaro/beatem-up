class_name RestartButton
extends CanvasLayer
## Starts the street over: a click, or R (Start on a gamepad) held for a moment.
## R sits between two game keys, so a quick tap must not throw the run away.

signal restarted

const PLACE := Rect2(242, 165, 74, 12)
const HOLD_TICKS := 30
const BACK := Color(0.03, 0.02, 0.07, 0.7)
const HOVERED := Color(0.16, 0.15, 0.32, 0.9)
const FILL := Color(0.84, 0.19, 0.19)

var _held_for := 0
var _needs_release := false
var _button := Button.new()


func _init() -> void:
	layer = 4
	# Drawn four times as large and scaled down, so the small letters stay sharp.
	_button.position = PLACE.position
	_button.size = PLACE.size * 4.0
	_button.scale = Vector2(0.25, 0.25)
	# Without this, Space and the arrows would press it during a fight.
	_button.focus_mode = Control.FOCUS_NONE
	_button.flat = true
	_button.draw.connect(_draw_button)
	_button.pressed.connect(_restart)
	add_child(_button)


func tick(is_held: bool) -> void:
	_needs_release = _needs_release and is_held
	_held_for = _held_for + 1 if is_held and not _needs_release else 0
	_button.queue_redraw()
	if _held_for >= HOLD_TICKS:
		_restart()


## A hold that began before now no longer counts.
func wait_for_release() -> void:
	_held_for = 0
	_needs_release = true


func _restart() -> void:
	wait_for_release()
	restarted.emit()


func _draw_button() -> void:
	var area := Rect2(Vector2.ZERO, _button.size)
	_button.draw_rect(area, HOVERED if _button.is_hovered() else BACK)
	_button.draw_rect(Rect2(area.position, Vector2(area.size.x * _held_for / HOLD_TICKS, area.size.y)), FILL)
	var wide := KeyIcons.draw_key(_button, "R", Vector2(8, 8), 32.0)
	_button.draw_string(KeyIcons.bold, Vector2(wide + 18.0, 32), "Hold to restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, KeyIcons.PAPER)
