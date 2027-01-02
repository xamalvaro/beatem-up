class_name Rival
extends Zombie
## The boss of the Old Gym: the hero's old boxing rival,
## with one arm grown huge. He learns the moves
## the hero uses. A move he has seen twice lately he parries, and then counters.
## Parrying him makes him stagger. He is only wide open while his fist is stuck
## in the ground after the earthquake.

## What he can read now, as the names of the moves.
signal learned(moves: Array[String])
signal slipped(at: Vector2)
## He knocked the hero's attack aside.
signal swatted(at: Vector2)
## The earthquake starts here and runs toward `direction`.
signal struck_ground(at: Vector2, direction: int)
## His fist goes up: spikes are coming.
signal quake_warned
signal opened_up
signal went_down

const SHEET_OF_HIS: Texture2D = preload("res://assets/gym/rival.png")
const CEL_SIZE := 96
const CEL_MIDDLE := 42
const TALL := 44.0
const HALF_WIDTH := 8.0
const EDGE_ROOM := 18.0
const RIVAL_HEALTH := 480
## A hit that kills anyone else takes this share, and only while he is open.
const KILLING_SHARE := 0.125
## From here on he is faster and remembers longer.
const SECOND_WIND := 0.5
## He reads a move that is in his memory this often.
const KNOWN_AFTER := 2
const MEMORY := 7
const LONG_MEMORY := 10

const WALK := 0.95
const STAND_OFF := 38.0
const WAIT := 64
const SHORT_WAIT := 42
const HASTE := 0.82
## He lets himself be hit this many times, then hops back.
const COMBO_LIMIT := 6
const COMBO_TICKS := 40
const LIGHT_PUSH := 0.5
const LONGEST_STUN := 26
const HOP_TICKS := 20
const HOP_SPEED := 3.2
const SLIP_TICKS := 18
## His steps stop here, so he doesn't end up inside the hero.
const CLOSEST := 25.0
## Farther away than this he only slips, without punching back.
const COUNTER_RANGE := 82.0
const STAGGER := 34
const SWAT_TICKS := 16
## Farther away than this he can't reach the blow, so he slips it.
const SWAT_RANGE := 62.0
## Before the earthquake he leaps away, over the hero if there is more room there.
const LEAP_SPEED := 5.4
const LEAP_TO := 92.0
const QUAKE_WARNING := 52
const QUAKES_AT: Array[float] = [0.75, 0.5, 0.25]
const QUAKE_FALL := 5
## His fist is stuck this long, and he is open.
const OPEN_TICKS := 84
const QUAKE_RETURN := 16
const FIST_AT := 27.0
## He drifts in and out of range while he waits for his turn.
const SWAY := 7.0
const SWAY_TICKS := 76
const STEP_OUT := 9.0
const RETREAT := 0.75
const TAUNT_TICKS := 26

## Everything about each punch: its warning, strike and follow-through in
## ticks, its damage, where it hits facing right, and how far he steps in.
class Punch:
	var row: int
	var windup: int
	var strike: int
	var follow: int
	var damage: int
	var reach: Rect2
	var leap: float

	func _init(p_row: int, p_windup: int, p_strike: int, p_follow: int, p_damage: int, p_reach: Rect2, p_leap: float) -> void:
		row = p_row
		windup = p_windup
		strike = p_strike
		follow = p_follow
		damage = p_damage
		reach = p_reach
		leap = p_leap

static var PUNCHES: Dictionary[State, Punch] = {
	State.JAB: Punch.new(3, 18, 4, 9, 6, Rect2(0, -42, 38, 24), 2.0),
	State.CROSS: Punch.new(4, 20, 4, 22, 10, Rect2(0, -42, 41, 24), 2.6),
	# Low enough to jump over.
	State.BODY_BLOW: Punch.new(5, 26, 5, 24, 10, Rect2(0, -17, 40, 15), 2.6),
	State.UPPERCUT: Punch.new(6, 34, 6, 36, 15, Rect2(-2, -66, 27, 62), 2.4),
	State.COUNTER: Punch.new(4, 16, 5, 30, 12, Rect2(0, -42, 41, 30), 3.6),
}
## He repeats these in order, so the player can learn them back.
const PLAN: Array[Array] = [
	[State.JAB, State.CROSS], [State.BODY_BLOW], [State.JAB, State.JAB, State.UPPERCUT], [State.QUAKE], [State.JAB, State.BODY_BLOW], [State.UPPERCUT]]

const QUAKE_ROW := 11
const PUNCH_WARNINGS := 6
const PUNCH_BLOWS := 3
const PUNCH_RETURNS := 5

static var _bounce := _row(0, 10, 3)
static var _step := _row(1, 8)
static var _slip := _row(2, 9, 2)
static var _reel := _row(7, 9, 4)
static var _falling := _row(8, 8, 6)
static var _taunt := _row(9, 6, 4)
static var _swat := _row(10, 8, 2)
## Only for the scene before the fight.
static var _hunched: Array[Cel] = [_drawing(12, 0, 12), _drawing(12, 1, 12), _drawing(12, 2, 12), _drawing(12, 3, 12)]
static var _flex: Array[Cel] = [_drawing(12, 4, 2), _drawing(12, 5, 2), _drawing(12, 6, 2), _drawing(12, 7, 8), _drawing(12, 8, 8), _drawing(12, 9)]

var is_open := false
## The edges of the ring.
var walls := Vector2(-INF, INF)
## His last few hits taken, by the name of the move.
var _memory: Array[String] = []
var _plan_step := 0
var _punches_left: Array = []
var _has_struck := false
var _combo := 0
var _combo_left := 0
var _flinch_left := 0
var _wants_to_taunt := false
var _hero_x := 0.0
## Knocked off balance by a parry, so he can't read anything for a moment.
var _is_staggered := false
## Each quarter of his health lost makes the earthquake the next thing he does.
var _wants_to_quake := false
var _quakes_due := 0
var _beat := 0
var _stride := 0.0


func _init() -> void:
	super()
	health = RIVAL_HEALTH
	full_health = RIVAL_HEALTH
	is_heavy = true
	edge_room = EDGE_ROOM
	half_width = HALF_WIDTH
	standing_height = TALL
	_shadow.scale.x = 1.6


func known_moves() -> Array[String]:
	var known: Array[String] = []
	for name in _memory:
		if name not in known and _memory.count(name) >= KNOWN_AFTER:
			known.append(name)
	return known


## Big moves he always sees coming, unless he is open.
func slips(hit: Hit) -> bool:
	if is_open or not is_alive() or state == State.QUAKE:
		return false
	return hit.kills and not hit.is_knockout or not _is_staggered and _memory.count(hit.title) >= KNOWN_AFTER


## Near enough he parries the blow. Kicks that kill and shots he slips.
func slip(hero: Hero, hit: Hit) -> void:
	facing = 1 if hero.position.x > position.x else -1
	velocity = Vector2.ZERO
	_combo = 0
	_is_staggered = false
	_punches_left = []
	if hit.kills or absf(hero.position.x - position.x) > SWAT_RANGE:
		_enter(State.SLIP)
		slipped.emit(position + Vector2(0, -42))
		return
	_enter(State.SWAT)
	hitstop = Hero.RECOIL_FREEZE
	hero.get_parried(facing)
	swatted.emit(position + Vector2(20 * facing, -30))


func can_be_hit() -> bool:
	return in_view and is_alive() and state not in [State.SLIP, State.SWAT, State.HOP, State.LEAP] and not (state == State.COUNTER and _state_tick < PUNCHES[State.COUNTER].windup)


func can_start_glowing() -> bool:
	return false


func is_attacking() -> bool:
	return PUNCHES.has(state) or state in [State.SLIP, State.SWAT, State.LEAP, State.QUAKE]


func is_standing() -> bool:
	return is_alive() and state != State.LEAP


func is_reeling() -> bool:
	return _combo_left > 0 or state == State.STUNNED


func is_striking() -> bool:
	if not PUNCHES.has(state) or _has_struck or hitstop > 0:
		return false
	var tick := _state_tick - _windup_ticks()
	return tick >= 0 and tick < PUNCHES[state].strike


func strike_box() -> Rect2:
	var box := PUNCHES[state].reach
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func strike_damage() -> int:
	return PUNCHES[state].damage


func on_strike_landed(freeze: int) -> void:
	hitstop = freeze
	_has_struck = true


## He only staggers. Knocking the counter aside also makes him forget.
func get_parried(away: int) -> void:
	var was_counter := state == State.COUNTER
	super(away)
	_punches_left = []
	_combo = 0
	_stun_left = STAGGER
	_is_staggered = true
	if was_counter:
		_forget()


func damage_from(hit: Hit, damage: int) -> int:
	if not hit.kills:
		return damage
	return ceili(full_health * KILLING_SHARE) if is_open or hit.is_knockout else 0


func take_hit(hit: Hit, damage: int, away: int) -> void:
	health = maxi(health - damage, 0)
	while _quakes_due < QUAKES_AT.size() and health <= full_health * QUAKES_AT[_quakes_due]:
		_quakes_due += 1
		_wants_to_quake = true
	hitstop = hit.hitstop
	_combo_left = COMBO_TICKS
	_flinch_left = 8
	flash(Color(2.5, 2.3, 2.1))
	if not is_open:
		_remember(hit.title)
	if not is_alive():
		_go_down(away)
		return
	if is_open or state == State.QUAKE:
		return
	_combo += 1
	# A punch that is on its way still comes.
	if PUNCHES.has(state) and not _has_struck and _state_tick < _windup_ticks() + PUNCHES[state].strike:
		return
	facing = -away
	velocity = Vector2(minf(hit.push, 1.0) * LIGHT_PUSH * away, 0)
	_stun_left = mini(maxi(hit.stun, 18), LONGEST_STUN)
	_enter(State.STUNNED)


## Loose hits don't matter to him. He has a rule of his own.
func shrug_off(_hero: Hero, _strikes_back: bool) -> void:
	hitstop = SHRUG_FREEZE


func get_stuck() -> void:
	pass


func come_loose() -> void:
	pass


## He has to be there for the end of the fight.
func cut_in_half() -> void:
	pass


func wash_away() -> void:
	pass


func tick(hero: Hero, may_attack: bool, in_front: bool) -> void:
	_hero_x = hero.position.x
	if hitstop == 0:
		_beat += 1
		_stride += velocity.x * facing if state == State.WALK else 0.0
		_combo_left = maxi(_combo_left - 1, 0)
		_flinch_left = maxi(_flinch_left - 1, 0)
		if _combo >= COMBO_LIMIT and state == State.STUNNED and not is_open:
			_hop_back(hero)
	super(hero, may_attack, in_front)


func _hunt(hero: Hero, may_attack: bool, _in_front: bool) -> void:
	_combo = 0 if _combo_left == 0 else _combo
	var gap := hero.position.x - position.x
	if gap != 0.0:
		facing = 1 if gap > 0.0 else -1
	if _wants_to_taunt and absf(gap) > STAND_OFF:
		_wants_to_taunt = false
		velocity.x = 0.0
		_enter(State.TAUNT)
		return
	if on_street and may_attack and _wants_to_quake:
		_leap(hero)
		return
	if on_street and may_attack and attack_delay == 0 and absf(gap) <= STAND_OFF + 10.0:
		_punches_left = PLAN[_plan_step].duplicate()
		_plan_step = (_plan_step + 1) % PLAN.size()
		if _punches_left[0] == State.QUAKE:
			_leap(hero)
		else:
			_throw_next()
		return
	_keep_his_distance(absf(gap))
	var wanted := State.IDLE if velocity.x == 0.0 else State.WALK
	if state != wanted:
		_enter(wanted)


## In and out on his toes, and a step back after his own punches.
func _keep_his_distance(gap: float) -> void:
	velocity.x = 0.0
	if not on_street:
		velocity.x = WALK * facing
		return
	var wanted := STAND_OFF + SWAY * sin(TAU * _beat / SWAY_TICKS)
	if attack_delay > SHORT_WAIT / 2:
		wanted += STEP_OUT
	if gap > wanted + 2.0:
		velocity.x = WALK * facing
	elif gap < wanted - 4.0:
		velocity.x = -RETREAT * facing


func _tick_own_state() -> void:
	match state:
		State.SLIP:
			if _state_tick >= SLIP_TICKS and absf(_hero_x - position.x) > COUNTER_RANGE:
				_recover()
			elif _state_tick >= SLIP_TICKS:
				_punches_left = [State.COUNTER]
				_throw_next()
		State.SWAT:
			if _state_tick >= SWAT_TICKS:
				_punches_left = [State.COUNTER]
				_throw_next()
		State.LEAP:
			if _state_tick > 2 and on_ground():
				velocity = Vector2.ZERO
				_throw_next()
		State.QUAKE:
			_tick_quake()
		State.HOP:
			velocity.x = -HOP_SPEED * facing * (1.0 - float(_state_tick) / HOP_TICKS)
			if _state_tick >= HOP_TICKS:
				_recover()
		State.TAUNT:
			if _state_tick >= TAUNT_TICKS:
				_enter(State.IDLE)
		_:
			if PUNCHES.has(state):
				_tick_punch()


func _tick_quake() -> void:
	var tick := _state_tick - _quake_warning()
	if tick < 0:
		facing = 1 if _hero_x > position.x else -1
	elif tick == QUAKE_FALL:
		is_open = true
		struck_ground.emit(position, facing)
		opened_up.emit()
	elif tick == QUAKE_FALL + OPEN_TICKS:
		is_open = false
	elif tick >= QUAKE_FALL + OPEN_TICKS + QUAKE_RETURN:
		_recover()


func _tick_punch() -> void:
	var punch := PUNCHES[state]
	var tick := _state_tick - _windup_ticks()
	if tick == 0:
		velocity.x = punch.leap * facing
	elif tick > 0 and absf(_hero_x - position.x) < CLOSEST:
		velocity.x = 0.0
	if tick >= punch.strike + punch.follow:
		if _punches_left:
			_throw_next()
		else:
			_recover()


func _throw_next() -> void:
	_has_struck = false
	velocity.x = 0.0
	_enter(_punches_left.pop_front())
	if state == State.QUAKE:
		quake_warned.emit()


func _hop_back(hero: Hero) -> void:
	_combo = 0
	_is_staggered = false
	if _wants_to_quake:
		_leap(hero)
		return
	facing = 1 if hero.position.x > position.x else -1
	_enter(State.HOP)


func _leap(hero: Hero) -> void:
	_combo = 0
	_is_staggered = false
	_wants_to_quake = false
	_punches_left = [State.QUAKE]
	var side := 1.0 if hero.position.x < (walls.x + walls.y) / 2.0 else -1.0
	var target := clampf(hero.position.x + LEAP_TO * side, walls.x, walls.y)
	facing = 1 if hero.position.x > position.x else -1
	velocity = Vector2((target - position.x) * GRAVITY / (2.0 * LEAP_SPEED), -LEAP_SPEED)
	_enter(State.LEAP)


func _recover() -> void:
	is_open = false
	_is_staggered = false
	attack_delay = SHORT_WAIT if _has_second_wind() else WAIT
	_enter(State.IDLE)


## A hit without a name, like the boxing gloves hitting back, is not a move the
## player picks, so there is nothing to learn.
func _remember(name: String) -> void:
	if name.is_empty():
		return
	var knew := known_moves()
	_memory.append(name)
	while _memory.size() > (LONG_MEMORY if _has_second_wind() else MEMORY):
		_memory.pop_front()
	var knows := known_moves()
	if knows.any(func(move: String) -> bool: return move not in knew):
		_wants_to_taunt = true
	learned.emit(knows)


func _forget() -> void:
	_memory.clear()
	_wants_to_taunt = false
	learned.emit(known_moves())


func _go_down(away: int) -> void:
	is_open = false
	facing = -away
	velocity = Vector2(1.6 * away, 0)
	_forget()
	_enter(State.DYING)
	went_down.emit()


func _has_second_wind() -> bool:
	return health <= full_health * SECOND_WIND


func _quake_warning() -> int:
	return roundi(QUAKE_WARNING * HASTE) if _has_second_wind() else QUAKE_WARNING


func _windup_ticks() -> int:
	var punch := PUNCHES[state]
	return roundi(punch.windup * HASTE) if _has_second_wind() and state != State.COUNTER else punch.windup


func _death() -> Array[Cel]:
	return _falling


func _show() -> void:
	match state:
		State.IDLE:
			show_cel(Cel.at(_bounce, _beat, true))
		State.WALK:
			# His feet follow the ground he covers, backward too.
			show_cel(_step[posmod(floori(_stride / 1.9), _step.size())])
		State.STUNNED:
			show_cel(Cel.at(_reel, 0) if _flinch_left > 5 else Cel.at(_reel, _state_tick))
		State.DEAD:
			modulate.a = clampf(2.0 - 2.0 * _state_tick / DEAD_TICKS, 0.0, 1.0)
			show_cel(_falling[-1])
		_:
			super()


func _show_own_state() -> void:
	match state:
		State.SLIP:
			show_cel(Cel.at(_slip, _state_tick))
		State.SWAT:
			show_cel(Cel.at(_swat, _state_tick))
		State.HOP:
			show_cel(_step[posmod(-_state_tick / 3, _step.size())])
		State.LEAP:
			show_cel(_drawing(QUAKE_ROW, 1 if velocity.y < 0.0 else 3))
		State.TAUNT:
			show_cel(Cel.at(_taunt, _state_tick, true))
		State.QUAKE:
			show_cel(_quake_cel())
		_:
			show_cel(_punch_cel())


## Six drawings of warning, three of the blow, five back to his stance.
func _punch_cel() -> Cel:
	var punch := PUNCHES[state]
	var windup := _windup_ticks()
	var tick := _state_tick - windup
	if tick < 0:
		return _drawing(punch.row, _state_tick * PUNCH_WARNINGS / windup)
	if tick < punch.strike + punch.follow / 3:
		return _drawing(punch.row, PUNCH_WARNINGS + mini(tick, PUNCH_BLOWS - 1))
	tick -= punch.strike + punch.follow / 3
	var left := maxi(punch.follow - punch.follow / 3, 1)
	return _drawing(punch.row, PUNCH_WARNINGS + PUNCH_BLOWS + mini(tick * PUNCH_RETURNS / left, PUNCH_RETURNS - 1))


## Up over his head, down, tugging at the stuck fist, and back.
func _quake_cel() -> Cel:
	var warning := _quake_warning()
	var tick := _state_tick - warning
	if tick < 0:
		return _drawing(QUAKE_ROW, mini(_state_tick * 9 / warning, 7))
	if tick < QUAKE_FALL:
		return _drawing(QUAKE_ROW, 8 + tick * 3 / QUAKE_FALL)
	tick -= QUAKE_FALL
	if tick < OPEN_TICKS:
		return _drawing(QUAKE_ROW, 10 if tick < 18 or _flinch_left > 4 else 11 + tick / 5 % 4)
	return _drawing(QUAKE_ROW, mini(15 + (tick - OPEN_TICKS) / 4, 18))


static func _row(row: int, count: int, ticks := 1) -> Array[Cel]:
	var cels: Array[Cel] = []
	for column in count:
		cels.append(_drawing(row, column, ticks))
	return cels


static func _drawing(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(SHEET_OF_HIS, row, column, ticks)
	cel.size = CEL_SIZE
	cel.middle = CEL_MIDDLE
	return cel
