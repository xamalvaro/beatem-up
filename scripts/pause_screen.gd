class_name PauseScreen
extends MenuScreen
## The pause menu. The fight waits while it is open.

enum Choice { RESUME, MOVES, RESTART, QUIT }

const NAMES: Array[String] = ["Resume", "Moves", "Restart level", "Start screen"]

var _list: ChoiceList
var _clicked := -1


func _init() -> void:
	super()
	visible = false


func open() -> void:
	_list = ChoiceList.new(NAMES, Vector2(640, 300))
	_clicked = -1
	visible = true
	_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	if visible and event is InputEventMouse:
		_clicked = maxi(_clicked, _list.mouse(event))


## Returns what the player picked, or -1.
func tick() -> int:
	_canvas.queue_redraw()
	var picked := maxi(_list.tick(), _clicked)
	_clicked = -1
	if Input.is_action_just_pressed("pause"):
		picked = Choice.RESUME
	return picked


func _draw_page() -> void:
	if _list == null:
		return
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.027, 0.024, 0.078, 0.78))
	_canvas.draw_string(KeyIcons.bold, Vector2(0, 220), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, 1280, 64, TEXT)
	_list.draw(_canvas)
	var x := 640.0 - (KeyIcons.width_of("ESC", 34.0) + 92.0) / 2.0
	x += KeyIcons.draw_key(_canvas, "ESC", Vector2(x, 590), 34.0) + 12.0
	_write("resume", Vector2(x, 614), 20, SOFT)
