extends Node2D
## Practice street: small groups of zombies keep coming, and a knockout starts over.

const GROUND_Y := 142.0
const STREET_LENGTH := 640.0
const SCREEN := Vector2(320, 180)
const CAMERA_SPEED := 0.12
const SHAKE_FADE := 0.82
const HURT_SHAKE := 3.0
## How far outside the screen new zombies appear.
const SPAWN_MARGIN := 20.0
const SPAWN_GAP := 26.0
## Zombies per group. The last size repeats.
const GROUPS: Array[int] = [1, 2, 3, 4]
const AXE_X := 370.0
## A new axe appears this long after the last one was thrown.
const NEW_AXE_TICKS := 300
const NEXT_GROUP_TICKS := 70
const RESTART_TICKS := 130

var arena: Arena
var _camera := Camera2D.new()
var _hud := CombatHud.new()
var _sparks: HitSparks
var _struggle: StrugglePrompt
var _shake := 0.0
var _group := 0
var _wait := 0
var _axe_wait := 0


func _ready() -> void:
	# Read each key the moment it changes instead of once per drawn frame.
	Input.use_accumulated_input = false
	add_child(StreetBackdrop.new())
	_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(_camera)
	add_child(_hud)
	_start_fight()


func _physics_process(_delta: float) -> void:
	arena.step(InputFrame.from_devices())
	_sparks.tick()
	_struggle.tick()
	_hud.tick(arena.combo_hits > 0)
	_camera.position.x = lerpf(_camera.position.x, _camera_target(), CAMERA_SPEED)
	_shake *= SHAKE_FADE
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	if Input.is_action_just_pressed("toggle_help"):
		_hud.toggle_help()
	_run_groups()
	_bring_new_axe()


func _start_fight() -> void:
	if arena:
		arena.queue_free()
	arena = Arena.new()
	arena.position.y = GROUND_Y
	arena.right_wall = STREET_LENGTH - arena.left_wall
	arena.hero.position.x = STREET_LENGTH / 2.0
	add_child(arena)
	_sparks = HitSparks.new()
	arena.add_child(_sparks)
	_struggle = StrugglePrompt.new(arena.hero)
	arena.add_child(_struggle)
	arena.hit_landed.connect(_on_hit_landed)
	arena.hero_hurt.connect(_on_hero_hurt)
	arena.combo_changed.connect(_hud.show_combo)
	arena.hero.move_started.connect(_hud.show_move)
	arena.hero.health_changed.connect(_hud.show_health)
	_hud.show_health(Hero.MAX_HEALTH)
	_hud.show_message("")
	_camera.position.x = _camera_target()
	_group = 0
	_wait = 0
	_axe_wait = 0
	arena.add_axe(AXE_X)


func _run_groups() -> void:
	if arena.hero.state == Hero.State.KNOCKED_OUT:
		_hud.show_message("KNOCKED OUT")
		_wait += 1
		if _wait >= RESTART_TICKS:
			_start_fight()
	elif arena.zombies.is_empty():
		_wait += 1
		if _wait >= NEXT_GROUP_TICKS:
			_wait = 0
			_send_group(GROUPS[mini(_group, GROUPS.size() - 1)])
			_group += 1


func _bring_new_axe() -> void:
	if arena.hero.has_axe or not arena.axes.is_empty() or not arena.thrown_axes.is_empty():
		_axe_wait = 0
		return
	_axe_wait += 1
	if _axe_wait >= NEW_AXE_TICKS:
		arena.add_axe(AXE_X)


## New zombies walk in from both sides, just out of view. At either end of the
## street they all come from the open side.
func _send_group(count: int) -> void:
	var view := _camera_target()
	for i in count:
		var distance := SPAWN_MARGIN + i / 2 * SPAWN_GAP
		var from_right := i % 2 == 0
		if view < SPAWN_MARGIN or view > STREET_LENGTH - SCREEN.x - SPAWN_MARGIN:
			from_right = view < SPAWN_MARGIN
			distance = SPAWN_MARGIN + i * SPAWN_GAP
		arena.add_zombie(_camera.position.x + (SCREEN.x + distance if from_right else -distance))


func _camera_target() -> float:
	var hero := arena.hero
	return clampf(hero.position.x + hero.facing * 20.0 - SCREEN.x / 2.0, 0.0, STREET_LENGTH - SCREEN.x)


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	_shake = maxf(_shake, hit.shake)
	_sparks.burst(at, hit.shake > 0.0)


func _on_hero_hurt(at: Vector2) -> void:
	_shake = maxf(_shake, HURT_SHAKE)
	_sparks.burst(at, true)
