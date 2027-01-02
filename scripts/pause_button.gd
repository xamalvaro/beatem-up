class_name PauseButton
extends CanvasLayer
## Shows how to pause, and can be clicked.

signal pressed

const PLACE := Rect2(184, 165, 54, 12)

var _button := Button.new()


func _init() -> void:
	layer = 4
	_button.position = PLACE.position
	_button.size = PLACE.size * 4.0
	_button.scale = Vector2(0.25, 0.25)
	_button.focus_mode = Control.FOCUS_NONE
	_button.flat = true
	_button.draw.connect(_draw_button)
	_button.pressed.connect(pressed.emit)
	add_child(_button)


func tick() -> void:
	# With a gamepad there is no restart button next to it.
	_button.position.x = RestartButton.PLACE.end.x - PLACE.size.x if KeyIcons.for_gamepad else PLACE.position.x
	_button.queue_redraw()


func _draw_button() -> void:
	_button.draw_rect(Rect2(Vector2.ZERO, _button.size), RestartButton.HOVERED if _button.is_hovered() else RestartButton.BACK)
	var wide := KeyIcons.draw_key(_button, "ESC", Vector2(8, 8), 32.0)
	_button.draw_string(KeyIcons.bold, Vector2(wide + 18.0, 32), "Pause", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, KeyIcons.PAPER)
