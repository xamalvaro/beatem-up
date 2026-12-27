extends Node2D
## Practice street: try every move on zombies that don't fight back.

const GROUND_Y := 142.0
const STREET_LENGTH := 640.0
const SCREEN := Vector2(320, 180)
const CAMERA_SPEED := 0.12
const SHAKE_FADE := 0.82

var arena := Arena.new()
var _camera := Camera2D.new()
var _hud := CombatHud.new()
var _sparks := HitSparks.new()
var _shake := 0.0


func _ready() -> void:
	# Read each key the moment it changes instead of once per drawn frame.
	Input.use_accumulated_input = false
	add_child(StreetBackdrop.new())
	arena.position.y = GROUND_Y
	arena.right_wall = STREET_LENGTH - arena.left_wall
	arena.hero.position.x = 120.0
	for x: float in [180.0, 300.0, 330.0, 480.0]:
		arena.add_zombie(x)
	add_child(arena)
	arena.add_child(_sparks)
	arena.hit_landed.connect(_on_hit_landed)
	arena.combo_changed.connect(_hud.show_combo)
	arena.hero.move_started.connect(_hud.show_move)
	_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(_camera)
	_camera.position.x = _camera_target()
	add_child(_hud)


func _physics_process(_delta: float) -> void:
	arena.step(InputFrame.from_devices())
	_sparks.tick()
	_hud.tick(arena.combo_hits > 0)
	_camera.position.x = lerpf(_camera.position.x, _camera_target(), CAMERA_SPEED)
	_shake *= SHAKE_FADE
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	if Input.is_action_just_pressed("toggle_help"):
		_hud.toggle_help()


func _camera_target() -> float:
	var hero := arena.hero
	return clampf(hero.position.x + hero.facing * 20.0 - SCREEN.x / 2.0, 0.0, STREET_LENGTH - SCREEN.x)


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	_shake = maxf(_shake, hit.shake)
	_sparks.burst(at, hit.shake > 0.0)
