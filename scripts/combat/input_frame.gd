class_name InputFrame
extends RefCounted
## What the player is holding and what they just pressed during one tick.

const BUTTONS: Array[String] = ["attack_a", "attack_b", "jump", "pickup", "throw", "parry", "shoot", "switch"]

## x: -1 left, 1 right. y: -1 up, 1 down.
var direction := Vector2i.ZERO
var pressed: Array[String] = []
## Every button that is down. Only the input display uses it.
var held: Array[String] = []
## Set by a search in a room, not by the player.
var is_kneeling := false


static func create(p_direction := Vector2i.ZERO, p_pressed: Array[String] = [], p_held := p_pressed) -> InputFrame:
	var frame := InputFrame.new()
	frame.direction = p_direction
	frame.pressed = p_pressed
	frame.held = p_held
	return frame


static func from_devices() -> InputFrame:
	var frame := InputFrame.new()
	frame.direction = Vector2i(
		int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left")),
		int(Input.is_action_pressed("crouch")) - int(Input.is_action_pressed("look_up")))
	for button in BUTTONS:
		if Input.is_action_just_pressed(button):
			frame.pressed.append(button)
		if Input.is_action_pressed(button):
			frame.held.append(button)
	return frame
