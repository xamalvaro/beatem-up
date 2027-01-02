class_name SkipHold
extends RefCounted
## Skips a scene once jump is held for a moment. A tap only goes to the next
## line, so nobody misses a scene by pressing once too often.

const HOLD_TICKS := 42
const TAPS: Array[String] = ["attack_a", "attack_b", "jump", "pickup"]

var _held := 0
## A hold that began before the scene doesn't count.
var _was_released := false


static func is_tap(frame: InputFrame) -> bool:
	return TAPS.any(func(button: String) -> bool: return button in frame.pressed)


func tick(frame: InputFrame) -> bool:
	var is_held := "jump" in frame.held
	_was_released = _was_released or not is_held
	_held = _held + 1 if is_held and _was_released else 0
	return _held >= HOLD_TICKS


func share() -> float:
	return minf(float(_held) / HOLD_TICKS, 1.0)
