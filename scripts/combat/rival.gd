class_name Rival
extends Zombie
## The boss of the Old Gym: the hero's old boxing rival,
## with one arm grown huge. He learns the moves
## the hero uses. A move he has seen twice lately he slips, and then counters.
## A parried counter leaves him wide open and makes him forget everything.

## What he can read now, as the names of the moves.
signal learned(moves: Array[String])
signal slipped(at: Vector2)
signal opened_up
signal went_down

const SHEET_OF_HIS: Texture2D = preload("res://assets/gym/rival.png")
const CEL_SIZE := 96
const CEL_MIDDLE := 42
const TALL := 44.0
const HALF_WIDTH := 8.0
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
const OPEN_TICKS := 110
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
	[State.JAB, State.CROSS], [State.BODY_BLOW], [State.JAB, State.JAB, State.UPPERCUT], [State.JAB, State.BODY_BLOW], [State.UPPERCUT]]

static var _bounce: Array[Cel] = [_drawing(0, 0, 8), _drawing(0, 1, 7), _drawing(0, 2, 8), _drawing(0, 3, 7)]
static var _shuffle: Array[Cel] = [_drawing(1, 0, 6), _drawing(1, 1, 6), _drawing(1, 2, 6), _drawing(1, 3, 6)]
static var _slip: Array[Cel] = [_drawing(2, 0, 2), _drawing(2, 1, 8), _drawing(2, 2, 4), _drawing(2, 3)]
static var _hop: Array[Cel] = [_drawing(2, 2, 3), _drawing(2, 1)]
static var _reel: Array[Cel] = [_drawing(7, 0, 4), _drawing(7, 1, 9), _drawing(7, 2)]
static var _dizzy: Array[Cel] = [_drawing(7, 2, 10), _drawing(7, 3, 9), _drawing(7, 4, 10), _drawing(7, 5, 9)]
static var _falling: Array[Cel] = [_drawing(8, 0, 12), _drawing(8, 1, 14), _drawing(8, 2, 9), _drawing(8, 3, 30)]
static var _taunt: Array[Cel] = [_drawing(9, 1, 4), _drawing(9, 0, 4)]

var is_open := false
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


func _init() -> void:
	super()
	health = RIVAL_HEALTH
	full_health = RIVAL_HEALTH
	is_heavy = true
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
	return not is_open and is_alive() and (hit.kills or _memory.count(hit.title) >= KNOWN_AFTER)


func slip(hero: Hero) -> void:
	facing = 1 if hero.position.x > position.x else -1
	velocity = Vector2.ZERO
	_combo = 0
	_punches_left = []
	_enter(State.SLIP)
	slipped.emit(position + Vector2(0, -42))


func can_be_hit() -> bool:
	return in_view and is_alive() and state not in [State.SLIP, State.HOP] and not (state == State.COUNTER and _state_tick < PUNCHES[State.COUNTER].windup)


func can_start_glowing() -> bool:
	return false


func is_attacking() -> bool:
	return PUNCHES.has(state) or state == State.SLIP


func is_standing() -> bool:
	return is_alive()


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


## Knocking a normal punch aside only makes him stagger. Knocking the counter
## aside is the big chance.
func get_parried(away: int) -> void:
	var was_counter := state == State.COUNTER
	super(away)
	_punches_left = []
	_combo = 0
	_stun_left = OPEN_TICKS if was_counter else STAGGER
	if was_counter:
		is_open = true
		_forget()
		opened_up.emit()


func damage_from(hit: Hit, damage: int) -> int:
	return ceili(full_health * KILLING_SHARE) if hit.kills else damage


func take_hit(hit: Hit, damage: int, away: int) -> void:
	health = maxi(health - damage, 0)
	hitstop = hit.hitstop
	_combo_left = COMBO_TICKS
	_flinch_left = 8
	flash(Color(2.5, 2.3, 2.1))
	if not is_open:
		_remember(hit.title)
	if not is_alive():
		_go_down(away)
		return
	if is_open:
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
	if on_street and may_attack and attack_delay == 0 and absf(gap) <= STAND_OFF + 8.0:
		_punches_left = PLAN[_plan_step].duplicate()
		_plan_step = (_plan_step + 1) % PLAN.size()
		_throw_next()
		return
	velocity.x = 0.0
	if not on_street or absf(gap) > STAND_OFF:
		velocity.x = WALK * facing
	var wanted := State.IDLE if velocity.x == 0.0 else State.WALK
	if state != wanted:
		_enter(wanted)


func _tick_own_state() -> void:
	match state:
		State.SLIP:
			if _state_tick >= SLIP_TICKS and absf(_hero_x - position.x) > COUNTER_RANGE:
				_recover()
			elif _state_tick >= SLIP_TICKS:
				_punches_left = [State.COUNTER]
				_throw_next()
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


func _hop_back(hero: Hero) -> void:
	_combo = 0
	facing = 1 if hero.position.x > position.x else -1
	_enter(State.HOP)


func _recover() -> void:
	is_open = false
	attack_delay = SHORT_WAIT if _has_second_wind() else WAIT
	_enter(State.IDLE)


func _remember(name: String) -> void:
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


func _windup_ticks() -> int:
	var punch := PUNCHES[state]
	return roundi(punch.windup * HASTE) if _has_second_wind() and state != State.COUNTER else punch.windup


func _death() -> Array[Cel]:
	return _falling


func _show() -> void:
	match state:
		State.IDLE:
			show_cel(Cel.at(_bounce, _state_tick, true))
		State.WALK:
			show_cel(Cel.at(_shuffle, _state_tick, true))
		State.STUNNED:
			var reeling := Cel.length_of(_reel)
			if is_open and _state_tick >= reeling:
				show_cel(Cel.at(_reel, 0) if _flinch_left > 0 else Cel.at(_dizzy, _state_tick - reeling, true))
			else:
				show_cel(Cel.at(_reel, _state_tick))
		State.DEAD:
			modulate.a = clampf(2.0 - 2.0 * _state_tick / DEAD_TICKS, 0.0, 1.0)
			show_cel(_falling[-1])
		_:
			super()


func _show_own_state() -> void:
	match state:
		State.SLIP:
			show_cel(Cel.at(_slip, _state_tick))
		State.HOP:
			show_cel(Cel.at(_hop, _state_tick))
		State.TAUNT:
			show_cel(Cel.at(_taunt, _state_tick, true))
		_:
			show_cel(_punch_cel())


func _punch_cel() -> Cel:
	var punch := PUNCHES[state]
	var windup := _windup_ticks()
	if _state_tick < windup:
		return _drawing(punch.row, 0 if _state_tick < windup / 3 else 1)
	var tick := _state_tick - windup
	# The jab and the body blow have one drawing fewer.
	var is_short := state in [State.JAB, State.BODY_BLOW]
	if tick < punch.strike + punch.follow / 2:
		return _drawing(punch.row, 2 if is_short or tick < 2 else 3)
	return _drawing(punch.row, 3 if is_short else 4)


static func _drawing(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(SHEET_OF_HIS, row, column, ticks)
	cel.size = CEL_SIZE
	cel.middle = CEL_MIDDLE
	return cel
