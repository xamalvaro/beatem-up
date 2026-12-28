class_name InputDisplay
extends Node2D
## The player's last inputs along the top of the screen, oldest on the left.
## The number under each one is how many ticks it was held.

const KEY_FOR_BUTTON: Dictionary[String, String] = {
	"attack_a": "S", "attack_b": "D", "jump": "J", "pickup": "E", "throw": "T", "parry": "A", "shoot": "F", "switch": "Q"}
const WIDTH := 212.0
const KEY_HEIGHT := 9.0
const GAP := 4.0
const NUMBER_SIZE := 5
const MOST_TICKS := 99
## Two buttons this close together count as one input, like the axe slam.
const TOGETHER_TICKS := 4
## After this, a press gets its own place, so a long walk doesn't swallow it.
const FRESH_ARROW_TICKS := 10
## The row disappears after this long without any input.
const LINGER := 150

class Entry:
	var direction := Vector2i.ZERO
	var buttons: Array[String] = []
	var ticks := 1
	var ticks_since_press := 0
	var is_held := true

	func keys() -> Array[String]:
		var all: Array[String] = []
		if direction != Vector2i.ZERO:
			all.append(KeyIcons.arrow_for(direction))
		for button in buttons:
			all.append(KEY_FOR_BUTTON[button])
		return all

var entries: Array[Entry] = []
var _direction := Vector2i.ZERO
var _idle_ticks := 0


func _init() -> void:
	# Drawn four times as large and scaled down, so the small numbers stay sharp.
	scale = Vector2(0.25, 0.25)


func record(frame: InputFrame) -> void:
	var last: Entry = entries[-1] if entries else null
	if last:
		last.ticks_since_press += 1
		last.is_held = last.is_held and _still_held(last, frame)
		if last.is_held:
			last.ticks = mini(last.ticks + 1, MOST_TICKS)
	if frame.direction != Vector2i.ZERO and frame.direction != _direction:
		last = _add(frame.direction)
	_direction = frame.direction
	if frame.pressed:
		if last == null or not _joins(last, frame):
			last = _add(_direction)
		elif not last.is_held:
			# The first button was let go just as the second one came down.
			last.is_held = true
			last.ticks += 1
		if last.buttons.is_empty():
			last.ticks_since_press = 0
		last.buttons.append_array(frame.pressed)
	var is_idle := _direction == Vector2i.ZERO and frame.held.is_empty() and frame.pressed.is_empty()
	_idle_ticks = _idle_ticks + 1 if is_idle else 0
	if _idle_ticks > LINGER:
		entries.clear()
	while width() > WIDTH:
		entries.pop_front()
	queue_redraw()


func width() -> float:
	var total := -GAP
	for entry in entries:
		total += KeyIcons.row_width(entry.keys(), KEY_HEIGHT) + GAP
	return total


func _still_held(entry: Entry, frame: InputFrame) -> bool:
	if entry.direction != Vector2i.ZERO:
		return frame.direction == entry.direction
	return frame.direction == Vector2i.ZERO and entry.buttons.any(func(button: String) -> bool: return button in frame.held)


## A button joins the arrow it was pressed with, as in the last step of a
## quarter circle, or another button pressed at nearly the same time.
func _joins(entry: Entry, frame: InputFrame) -> bool:
	if entry.direction != _direction or frame.pressed.any(func(button: String) -> bool: return button in entry.buttons):
		return false
	if entry.buttons.is_empty():
		return entry.is_held and entry.ticks <= FRESH_ARROW_TICKS
	return entry.ticks_since_press < TOGETHER_TICKS


func _add(direction: Vector2i) -> Entry:
	var entry := Entry.new()
	entry.direction = direction
	entries.append(entry)
	return entry


func _draw() -> void:
	if entries.is_empty():
		return
	var height := KEY_HEIGHT * 4.0
	draw_rect(Rect2(-8, -8, WIDTH * 4.0 + 16.0, height + 42.0), Color(0.03, 0.02, 0.07, 0.55))
	var x := 0.0
	for entry in entries:
		var wide := KeyIcons.draw_row(self, entry.keys(), Vector2(x, 0), height)
		draw_string(KeyIcons.bold, Vector2(x, height + 26.0), str(entry.ticks), HORIZONTAL_ALIGNMENT_CENTER, wide, NUMBER_SIZE * 4, KeyIcons.QUIET)
		x += wide + GAP * 4.0
