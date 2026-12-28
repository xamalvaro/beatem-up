class_name SecretCode
extends RefCounted
## Watches for up, up, down, down, left, right, left, right, B, A.

const ARROWS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.UP, Vector2i.DOWN, Vector2i.DOWN,
	Vector2i.LEFT, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.RIGHT]
## D then S, and on a gamepad also the buttons that are labeled B and A.
const ENDINGS: Array = [["attack_b", "attack_a"], ["pickup", "jump"]]
## A longer pause than this starts the code over.
const PATIENCE := 60

var _last_direction := Vector2i.ZERO
var _arrows: Array[Vector2i] = []
var _buttons: Array[String] = []
var _idle_ticks := 0


## Returns true on the tick the code is finished.
func tick(frame: InputFrame) -> bool:
	_idle_ticks += 1
	var is_new := frame.direction != _last_direction
	_last_direction = frame.direction
	# A stick rolls over the diagonals on its way.
	if is_new and frame.direction.length_squared() == 1:
		_wait_or_forget()
		_buttons.clear()
		_arrows.append(frame.direction)
		if _arrows.size() > ARROWS.size():
			_arrows.pop_front()
	for button in frame.pressed:
		_wait_or_forget()
		_buttons.append(button)
	return not frame.pressed.is_empty() and _arrows == ARROWS and _buttons in ENDINGS


func _wait_or_forget() -> void:
	if _idle_ticks > PATIENCE:
		_arrows.clear()
		_buttons.clear()
	_idle_ticks = 0
