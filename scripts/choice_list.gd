class_name ChoiceList
extends RefCounted
## A list of choices for a menu: up and down, a confirm button, or the mouse.

const ROW := 62.0
const SIZE := 30
const WIDE := 420.0

var chosen := 0
var _names: Array[String] = []
## Middle of the first row, on the 1280x720 page.
var _at := Vector2.ZERO
var _tick := 0


func _init(names: Array[String], at: Vector2) -> void:
	_names = names
	_at = at


## Reads the buttons. Returns the choice that was confirmed, or -1.
func tick() -> int:
	_tick += 1
	var by := int(Input.is_action_just_pressed("crouch")) - int(Input.is_action_just_pressed("look_up"))
	move(by)
	return chosen if Input.is_action_just_pressed("confirm") else -1


func move(by: int) -> void:
	chosen = posmod(chosen + by, _names.size())


## Follows the mouse, in page coordinates. Returns the choice that was clicked, or -1.
func mouse(event: InputEventMouse) -> int:
	for i in _names.size():
		if _row(i).has_point(event.position * 4.0):
			if event is InputEventMouseMotion:
				chosen = i
			elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				chosen = i
				return i
	return -1


func draw(canvas: CanvasItem) -> void:
	for i in _names.size():
		var row := _row(i)
		var is_chosen := i == chosen
		canvas.draw_rect(row, MenuScreen.GOLD_CARD if is_chosen else Color("0d0c20b8"))
		if is_chosen:
			canvas.draw_rect(row, MenuScreen.GOLD_EDGE, false, 3.0)
			var nudge := 3.0 if _tick / 18 % 2 == 0 else 0.0
			var tip := Vector2(row.position.x + 34.0 + nudge, row.get_center().y)
			canvas.draw_colored_polygon([tip, tip + Vector2(-14, -10), tip + Vector2(-14, 10)], MenuScreen.GOLD)
		var baseline := row.get_center().y + SIZE * 0.36
		canvas.draw_string(KeyIcons.bold, Vector2(row.position.x, baseline), _names[i], HORIZONTAL_ALIGNMENT_CENTER, WIDE, SIZE, MenuScreen.GOLD if is_chosen else MenuScreen.TEXT)


func _row(i: int) -> Rect2:
	return Rect2(_at + Vector2(-WIDE / 2.0, i * ROW - 26.0), Vector2(WIDE, 52))
