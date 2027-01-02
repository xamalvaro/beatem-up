class_name StreetRun
extends RefCounted
## One attempt at the street: walk, get locked in with a wave, clear it, go on.
## Like the Arena, it only moves when step() is called, so tests can play it.

enum State { WALKING, FIGHTING, INSIDE, WON, LOST }

## The same buildings come back every block, but other doors are open.
const BLOCK := 1280.0
const BLOCKS := 4
const LENGTH := BLOCK * BLOCKS
const VIEW := 320.0
const START_X := 70.0
const SPAWN_MARGIN := 20.0
const MAX_SPITTERS := 3
## Where the three waves of a block start.
const WAVE_CENTERS: Array[float] = [400.0, 740.0, 1110.0]
## Every block has these. The guns and the armor lie on the first one only.
const AXES: Array[float] = [300.0, 800.0]
const HANDGUNS: Array[float] = [520.0, 1040.0]
const RIFLE := 920.0
const PANTS := 700.0
const JACKET := 870.0
## He holds up this long to go through a door, standing this close to it.
## The Chief comes once every wave is cleared and the hero is at the end of the
## street. He walks in from behind.
const CHIEF_AT := LENGTH - 60.0
const CHIEF_MARGIN := 30.0
const HYDRANT_AT := LENGTH - 170.0
## After losing to the Chief he tries again from this wave, the first of the
## last block.
const RETRY_WAVE := 10
const RETRY_BLOCK := BLOCK * (BLOCKS - 1)
const DOOR_TICKS := 12
const DOOR_REACH := 11.0
const BULLETS: Array[float] = [660.0, 1000.0]

signal wave_started(number: int)
signal wave_cleared(number: int)
signal chief_arrived(chief: Chief)
signal ended(won: bool)
signal secret_found
signal went_inside(visit: RoomVisit)
signal went_outside

var arena := Arena.new()
var pot := ComboPot.new(arena)
var state := State.WALKING
var wave_index := 0
var ticks := 0
var best_combo := 0
var waves: Array[Wave] = [
	Wave.create(WAVE_CENTERS[0], [12, 90, -240]),
	Wave.create(WAVE_CENTERS[1], [12, -36, 180, -360, 480], [2]),
	Wave.create(WAVE_CENTERS[2], [12, -30, 90, -240, 360, -540, 660], [2, 5]),
]
var chief: Chief
## What the hero had on the way to RETRY_WAVE.
var retry_gear: Gear
var retry_points := 0
## Stays true on later tries, also when he loses before he is back at him.
var has_met_chief := false
var rooms: Array[Room] = []
## The room he is in, or null on the street.
var visit: RoomVisit
var _door_ticks := 0
## Holding up through a door must not take him straight back.
var _let_go_of_up := true
var _slot_luck := RandomNumberGenerator.new()
var _secret := SecretCode.new()
var _secret_is_out := false
## Nothing further left can be reached.
var _street_start := 0.0
var _screen_locked := false
var _locked_center := 0.0
var _waves_are_done := false
var _wave_tick := 0
var _arrived := 0


## The same seed always opens the same doors.
func _init(luck_seed := 0) -> void:
	var luck := RandomNumberGenerator.new()
	luck.seed = luck_seed
	for block in BLOCKS:
		rooms.append_array(Room.pick_three(luck, block))
	var fate := RandomNumberGenerator.new()
	fate.seed = hash([luck_seed, "trader"])
	for room in rooms:
		room.roll_trader(fate)
	_slot_luck.seed = hash([luck_seed, "slots"])
	for block in BLOCKS:
		Room.place_slots(rooms.slice(block * Room.GROUPS.size(), (block + 1) * Room.GROUPS.size()), _slot_luck)
	for block in range(1, BLOCKS):
		for center in WAVE_CENTERS:
			var number := waves.size() + 1
			waves.append(Wave.crowd(block * BLOCK + center, number + 4, number / 2, 4 + (number - 1) / 4))
	arena.hero.position.x = START_X
	arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best_combo = maxi(best_combo, hits))
	for block in BLOCKS:
		for x in AXES:
			arena.add_axe(block * BLOCK + x)
		for x in BULLETS:
			arena.add_bullets(block * BLOCK + x)
	for x in HANDGUNS:
		arena.add_gun(Gun.handgun(), x)
	arena.add_armor(Hero.PANTS, PANTS)
	arena.add_armor(Hero.JACKET, JACKET)
	arena.add_gun(Gun.rifle(), RIFLE)
	_open_street()


func step(frame: InputFrame) -> void:
	arena.view_left = view_left()
	arena.view_right = view_left() + VIEW
	var fight_frame := frame
	if state == State.WON:
		fight_frame = InputFrame.new()
	elif state == State.INSIDE:
		fight_frame = visit.step(frame)
	arena.step(fight_frame)
	pot.tick()
	if state == State.WON or state == State.LOST:
		return
	ticks += 1
	if _secret.tick(frame) and not _secret_is_out:
		_drop_bazooka()
	# A trade after his gear was kept counts too, or another try would undo it.
	if retry_gear and arena.hero.has_sparda and not retry_gear.has_sparda:
		retry_gear = Gear.of(arena.hero)
	if arena.hero.state == Hero.State.KNOCKED_OUT:
		_end(State.LOST)
	elif state == State.WALKING:
		if not retry_gear and wave_index == RETRY_WAVE - 1 and arena.hero.position.x >= RETRY_BLOCK:
			retry_gear = Gear.of(arena.hero)
			retry_points = pot.points
		if _waves_are_done:
			if arena.hero.position.x >= CHIEF_AT:
				_meet_chief()
			else:
				_use_door(frame)
		elif arena.hero.position.x >= waves[wave_index].center:
			_start_wave()
		else:
			_use_door(frame)
	elif state == State.INSIDE:
		_use_door(frame)
	elif chief:
		if arena.zombies.is_empty():
			_end(State.WON)
	else:
		_run_wave()


## The open door he stands at. Inside, that is the way out.
func door_in_reach() -> bool:
	return _is_at_exit() or _room_in_reach() != null


## The wall stops him past the middle of the exit, so all of that side counts.
func _is_at_exit() -> bool:
	return visit != null and visit.is_calm() and arena.hero.is_at_rest() \
			and arena.hero.position.x <= visit.room.left + Room.EXIT + DOOR_REACH


func _room_in_reach() -> Room:
	if state == State.WALKING:
		for room in rooms:
			if _is_at(room.door):
				return room
	return null


func _is_at(door: float) -> bool:
	return absf(arena.hero.position.x - door) <= DOOR_REACH and arena.hero.is_at_rest() and arena.is_quiet()


func _use_door(frame: InputFrame) -> void:
	_let_go_of_up = _let_go_of_up or frame.direction.y >= 0
	_door_ticks = _door_ticks + 1 if _let_go_of_up and frame.direction == Vector2i.UP and door_in_reach() else 0
	if _door_ticks < DOOR_TICKS:
		return
	_door_ticks = 0
	_let_go_of_up = false
	if visit:
		_go_outside()
	else:
		_go_inside(_room_in_reach())


func _go_inside(room: Room) -> void:
	state = State.INSIDE
	visit = RoomVisit.new(room, arena, pot, _slot_luck)
	arena.left_wall = room.left + Arena.EDGE
	arena.right_wall = room.left + VIEW - Arena.EDGE
	_put_hero(room.left + Room.EXIT)
	went_inside.emit(visit)


func _go_outside() -> void:
	state = State.WALKING
	var door := visit.room.door
	visit = null
	_open_street()
	_put_hero(door)
	went_outside.emit()


func _put_hero(x: float) -> void:
	arena.hero.position.x = x
	arena.hero.facing = 1
	arena.view_left = view_left()
	arena.view_right = view_left() + VIEW
	arena.hero.reset_physics_interpolation()


## Once per run, just ahead of him.
func _drop_bazooka() -> void:
	_secret_is_out = true
	var x := clampf(arena.hero.position.x + 30.0 * arena.hero.facing, arena.left_wall, arena.right_wall)
	arena.add_gun(Gun.bazooka(), x).fall_from_the_sky()
	secret_found.emit()


## Left edge of what the camera should show.
func view_left() -> float:
	if visit:
		return visit.room.left
	if _screen_locked:
		return _locked_center - VIEW / 2.0
	var hero := arena.hero
	return clampf(hero.position.x + hero.facing * 20.0 - VIEW / 2.0, _street_start, LENGTH - VIEW)


## Goes straight to the pizza trader, with something to trade.
func skip_to_trader(scene: SwordScene.Kind) -> void:
	rooms[0].bring_trader(scene)
	arena.hero.has_axe = true
	arena.hero.wear(Hero.JACKET)
	_go_inside(rooms[0])


## Goes straight to a slot machine, with points to spend.
func skip_to_slots(points: int) -> void:
	pot.points = points
	var room: Room = rooms.filter(func(one: Room) -> bool: return one.has_slots)[0]
	room.has_ambush = false
	_go_inside(room)
	_put_hero(visit.slots_x())


## Goes straight to the last fight.
func skip_to_chief() -> void:
	_waves_are_done = true
	wave_index = waves.size() - 1
	_put_hero(CHIEF_AT - VIEW / 2.0)


func can_retry() -> bool:
	return state == State.LOST and has_met_chief and retry_gear != null


## Goes on from a run that he lost: at RETRY_WAVE, with the gear he had there.
## The street behind him is closed, or he could collect all of it again.
func retry(lost: StreetRun) -> void:
	retry_gear = lost.retry_gear
	retry_points = lost.retry_points
	pot.points = retry_points
	has_met_chief = true
	ticks = lost.ticks
	best_combo = lost.best_combo
	wave_index = RETRY_WAVE - 1
	_street_start = RETRY_BLOCK
	_open_street()
	retry_gear.give_to(arena.hero)
	_put_hero(RETRY_BLOCK + START_X)


func _start_wave() -> void:
	_wave_tick = 0
	_arrived = 0
	_lock_in(waves[wave_index].center)
	wave_started.emit(wave_index + 1)


func _meet_chief() -> void:
	has_met_chief = true
	_lock_in(LENGTH - VIEW / 2.0)
	chief = arena.add_chief(view_left() - CHIEF_MARGIN)
	chief.hydrant_x = HYDRANT_AT
	chief_arrived.emit(chief)


func _lock_in(center: float) -> void:
	state = State.FIGHTING
	_screen_locked = true
	_locked_center = center
	arena.left_wall = view_left() + Arena.EDGE
	arena.right_wall = view_left() + VIEW - Arena.EDGE


func _run_wave() -> void:
	var wave := waves[wave_index]
	_wave_tick += 1
	var alive := arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_alive()).size()
	if _arrived < wave.arrivals.size():
		var next := wave.arrivals[_arrived]
		if _wave_tick >= next.tick and alive < wave.max_alive and not (next.spits and _spitters_alive() >= MAX_SPITTERS):
			var x := view_left() + (VIEW + SPAWN_MARGIN if next.from_right else -SPAWN_MARGIN)
			if next.spits:
				arena.add_spitter(x)
			else:
				arena.add_zombie(x)
			_arrived += 1
	elif arena.zombies.is_empty():
		_clear_wave()


func _spitters_alive() -> int:
	return arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie is Spitter and zombie.is_alive()).size()


func _clear_wave() -> void:
	wave_cleared.emit(wave_index + 1)
	if wave_index == waves.size() - 1:
		_waves_are_done = true
	else:
		wave_index += 1
	state = State.WALKING
	_open_street()


func _open_street() -> void:
	_screen_locked = false
	arena.left_wall = _street_start + Arena.EDGE
	arena.right_wall = LENGTH - Arena.EDGE


func _end(how: State) -> void:
	state = how
	ended.emit(how == State.WON)
