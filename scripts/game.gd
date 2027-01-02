extends Node
## Goes from the start screen to the intro, through the levels, and back.

const STREET := preload("res://scenes/street.tscn")
const FADE := 0.06

var _coach_scene := CoachScene.Kind.MORNING_RUN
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
	# For testing, from anywhere: K goes straight to Daniel, and G to the gate before him.
	if Input.is_action_just_pressed("test_rival"):
		_leave_for(_test_gym.bind(true, false))
	if Input.is_action_just_pressed("test_gate"):
		_leave_for(_test_gym.bind(false, true))
	if Input.is_action_just_pressed("test_coach"):
		_leave_for(_test_coach)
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
	street.went_on.connect(func(gear: Gear, points: int) -> void: _leave_for(_show_gym.bind(gear, points, false)))
	_show(street)


## Brings along what he has now, and every special of level 1.
func _test_gym(at_the_boss: bool, at_the_gate: bool) -> void:
	var gear: Gear = null
	var points := 0
	if "run" in _screen:
		gear = Gear.of(_screen.run.arena.hero)
		points = _screen.run.pot.points
		for special in Skills.SPECIALS:
			gear.skills.learn(special)
	_show_gym(gear, points, at_the_boss, at_the_gate)


## The other scene each time.
func _test_coach() -> void:
	_coach_scene = CoachScene.Kind.MORNING_RUN if _coach_scene == CoachScene.Kind.TEN_COUNT else CoachScene.Kind.TEN_COUNT
	_show_gym(null, 0, false, false, true)


## Level 2. He keeps what he had at the end of level 1.
func _show_gym(gear: Gear, points: int, at_the_boss: bool, at_the_gate := false, at_the_coach := false) -> void:
	var street := STREET.instantiate()
	street.make_level = Level.old_gym
	street.start_gear = gear
	street.start_points = points
	street.starts_at_boss = at_the_boss
	street.starts_at_gate = at_the_gate
	street.starts_at_coach = at_the_coach
	street.coach_scene = _coach_scene
	street.quit.connect(_leave_for.bind(_show_title))
	_show(street)
