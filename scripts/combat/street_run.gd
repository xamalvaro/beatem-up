class_name StreetRun
extends RefCounted
## One attempt at the street: walk, get locked in with a wave, clear it, go on.
## Like the Arena, it only moves when step() is called, so tests can play it.

enum State { WALKING, FIGHTING, INSIDE, ENTRANCE, ENDING, WON, LOST }

## The same buildings come back every block, but other doors are open.
const BLOCK := 1280.0
const VIEW := 320.0
const START_X := 70.0
const SPAWN_MARGIN := 20.0
const MAX_SPITTERS := 3
## Every block has these. The guns and the armor lie on the first one only.
const AXES: Array[float] = [300.0, 800.0]
const HANDGUNS: Array[float] = [520.0, 1040.0]
const RIFLE := 920.0
const PANTS := 700.0
const JACKET := 870.0
## He holds up this long to go through a door, standing this close to it.
const DOOR_TICKS := 12
const DOOR_REACH := 11.0
## Without a scene, the Chief walks in from this far outside the screen.
const CHIEF_MARGIN := 30.0
const GYM_AXE := 660.0
const GYM_BULLETS := 930.0
const BULLETS: Array[float] = [660.0, 1000.0]

signal wave_started(number: int)
signal wave_cleared(number: int)
signal chief_arrived(chief: Chief)
signal rival_arrived(rival: Rival)
signal entrance_started(entrance: ChiefEntrance)
signal rival_entrance_started(entrance: RivalEntrance)
signal ending_started(ending: VialScene)
## He learned a special, and its finisher.
signal lesson_learned(special: String)
## He holds this kind of weapon for the first time.
signal weapon_found(kind: String)
signal ended(won: bool)
signal secret_found
signal went_inside(visit: RoomVisit)
signal went_outside
signal thought_started(thought: GateThought)

var arena := Arena.new()
var pot := ComboPot.new(arena)
var state := State.WALKING
var wave_index := 0
var ticks := 0
var best_combo := 0
var level: Level
var waves: Array[Wave]
var chief: Chief
## The boss of the Old Gym.
var rival: Rival
## The scene he arrives in, while it plays.
var entrance: ChiefEntrance
## The talk with the rival before his fight, while it plays.
var rival_entrance: RivalEntrance
## The scene after him, while it plays.
var ending: VialScene
## What he says at the closed gate, while he says it.
var thought: GateThought
var _has_thought := false
## The Doc's call after the rival, while it plays.
var phone_call: PhoneCall
var _chief_fell_at := 0.0
## Stays true once he is gone, unlike `chief`.
var _faces_chief := false
var _faces_rival := false
## What the hero had on the way to the retry wave.
var retry_gear: Gear
var retry_points := 0
## Stays true on later tries, also when he loses before he is back at him.
var has_met_chief := false
var rooms: Array[Room] = []
## Off while a card still has to be shown, so the scene can't push it away.
var may_meet_chief := true
## The room he is in, or null on the street.
var visit: RoomVisit
## What keeps the gym's ring closed.
var gate: GatePuzzle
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
func _init(luck_seed := 0, p_level := Level.long_night()) -> void:
	level = p_level
	waves = level.waves
	arena.hero.skills = level.skills.copy()
	var luck := RandomNumberGenerator.new()
	luck.seed = luck_seed
	for block in level.blocks:
		rooms.append_array(Room.pick_three(luck, block))
	if level.is_gym:
		rooms = Room.open_gym(luck)
	if level.is_gym:
		var gloves := RandomNumberGenerator.new()
		gloves.seed = hash([luck_seed, "gloves"])
		Room.hide_gloves(rooms, gloves)
	var fate := RandomNumberGenerator.new()
	fate.seed = hash([luck_seed, "trader"])
	for room in rooms:
		room.roll_trader(fate)
	var chance := RandomNumberGenerator.new()
	chance.seed = hash([luck_seed, "coach"])
	for room in rooms:
		room.roll_coach(chance)
	var care := RandomNumberGenerator.new()
	care.seed = hash([luck_seed, "bandages"])
	for room in rooms:
		room.stock_bandages(care)
	_slot_luck.seed = hash([luck_seed, "slots"])
	for block in level.blocks:
		Room.place_slots(rooms.slice(block * Room.GROUPS.size(), (block + 1) * Room.GROUPS.size()), _slot_luck)
	arena.hero.position.x = START_X
	arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best_combo = maxi(best_combo, hits))
	for block in level.blocks:
		for x in AXES:
			arena.add_axe(block * BLOCK + x)
		for x in BULLETS:
			arena.add_bullets(block * BLOCK + x)
	if level.is_gym:
		arena.add_axe(GYM_AXE)
		arena.add_bullets(GYM_BULLETS)
		var weights := RandomNumberGenerator.new()
		weights.seed = hash([luck_seed, "gate"])
		gate = GatePuzzle.new(arena.hero, weights)
		gate.zombies_called.connect(_on_gate_heard)
	else:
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
	elif state == State.ENTRANCE:
		fight_frame = InputFrame.new()
		if rival_entrance:
			if rival_entrance.step(frame):
				_end_rival_entrance()
		elif entrance.step(frame):
			_end_entrance()
	elif state == State.ENDING:
		fight_frame = InputFrame.new()
		if phone_call.step(frame) if phone_call else ending.step(frame):
			phone_call = null
			ending = null
			_end(State.WON)
			return
	elif thought:
		fight_frame = InputFrame.new()
		if thought.step(frame):
			thought = null
	elif gate and state == State.WALKING:
		gate.is_on = _waves_are_done
		fight_frame = gate.step(frame)
		arena.right_wall = _right_wall()
	elif gate:
		gate.drop()
	arena.step(fight_frame)
	pot.tick()
	if state == State.WON or state == State.LOST:
		return
	ticks += 1
	if not is_in_scene() and _secret.tick(frame) and not _secret_is_out:
		_drop_bazooka()
	_notice_weapon()
	# A trade after his gear was kept counts too, or another try would undo it.
	if retry_gear and arena.hero.is_transformed() and not (retry_gear.has_sparda or retry_gear.has_coach):
		retry_gear = Gear.of(arena.hero)
	if arena.hero.state == Hero.State.KNOCKED_OUT:
		_end(State.LOST)
	elif thought:
		pass
	elif state == State.WALKING:
		if not retry_gear and wave_index == level.retry_wave - 1 and arena.hero.position.x >= level.last_block():
			retry_gear = Gear.of(arena.hero)
			retry_points = pot.points
		if _waves_are_done:
			if gate and not gate.is_solved and not _has_thought:
				_think_at_the_gate()
			if thought:
				pass
			elif arena.hero.position.x >= level.chief_at():
				_meet_boss()
			else:
				_use_door(frame)
		elif arena.hero.position.x >= waves[wave_index].center:
			_start_wave()
		else:
			_use_door(frame)
	elif state == State.INSIDE:
		_use_door(frame)
	elif is_in_scene():
		pass
	elif _faces_rival:
		if arena.zombies.is_empty() and arena.hero.is_at_rest():
			state = State.ENDING
			phone_call = PhoneCall.new(arena.hero, view_left())
	elif _faces_chief:
		if not arena.zombies.is_empty():
			_chief_fell_at = chief.position.x
		elif not level.has_ending:
			_end(State.WON)
		elif arena.hero.is_at_rest():
			_find_vial()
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
	var has_free_hands := gate == null or gate.carried == null
	return has_free_hands and absf(arena.hero.position.x - door) <= DOOR_REACH and arena.hero.is_at_rest() and arena.is_quiet()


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
	return clampf(hero.position.x + hero.facing * 20.0 - VIEW / 2.0, _street_start, level.length() - VIEW)


func _notice_weapon() -> void:
	var hero := arena.hero
	var kind := Skills.GUN if hero.gun else Skills.AXE if hero.has_axe else ""
	if kind != "" and hero.skills.find_weapon(kind):
		weapon_found.emit(kind)


## Goes straight to the pizza trader, with something to trade.
func skip_to_trader(scene: SwordScene.Kind) -> void:
	rooms[0].bring_trader(scene)
	arena.hero.has_axe = true
	arena.hero.wear(Hero.JACKET)
	_go_inside(rooms[0])


## Goes straight to the coach, with something to give up.
func skip_to_coach(scene: CoachScene.Kind) -> void:
	var room := rooms[1]
	room.bring_coach(scene)
	arena.hero.has_axe = true
	arena.hero.wear(Hero.JACKET)
	_go_inside(room)
	_put_hero(visit.coach_x() - 60.0)


## Goes straight to a slot machine, with points to spend.
func skip_to_slots(points: int) -> void:
	pot.points = points
	var room: Room = rooms.filter(func(one: Room) -> bool: return one.has_slots)[0]
	room.has_ambush = false
	_go_inside(room)
	_put_hero(visit.slots_x())


## Goes straight to the last fight.
func skip_to_chief() -> void:
	_skip_waves()
	if gate:
		gate.open_now()
	_put_hero(level.chief_at() - VIEW / 2.0)


## Goes straight to the puzzle before the rival.
func skip_to_gate() -> void:
	_skip_waves()
	_put_hero(GatePuzzle.ROOKIE_AT)


func _skip_waves() -> void:
	_waves_are_done = true
	wave_index = waves.size() - 1
	for special: String in level.lessons.values():
		arena.hero.skills.learn(special)


func can_retry() -> bool:
	return state == State.LOST and has_met_chief and retry_gear != null


## Goes on from a run that he lost: at the retry wave, with the gear he had there.
## The street behind him is closed, or he could collect all of it again.
func retry(lost: StreetRun) -> void:
	retry_gear = lost.retry_gear
	retry_points = lost.retry_points
	pot.points = retry_points
	has_met_chief = true
	ticks = lost.ticks
	best_combo = lost.best_combo
	wave_index = level.retry_wave - 1
	_street_start = level.last_block()
	if gate:
		gate.open_now()
	_open_street()
	retry_gear.give_to(arena.hero)
	if level.is_gym:
		_move_gloves_ahead()
	_put_hero(level.last_block() + START_X)


## The rooms behind him are out of reach now. Gloves he had are not hidden again.
func _move_gloves_ahead() -> void:
	for room in rooms:
		for piece in room.pieces:
			if piece.loot == Room.Loot.GLOVES:
				piece.loot = Room.Loot.NOTHING
	if Hero.GLOVES not in arena.hero.armor:
		rooms[-1].pieces[0].loot = Room.Loot.GLOVES


func _start_wave() -> void:
	_wave_tick = 0
	_arrived = 0
	_lock_in(waves[wave_index].center)
	wave_started.emit(wave_index + 1)


## Once, when the last wave is gone: what the closed gate asks of him.
func _think_at_the_gate() -> void:
	if not (may_meet_chief and arena.hero.is_at_rest() and arena.is_quiet()):
		return
	_has_thought = true
	thought = GateThought.new(arena.hero)
	thought_started.emit(thought)


func _meet_boss() -> void:
	if not level.is_gym:
		_meet_chief()
		return
	if not (may_meet_chief and arena.hero.is_at_rest() and arena.is_quiet()):
		return
	has_met_chief = true
	_lock_in(level.length() - VIEW / 2.0)
	state = State.ENTRANCE
	rival_entrance = RivalEntrance.new(arena.hero, view_left())
	rival_entrance_started.emit(rival_entrance)


func _end_rival_entrance() -> void:
	rival_entrance = null
	state = State.FIGHTING
	rival = arena.add_rival(view_left() + RivalEntrance.DANIEL_AT)
	_faces_rival = true
	rival_arrived.emit(rival)


## The scene plays on every try. Whoever has seen it can skip it.
func _meet_chief() -> void:
	var plays_scene := level.has_entrance
	if plays_scene and not (may_meet_chief and arena.hero.is_at_rest()):
		return
	has_met_chief = true
	_lock_in(level.length() - VIEW / 2.0)
	if not plays_scene:
		_add_chief(view_left() - CHIEF_MARGIN)
		return
	state = State.ENTRANCE
	entrance = ChiefEntrance.new(arena.hero, view_left())
	entrance_started.emit(entrance)


func _end_entrance() -> void:
	entrance = null
	state = State.FIGHTING
	_add_chief(view_left() + ChiefEntrance.CHIEF_AT)
	chief.facing = 1


func _find_vial() -> void:
	state = State.ENDING
	ending = VialScene.new(arena.hero, _chief_fell_at, view_left())
	ending_started.emit(ending)


## A scene plays and nobody can fight. Pausing still works.
func is_in_scene() -> bool:
	return entrance != null or rival_entrance != null or ending != null or phone_call != null or thought != null \
			or visit != null and visit.coaching != null


## How far the player is with skipping it.
func skip_share() -> float:
	if entrance:
		return entrance.skip.share()
	if rival_entrance:
		return rival_entrance.skip.share()
	if thought:
		return thought.skip.share()
	if visit and visit.coaching:
		return visit.coaching.skip.share()
	if phone_call:
		return phone_call.skip.share()
	return ending.skip.share() if ending else 0.0


func _add_chief(x: float) -> void:
	chief = arena.add_chief(x)
	_faces_chief = true
	chief.hydrant_x = level.hydrant_at()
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
			elif next.boxes:
				arena.add_boxer(x)
			else:
				arena.add_zombie(x)
			_arrived += 1
	elif arena.zombies.is_empty():
		_clear_wave()


func _spitters_alive() -> int:
	return arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie is Spitter and zombie.is_alive()).size()


func _clear_wave() -> void:
	wave_cleared.emit(wave_index + 1)
	var lesson: String = level.lessons.get(wave_index + 1, "")
	if lesson != "" and arena.hero.skills.learn(lesson):
		lesson_learned.emit(lesson)
	if wave_index == waves.size() - 1:
		_waves_are_done = true
	else:
		wave_index += 1
	state = State.WALKING
	_open_street()


func _open_street() -> void:
	_screen_locked = false
	arena.left_wall = _street_start + Arena.EDGE
	arena.right_wall = _right_wall()


func _right_wall() -> float:
	return GatePuzzle.WALL if gate and not gate.is_open() else level.length() - Arena.EDGE


## They come from behind him, one common zombie and then a boxer.
func _on_gate_heard(count: int) -> void:
	for i in count:
		var x := view_left() - SPAWN_MARGIN - i * 40.0
		if i % 2 == 0:
			arena.add_zombie(x)
		else:
			arena.add_boxer(x)


func _end(how: State) -> void:
	state = how
	ended.emit(how == State.WON)
