extends Node
## Goes from the start screen to the intro to the level, and back.

const STREET := preload("res://scenes/street.tscn")
const FADE := 0.06

var _screen: Node
var _next := Callable()
var _dark := ColorRect.new()


func _ready() -> void:
	# Read each key the moment it changes instead of once per drawn frame.
	Input.use_accumulated_input = false
	var layer := CanvasLayer.new()
	layer.layer = 20
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.color = Color.BLACK
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_dark)
	add_child(layer)
	_show_title()


func _physics_process(_delta: float) -> void:
	var is_leaving := _next.is_valid()
	_dark.modulate.a = move_toward(_dark.modulate.a, 1.0 if is_leaving else 0.0, FADE)
	if is_leaving and _dark.modulate.a == 1.0:
		var next := _next
		_next = Callable()
		next.call()


## The screen that asked to leave stands still while it gets dark.
func _leave_for(next: Callable) -> void:
	if _next.is_valid():
		return
	_screen.set_physics_process(false)
	_next = next


func _show(screen: Node) -> void:
	if _screen:
		_screen.queue_free()
	_screen = screen
	add_child(screen)


func _show_title() -> void:
	var title := TitleScreen.new()
	title.started.connect(_leave_for.bind(_show_intro))
	_show(title)


func _show_intro() -> void:
	var intro := Intro.new()
	intro.finished.connect(_leave_for.bind(_show_street))
	_show(intro)


func _show_street() -> void:
	var street := STREET.instantiate()
	street.quit.connect(_leave_for.bind(_show_title))
	_show(street)
