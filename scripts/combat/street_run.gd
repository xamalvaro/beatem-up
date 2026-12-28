class_name StreetRun
extends RefCounted
## One attempt at the street: walk, get locked in with a wave, clear it, go on.
## Like the Arena, it only moves when step() is called, so tests can play it.

enum State { WALKING, FIGHTING, WON, LOST }

const LENGTH := 1280.0
const VIEW := 320.0
const START_X := 70.0
const SPAWN_MARGIN := 20.0
## More zombies than this wait off screen until there is room.
const MAX_ALIVE := 4
const AXES: Array[float] = [300.0, 800.0]
const BANDAGES: Array[float] = [600.0, 960.0]
const HANDGUNS: Array[float] = [520.0, 1040.0]
const RIFLE := 920.0
const PANTS := 700.0
const JACKET := 870.0
const BULLETS: Array[float] = [660.0, 1000.0]

signal wave_started(number: int)
signal wave_cleared(number: int)
signal ended(won: bool)
signal secret_found

var arena := Arena.new()
var state := State.WALKING
var wave_index := 0
var ticks := 0
var best_combo := 0
var waves: Array[Wave] = [
	Wave.create(400.0, [12, 90, -240]),
	Wave.create(740.0, [12, -36, 180, -360, 480], [2]),
	Wave.create(1110.0, [12, -30, 90, -240, 360, -540, 660], [2, 5]),
]
var _secret := SecretCode.new()
var _secret_is_out := false
var _screen_locked := false
var _wave_tick := 0
var _arrived := 0


func _init() -> void:
	arena.hero.position.x = START_X
	arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best_combo = maxi(best_combo, hits))
	for x in AXES:
		arena.add_axe(x)
	for x in BANDAGES:
		arena.add_bandage(x)
	for x in HANDGUNS:
		arena.add_gun(Gun.handgun(), x)
	arena.add_armor(Hero.PANTS, PANTS)
	arena.add_armor(Hero.JACKET, JACKET)
	arena.add_gun(Gun.rifle(), RIFLE)
	for x in BULLETS:
		arena.add_bullets(x)
	_open_street()


func step(frame: InputFrame) -> void:
	arena.view_left = view_left()
	arena.view_right = view_left() + VIEW
	arena.step(InputFrame.new() if state == State.WON else frame)
	if state == State.WON or state == State.LOST:
		return
	ticks += 1
	if _secret.tick(frame) and not _secret_is_out:
		_drop_bazooka()
	if arena.hero.state == Hero.State.KNOCKED_OUT:
		_end(State.LOST)
	elif state == State.WALKING:
		if arena.hero.position.x >= waves[wave_index].center:
			_lock_in()
	else:
		_run_wave()


## Once per run, just ahead of him.
func _drop_bazooka() -> void:
	_secret_is_out = true
	var x := clampf(arena.hero.position.x + 30.0 * arena.hero.facing, arena.left_wall, arena.right_wall)
	arena.add_gun(Gun.bazooka(), x).fall_from_the_sky()
	secret_found.emit()


## Left edge of what the camera should show.
func view_left() -> float:
	if _screen_locked:
		return waves[wave_index].center - VIEW / 2.0
	var hero := arena.hero
	return clampf(hero.position.x + hero.facing * 20.0 - VIEW / 2.0, 0.0, LENGTH - VIEW)


func _lock_in() -> void:
	state = State.FIGHTING
	_screen_locked = true
	_wave_tick = 0
	_arrived = 0
	arena.left_wall = view_left() + Arena.EDGE
	arena.right_wall = view_left() + VIEW - Arena.EDGE
	wave_started.emit(wave_index + 1)


func _run_wave() -> void:
	var wave := waves[wave_index]
	_wave_tick += 1
	var alive := arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_alive()).size()
	if _arrived < wave.arrivals.size():
		var next := wave.arrivals[_arrived]
		if _wave_tick >= next.tick and alive < MAX_ALIVE:
			var x := view_left() + (VIEW + SPAWN_MARGIN if next.from_right else -SPAWN_MARGIN)
			if next.spits:
				arena.add_spitter(x)
			else:
				arena.add_zombie(x)
			_arrived += 1
	elif arena.zombies.is_empty():
		_clear_wave()


func _clear_wave() -> void:
	wave_cleared.emit(wave_index + 1)
	if wave_index == waves.size() - 1:
		_end(State.WON)
		return
	wave_index += 1
	state = State.WALKING
	_open_street()


func _open_street() -> void:
	_screen_locked = false
	arena.left_wall = Arena.EDGE
	arena.right_wall = LENGTH - Arena.EDGE


func _end(how: State) -> void:
	state = how
	ended.emit(how == State.WON)
