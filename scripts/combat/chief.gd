class_name Chief
extends Zombie
## The boss: the hero's old fire chief. Hits don't stagger him, so he has to be
## parried. At half health he catches fire, gets faster and leaves flames behind.
## With a little over a quarter left he tears a hose off a hydrant and uses it as a whip.
## Beaten, he kneels until the hero ends it with a special kill of his own.

signal caught_fire
signal fell_to_his_knees
signal struck_ground(at: Vector2)
signal took_hose
signal punched
signal fire_dropped(x: float)

const CHIEF_HEALTH := 500
const CHIEF_HEIGHT := 44.0
const CHIEF_HALF_WIDTH := 9.0
## A hit that kills anyone else takes this share of his health, and only while
## he is stunned.
const KILLING_SHARE := 0.125
## What is left of his health when he changes.
const FIRE_SHARE := 0.5
const HOSE_SHARE := 0.28
## Big hits can't skip a part of the fight: this much is always left of it.
const SPARED_SHARE := 0.125
const NORMAL_SHEET: Texture2D = preload("res://assets/chief/chief.png")
const BURNING_SHEET: Texture2D = preload("res://assets/chief/chief_burning.png")
const HOSE_SHEET: Texture2D = preload("res://assets/chief/chief_hose.png")
const CEL_SIZE := 96
## The burning sheet has no drawings of him catching fire.
const IGNITE_ROW := 7

const CHIEF_WALK_SPEED := 0.65
const BURNING_WALK_SPEED := 1.05
## He swings once the hero is this close.
const SWING_RANGE := 40.0
const STAND_OFF := 24.0
const FIRST_WAIT := 50
const WAIT := 80
const BURNING_WAIT := 48
## On fire, his warnings are this much shorter.
const BURNING_HASTE := 0.75
const CHARGE_SPEED := 3.2
const BURNING_CHARGE_SPEED := 4.0
## Enough to cross the whole screen.
const CHARGE_TICKS := 100
## He backs away a little to get a run-up.
const RUN_UP_SPEED := 0.5
const SKID_TICKS := 38
const IGNITE_TICKS := 76
## A parry only makes him stagger.
const STAGGER := 34
## Running into the wall after a charge that missed is what really stuns him.
const WALL_STUN := 110
const WALL_BOUNCE := 2.6
## A combo goes on if the next hit lands within this many ticks.
const COMBO_TICKS := 40
const HIT_FREEZE := 4
const FLINCH_TICKS := 8
const GLOW_PULSE := 24
## Dimmer than other fighters' flash, because he is so big and is hit so often.
const HIT_FLASH := Color(1.7, 1.6, 1.5)
const FIRE_EVERY := 38.0
const CHOP_FIRES: Array[float] = [34.0, 62.0]

## The hose reaches much further than the axe.
const LASH_RANGE := 92.0
const HOSE_STAND_OFF := 58.0
const FETCH_SPEED := 1.7
## Where he stands to tear the hose off, left of the hydrant.
const BESIDE_HYDRANT := 22.0
const TAKING_TICKS := 152
const GRIPS_HOSE_AT := 12
const TORN_OFF_AT := 50
## Then he swings it over his head and cracks it on the street. That hurts nobody.
const HELD_HIGH_AT := 70
const CRACKS_AT := 112
## A little longer, to reach him from the end of the hose.
const LASH_STAGGER := 50
## A parry yanks the hose, and him with it.
const LASH_YANK := 4.2
const HOSE_COMES_AROUND := 3
const LASSO_TICKS := 46
const LASSO_THROW_TICKS := 8
const LASSO_MISS_TICKS := 34
## The hero always gets this long to break free.
const HAUL_TICKS := 50
const HAUL_SPEED := 1.3
const HAUL_TO := 24.0
const PUNCH_HITS_AT := 9
const PUNCH_TICKS := 34
const PUNCH_DAMAGE := 16
const PUNCH_FREEZE := 8
const ESCAPE_STUN := 45

const DAMAGE: Dictionary[State, int] = {State.CHOP: 14, State.SWING: 10, State.CHARGE: 12, State.HIGH_LASH: 12, State.LOW_LASH: 9}
## Where each attack hits, facing right. The swing is low enough to jump over.
const REACH: Dictionary[State, Rect2] = {
	State.CHOP: Rect2(4, -48, 40, 48),
	State.SWING: Rect2(-4, -16, 50, 16),
	State.CHARGE: Rect2(-6, -26, 24, 26),
	State.HIGH_LASH: Rect2(0, -70, 104, 70),
	State.LOW_LASH: Rect2(0, -14, 104, 14),
	State.LASSO: Rect2(0, -30, 104, 18),
}
## He repeats these in order, so the player can learn them.
const PLAN: Array[State] = [State.CHOP, State.SWING, State.CHARGE_WINDUP, State.SWING, State.CHOP, State.CHARGE_WINDUP]
const HOSE_PLAN: Array[State] = [State.LOW_LASH, State.HIGH_LASH, State.LASSO, State.HIGH_LASH, State.LOW_LASH, State.LASSO]

## Where the hose leaves his hands, for each row and column of its sheet.
const HOSE_HANDS: Dictionary[int, Array] = {
	0: [Vector2(8, -21), Vector2(8, -21), Vector2(8, -20), Vector2(8, -21)],
	1: [Vector2(6, -20), Vector2(7, -19), Vector2(9, -21), Vector2(11, -20), Vector2(10, -19), Vector2(8, -21)],
	2: [Vector2(1, -25), Vector2(-19, -33), Vector2(-20, -52), Vector2(10, -56), Vector2(28, -34), Vector2(25, -21), Vector2(16, -20), Vector2(10, -21)],
	3: [Vector2(-6, -18), Vector2(-20, -18), Vector2(-23, -19), Vector2(-1, -11), Vector2(25, -17), Vector2(27, -29), Vector2(17, -23), Vector2(10, -21)],
	4: [Vector2(-5, -54), Vector2(-11, -57), Vector2(-16, -54), Vector2(-10, -52), Vector2(10, -56), Vector2(28, -39), Vector2(16, -26), Vector2(19, -31), Vector2(24, -28), Vector2(17, -24), Vector2(20, -30), Vector2(13, -19), Vector2(13, -18), Vector2(14, -22), Vector2(9, -21)],
	5: [Vector2(-20, -52), Vector2(-22, -39), Vector2(-11, -15), Vector2(-8, -15), Vector2(-13, -15)],
	6: [Vector2(-1, -28), Vector2(4, -24)],
	7: [Vector2(16, -17), Vector2(19, -15), Vector2(14, -21), Vector2(11, -23), Vector2(3, -42), Vector2(-19, -50)],
	8: [Vector2(10, -15), Vector2(10, -14)],
	9: [Vector2(2, -6), Vector2(14, -4), Vector2(-7, -1), Vector2(-11, -2), Vector2(-11, -2)],
}

static var _standing: Array[Cel] = [_chief(0, 0, 14), _chief(0, 1, 12), _chief(0, 2, 14), _chief(0, 3, 12)]
static var _stride: Array[Cel] = [
	_chief(1, 0, 9), _chief(1, 1, 9), _chief(1, 2, 9), _chief(1, 3, 10), _chief(1, 4, 9), _chief(1, 5, 9)]
static var _windups: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 0, 10), _chief(2, 1, 12), _chief(2, 2, 20)],
	State.SWING: [_chief(3, 0, 10), _chief(3, 1, 12), _chief(3, 2, 16)],
	State.CHARGE_WINDUP: [_chief(4, 0, 12), _chief(4, 1, 10), _chief(4, 2, 12), _chief(4, 1, 6), _chief(4, 2, 8)],
	State.HIGH_LASH: [_chief(2, 0, 12), _chief(2, 1, 14), _chief(2, 2, 20)],
	State.LOW_LASH: [_chief(3, 0, 12), _chief(3, 1, 14), _chief(3, 2, 18)],
}
static var _strikes: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 3, 3), _chief(2, 4, 4)],
	State.SWING: [_chief(3, 3, 4), _chief(3, 4, 4), _chief(3, 5, 4)],
	State.HIGH_LASH: [_chief(2, 3, 3), _chief(2, 4, 5)],
	State.LOW_LASH: [_chief(3, 3, 3), _chief(3, 4, 3), _chief(3, 5, 4)],
}
static var _followthroughs: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 5, 20), _chief(2, 6, 9), _chief(2, 7, 9)],
	State.SWING: [_chief(3, 6, 12), _chief(3, 7, 12)],
	State.HIGH_LASH: [_chief(2, 5, 14), _chief(2, 6, 9), _chief(2, 7, 9)],
	State.LOW_LASH: [_chief(3, 6, 12), _chief(3, 7, 12)],
}
static var _charging: Array[Cel] = [_chief(4, 3, 5), _chief(4, 4, 5), _chief(4, 5, 5), _chief(4, 6, 5)]
static var _skidding: Array[Cel] = [_chief(4, 7, 14), _chief(4, 8)]
static var _dizzy: Array[Cel] = [_chief(5, 2, 9), _chief(5, 3, 9), _chief(5, 4, 9)]
static var _reeling: Array[Cel] = [_chief(5, 0, 6), _chief(5, 1, 8)]
static var _flinching: Array[Cel] = [_chief(6, 0, 4), _chief(6, 1)]
static var _igniting: Array[Cel] = [
	_chief(7, 0, 10), _chief(7, 1, 10), _chief(7, 2, 12), _chief(7, 3, 12), _chief(7, 4, 14), _chief(7, 5, 18)]
static var _kneeling: Array[Cel] = [_chief(8, 0, 20), _chief(8, 1, 20)]
static var _taking: Array[Cel] = [
	_with_hose(7, 0, 12), _with_hose(7, 1, 12), _with_hose(7, 2, 22), _with_hose(7, 3, 10), _with_hose(7, 4, 14), _with_hose(7, 5, 42),
	_with_hose(2, 3, 3), _with_hose(2, 4, 5), _with_hose(2, 5, 14), _with_hose(2, 6, 9), _with_hose(2, 7, 9)]
static var _spinning: Array[Cel] = [_with_hose(4, 0, 5), _with_hose(4, 1, 5), _with_hose(4, 2, 5), _with_hose(4, 3, 5)]
static var _throwing: Array[Cel] = [_with_hose(4, 4, 4), _with_hose(4, 5)]
static var _hauling: Array[Cel] = [_with_hose(4, 6, 8), _with_hose(4, 7, 8), _with_hose(4, 8, 8), _with_hose(4, 9, 8)]
static var _punching: Array[Cel] = [
	_with_hose(4, 10, PUNCH_HITS_AT), _with_hose(4, 11, 5), _with_hose(4, 12, 6), _with_hose(4, 13, 7), _with_hose(4, 14, 7)]

## Shapes of the hose, from his fist to the nozzle.
## Hooked on the hydrant, before he tears it off.
static var _hose_hooked: Array[Vector2] = [Vector2(16, -17), Vector2(20, -14), Vector2(24, -12), Vector2(28, -13), Vector2(32, -15)]
static var _hose_rest: Array[Vector2] = [Vector2(10, -20), Vector2(16, -7), Vector2(4, -2), Vector2(-16, -3), Vector2(-34, -3)]
static var _hose_high_back: Array[Vector2] = [Vector2(-6, -46), Vector2(-20, -62), Vector2(-44, -60), Vector2(-60, -42), Vector2(-68, -22)]
static var _hose_high_up: Array[Vector2] = [Vector2(8, -46), Vector2(20, -72), Vector2(48, -82), Vector2(78, -72), Vector2(94, -50)]
static var _hose_high_out: Array[Vector2] = [Vector2(16, -26), Vector2(40, -31), Vector2(64, -24), Vector2(84, -12), Vector2(98, -4)]
static var _hose_low_back: Array[Vector2] = [Vector2(-10, -18), Vector2(-28, -16), Vector2(-48, -7), Vector2(-66, -4), Vector2(-80, -8)]
static var _hose_low_middle: Array[Vector2] = [Vector2(8, -14), Vector2(20, -4), Vector2(34, -10), Vector2(48, -4), Vector2(58, -8)]
static var _hose_low_out: Array[Vector2] = [Vector2(18, -13), Vector2(38, -5), Vector2(58, -9), Vector2(78, -4), Vector2(98, -5)]
static var _hose_thrown: Array[Vector2] = [Vector2(16, -30), Vector2(38, -26), Vector2(58, -25), Vector2(78, -22), Vector2(98, -20)]

var is_burning := false
var has_hose := false
## Where the hydrant with the hose stands. Without one he has the hose with him.
var hydrant_x := NAN
## The hero, while the hose holds him.
var _prey: Hero
var _hose := Hose.new()
var _plan_step := 0
var _has_struck := false
## Ran into a wall, so he sees stars. A stagger is shorter and not an opening.
var _sees_stars := false
var _combo_left := 0
var _flinch_left := 0
var _last_fire_x := 0.0
var _charge_x := 0.0


func _init() -> void:
	super()
	health = CHIEF_HEALTH
	full_health = CHIEF_HEALTH
	half_width = CHIEF_HALF_WIDTH
	standing_height = CHIEF_HEIGHT
	is_heavy = true
	attack_delay = FIRST_WAIT
	_shadow.scale.x = 1.7
	add_child(_hose)


func is_stunned() -> bool:
	return state == State.STUNNED and _sees_stars


func is_beaten() -> bool:
	return state == State.KNEELING or not is_alive()


func can_be_hit() -> bool:
	return in_view and state not in [State.IGNITING, State.FETCHING_HOSE, State.TAKING_HOSE, State.KNEELING, State.SPECIAL_KILL, State.DEAD]


## Only the end of the fight makes him glow, not a combo.
func can_start_glowing() -> bool:
	return false


func is_open_to_special_kill() -> bool:
	return state == State.KNEELING


func is_attacking() -> bool:
	return state in [State.CHOP, State.SWING, State.CHARGE_WINDUP, State.CHARGE, State.HIGH_LASH, State.LOW_LASH, State.LASSO, State.HAULING, State.PUNCH]


func is_standing() -> bool:
	return state not in [State.CHARGE, State.FETCHING_HOSE, State.SPECIAL_KILL, State.DEAD]


## He doesn't stagger, but quick hits still count as one combo.
func is_reeling() -> bool:
	return _combo_left > 0


func is_striking() -> bool:
	if _has_struck or hitstop > 0:
		return false
	if state == State.CHARGE:
		return true
	if state == State.LASSO:
		return _state_tick >= LASSO_TICKS and _state_tick < LASSO_TICKS + LASSO_THROW_TICKS
	var tick := _state_tick - _windup_ticks()
	# The hose hits once it has come around from behind him.
	var first := HOSE_COMES_AROUND if state in [State.HIGH_LASH, State.LOW_LASH] else 0
	return _strikes.has(state) and tick >= first and tick < Cel.length_of(_cels(_strikes))


func strike_box() -> Rect2:
	var box: Rect2 = REACH[state]
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func strike_damage() -> int:
	return DAMAGE[state]


## The thrown hose catches him instead of hurting him.
func strike(hero: Hero, freeze: int) -> bool:
	if state != State.LASSO:
		return super(hero, freeze)
	if not hero.get_grabbed(self):
		return false
	_prey = hero
	_enter(State.HAULING)
	return true


## He broke free of the hose.
func shake_off(_away: int) -> void:
	_prey = null
	hitstop = 0
	_stun_left = ESCAPE_STUN
	_sees_stars = false
	_enter(State.STUNNED)


func release() -> void:
	_prey = null
	if state in [State.HAULING, State.PUNCH]:
		_recover()


## The attack goes on, but it can't hit twice.
func on_strike_landed(freeze: int) -> void:
	hitstop = freeze
	_has_struck = true


## Time for a few hits, not for the big ones.
func get_parried(away: int) -> void:
	super(away)
	_sees_stars = false
	_stun_left = LASH_STAGGER if has_hose else STAGGER
	if has_hose:
		velocity.x = -LASH_YANK * away


func damage_from(hit: Hit, damage: int) -> int:
	if not hit.kills:
		return damage
	return ceili(full_health * KILLING_SHARE) if is_stunned() or hit.is_knockout else 0


## No hit pushes, launches or stops him. The last one brings him to his knees,
## but never before he has the hose.
func take_hit(hit: Hit, damage: int, _away: int) -> void:
	health = maxi(health - damage, _least_health())
	hitstop = hit.hitstop if is_stunned() else mini(hit.hitstop, HIT_FREEZE)
	_combo_left = COMBO_TICKS
	_flinch_left = FLINCH_TICKS
	flash(HIT_FLASH)
	if health == 1 and state != State.KNEELING:
		_kneel()


func _least_health() -> int:
	if has_hose:
		return 1
	return roundi(full_health * ((HOSE_SHARE if is_burning else FIRE_SHARE) - SPARED_SHARE))


## He strikes back at once when the hero keeps repeating himself.
func shrug_off(_hero: Hero, strikes_back: bool) -> void:
	hitstop = SHRUG_FREEZE
	flash(SHRUG_FLASH)
	if strikes_back and state in [State.IDLE, State.WALK]:
		_begin_attack(State.LOW_LASH if has_hose else State.CHOP)


## The axe sticks in him like in any zombie, but doesn't hold him still.
func get_stuck() -> void:
	pass


func come_loose() -> void:
	pass


func tick(hero: Hero, may_attack: bool, in_front: bool) -> void:
	if hitstop == 0:
		_combo_left = maxi(_combo_left - 1, 0)
		_flinch_left = maxi(_flinch_left - 1, 0)
	super(hero, may_attack, in_front)
	_hose.visible = state not in [State.KNEELING, State.SPECIAL_KILL, State.DEAD]
	_hose.has_nozzle = has_hose or _state_tick >= TORN_OFF_AT
	_hose.scale.x = facing
	_hose.tick()
	if _hose.visible and (has_hose or state == State.TAKING_HOSE and _state_tick >= GRIPS_HOSE_AT):
		var shape := _hose_shape()
		if HOSE_HANDS.has(_cel.row):
			shape[0] = HOSE_HANDS[_cel.row][_cel.column]
		_hose.bend(shape)


## Beaten, he glows until the hero comes, however long that takes.
func _tick_glow() -> void:
	if state == State.KNEELING:
		_glow_left = GLOW_TICKS - _state_tick % GLOW_PULSE
	super()


func _hunt(hero: Hero, may_attack: bool, _in_front: bool) -> void:
	if is_burning and health <= full_health * HOSE_SHARE:
		_enter(State.FETCHING_HOSE)
		return
	if not is_burning and not has_hose and health <= full_health * FIRE_SHARE:
		velocity.x = 0.0
		is_burning = true
		_enter(State.IGNITING)
		caught_fire.emit()
		return
	var gap := hero.position.x - position.x
	if gap != 0.0:
		facing = 1 if gap > 0.0 else -1
	var plan := HOSE_PLAN if has_hose else PLAN
	var next := plan[_plan_step]
	var in_range := next == State.CHARGE_WINDUP or absf(gap) <= (LASH_RANGE if has_hose else SWING_RANGE)
	if on_street and may_attack and attack_delay == 0 and in_range:
		_plan_step = (_plan_step + 1) % plan.size()
		_begin_attack(next)
		return
	velocity.x = 0.0
	if not on_street or absf(gap) > (HOSE_STAND_OFF if has_hose else STAND_OFF):
		velocity.x = (BURNING_WALK_SPEED if _is_furious() else CHIEF_WALK_SPEED) * facing
	var wanted := State.IDLE if velocity.x == 0.0 else State.WALK
	if state != wanted:
		_enter(wanted)


func _tick_own_state() -> void:
	match state:
		State.CHOP, State.SWING, State.HIGH_LASH, State.LOW_LASH:
			var struck_for := _state_tick - _windup_ticks()
			if state == State.CHOP and struck_for == Cel.length_of(_cels(_strikes)):
				_hit_the_ground()
			elif state == State.HIGH_LASH and struck_for == Cel.length_of(_cels(_strikes)):
				_splash()
			if struck_for >= Cel.length_of(_cels(_strikes)) + Cel.length_of(_cels(_followthroughs)):
				_recover()
		State.CHARGE_WINDUP:
			velocity.x = -RUN_UP_SPEED * facing
			if _state_tick >= _windup_ticks():
				_last_fire_x = position.x
				_enter(State.CHARGE)
		State.CHARGE:
			_charge()
		State.SKID:
			if _state_tick >= SKID_TICKS:
				_recover()
		State.IGNITING:
			if _state_tick >= IGNITE_TICKS:
				_recover()
		State.FETCHING_HOSE:
			_fetch_hose()
		State.TAKING_HOSE:
			if _state_tick == TORN_OFF_AT:
				took_hose.emit()
				_hose.splash(Vector2(BESIDE_HYDRANT, 0))
			elif _state_tick == CRACKS_AT + 8:
				_splash()
			if _state_tick >= TAKING_TICKS:
				is_burning = false
				has_hose = true
				_plan_step = 0
				_recover()
		State.LASSO:
			if _state_tick >= LASSO_TICKS + LASSO_THROW_TICKS + LASSO_MISS_TICKS:
				_recover()
		State.HAULING:
			var near := position.x + HAUL_TO * facing
			_prey.position.x = move_toward(_prey.position.x, near, HAUL_SPEED)
			if _state_tick >= HAUL_TICKS and _prey.position.x == near:
				_enter(State.PUNCH)
		State.PUNCH:
			if _state_tick == PUNCH_HITS_AT:
				_punch()
			if _state_tick >= PUNCH_TICKS:
				_recover()


## Nothing hurts him on the way to the hydrant.
func _fetch_hose() -> void:
	var gap := 0.0 if is_nan(hydrant_x) else hydrant_x - BESIDE_HYDRANT - position.x
	if absf(gap) <= FETCH_SPEED:
		velocity.x = 0.0
		facing = 1
		_enter(State.TAKING_HOSE)
		_hose.splash(Vector2(BESIDE_HYDRANT / 2.0, 0))
		return
	facing = 1 if gap > 0.0 else -1
	velocity.x = FETCH_SPEED * facing


func _punch() -> void:
	var hero := _prey
	_prey = null
	hero.let_go()
	hero.take_hit(PUNCH_DAMAGE, facing, PUNCH_FREEZE)
	hitstop = PUNCH_FREEZE
	punched.emit()


func _splash() -> void:
	var tip := _hose_high_out[-1]
	_hose.splash(Vector2(tip.x, 0))
	struck_ground.emit(position + Vector2(tip.x * facing, 0))


func _charge() -> void:
	var speed := BURNING_CHARGE_SPEED if is_burning else CHARGE_SPEED
	# The Arena holds him inside the walls, so standing still means he hit one.
	var hit_a_wall := _state_tick > 2 and absf(position.x - _charge_x) < 1.0
	_charge_x = position.x
	velocity.x = speed * facing
	if is_burning and absf(position.x - _last_fire_x) >= FIRE_EVERY:
		_last_fire_x = position.x
		fire_dropped.emit(position.x)
	if hit_a_wall and not _has_struck:
		_hit_the_wall()
	elif hit_a_wall or _state_tick >= CHARGE_TICKS:
		_enter(State.SKID)


## He bounces off, back into view.
func _hit_the_wall() -> void:
	velocity.x = -WALL_BOUNCE * facing
	hitstop = HIT_FREEZE
	_sees_stars = true
	_stun_left = WALL_STUN
	_enter(State.STUNNED)
	struck_ground.emit(position + Vector2(10 * facing, -24))


func _hit_the_ground() -> void:
	struck_ground.emit(position + Vector2(CHOP_FIRES[0] * facing, 0))
	if is_burning:
		for distance in CHOP_FIRES:
			fire_dropped.emit(position.x + distance * facing)


func _kneel() -> void:
	velocity = Vector2.ZERO
	_glow_left = GLOW_TICKS
	_enter(State.KNEELING)
	fell_to_his_knees.emit()


func _begin_attack(windup: State) -> void:
	velocity.x = 0.0
	_has_struck = false
	_enter(windup)


func _recover() -> void:
	attack_delay = BURNING_WAIT if _is_furious() else WAIT
	_enter(State.IDLE)


func _windup_ticks() -> int:
	if not _windups.has(state):
		return 0
	var length := Cel.length_of(_cels(_windups))
	return roundi(length * BURNING_HASTE) if _is_furious() else length


## The water puts his fire out, but he stays fast.
func _is_furious() -> bool:
	return is_burning or has_hose


func _cels(from: Dictionary[State, Array]) -> Array[Cel]:
	var cels: Array[Cel] = []
	cels.assign(from[state])
	return cels


func _hose_shape() -> Array[Vector2]:
	var struck_for := _state_tick - _windup_ticks()
	match state:
		State.HIGH_LASH:
			if struck_for < 0:
				return Hose.between(_hose_rest, _hose_high_back, _state_tick / 20.0)
			if struck_for <= HOSE_COMES_AROUND:
				return Hose.between(_hose_high_back, _hose_high_up, float(struck_for) / HOSE_COMES_AROUND)
			if struck_for <= 20:
				return Hose.between(_hose_high_up, _hose_high_out, (struck_for - HOSE_COMES_AROUND) / 4.0)
			return Hose.between(_hose_high_out, _hose_rest, (struck_for - 20) / 18.0)
		State.LOW_LASH:
			if struck_for < 0:
				return Hose.between(_hose_rest, _hose_low_back, _state_tick / 20.0)
			if struck_for <= HOSE_COMES_AROUND:
				return Hose.between(_hose_low_back, _hose_low_middle, float(struck_for) / HOSE_COMES_AROUND)
			if struck_for <= 16:
				return Hose.between(_hose_low_middle, _hose_low_out, (struck_for - HOSE_COMES_AROUND) / 4.0)
			return Hose.between(_hose_low_out, _hose_rest, (struck_for - 16) / 16.0)
		State.LASSO:
			var thrown_for := _state_tick - LASSO_TICKS
			if thrown_for < 0:
				return Hose.between(_hose_rest, _hose_spinning(), _state_tick / 10.0)
			if thrown_for <= 16:
				return Hose.between(_hose_spinning(LASSO_TICKS), _hose_thrown, thrown_for / 5.0)
			return Hose.between(_hose_thrown, _hose_rest, (thrown_for - 16) / 20.0)
		State.TAKING_HOSE:
			return _hose_taken()
		State.HAULING:
			return _hose_around(_prey)
		State.PUNCH:
			if _prey:
				return _hose_around(_prey)
	return _hose_rest.duplicate()


## Off the hydrant, up behind him, and down on the street.
func _hose_taken() -> Array[Vector2]:
	var tick := _state_tick
	if tick < TORN_OFF_AT:
		return _hose_hooked.duplicate()
	if tick < HELD_HIGH_AT:
		var share := float(tick - TORN_OFF_AT) / (HELD_HIGH_AT - TORN_OFF_AT)
		if share < 0.5:
			return Hose.between(_hose_hooked, _hose_high_up, share * 2.0)
		return Hose.between(_hose_high_up, _hose_high_back, share * 2.0 - 1.0)
	if tick < CRACKS_AT:
		# It sways while he holds it up.
		var shape := _hose_high_back.duplicate()
		for i in shape.size():
			shape[i].y += sin(tick * 0.2 + i) * i * 0.8
		return shape
	if tick < CRACKS_AT + 3:
		return Hose.between(_hose_high_back, _hose_high_up, (tick - CRACKS_AT) / 3.0)
	if tick < CRACKS_AT + 20:
		return Hose.between(_hose_high_up, _hose_high_out, (tick - CRACKS_AT - 3) / 4.0)
	return Hose.between(_hose_high_out, _hose_rest, (tick - CRACKS_AT - 20) / 18.0)


## Round and round over his head.
func _hose_spinning(tick := _state_tick) -> Array[Vector2]:
	var points: Array[Vector2] = [Vector2(4, -50)]
	for i in 4:
		var angle := tick * 0.42 - i * 1.1
		points.append(Vector2(4.0 + cos(angle) * (10.0 + i * 6.0), -62.0 + sin(angle) * (3.0 + i * 1.5)))
	return points


## Tight up to the hero, then twice around him.
func _hose_around(hero: Hero) -> Array[Vector2]:
	var at := absf(hero.position.x - position.x)
	return [
		Vector2(12, -24), Vector2(at - 8.0, -20), Vector2(at + 7.0, -18), Vector2(at - 7.0, -15),
		Vector2(at + 7.0, -13), Vector2(at - 7.0, -10), Vector2(at + 5.0, -9)]


func _show() -> void:
	if state in [State.IDLE, State.WALK] and _flinch_left > 0:
		show_cel(Cel.at(_flinching, FLINCH_TICKS - _flinch_left))
		return
	match state:
		State.IDLE:
			show_cel(Cel.at(_standing, _state_tick, true))
		State.WALK:
			# His feet must not slide, so faster steps when he is faster.
			var pace := BURNING_WALK_SPEED / CHIEF_WALK_SPEED if _is_furious() else 1.0
			show_cel(Cel.at(_stride, int(_state_tick * pace), true))
		State.STUNNED:
			var reeling_for := Cel.length_of(_reeling)
			show_cel(Cel.at(_reeling, _state_tick) if _state_tick < reeling_for or not _sees_stars else Cel.at(_dizzy, _state_tick - reeling_for, true))
		_:
			super()


func _show_own_state() -> void:
	match state:
		State.CHOP, State.SWING, State.CHARGE_WINDUP, State.HIGH_LASH, State.LOW_LASH:
			var windup := _windup_ticks()
			if _state_tick < windup:
				var windup_cels := _cels(_windups)
				show_cel(Cel.at(windup_cels, _state_tick * Cel.length_of(windup_cels) / windup))
			else:
				show_cel(Cel.at(_cels(_strikes) + _cels(_followthroughs), _state_tick - windup))
		State.CHARGE:
			show_cel(Cel.at(_charging, _state_tick, true))
		State.SKID:
			show_cel(Cel.at(_skidding, _state_tick))
		State.IGNITING:
			show_cel(Cel.at(_igniting, _state_tick))
		State.KNEELING:
			show_cel(Cel.at(_kneeling, _state_tick, true))
		State.FETCHING_HOSE:
			show_cel(Cel.at(_charging, _state_tick, true))
		State.TAKING_HOSE:
			show_cel(Cel.at(_taking, _state_tick))
		State.LASSO:
			show_cel(Cel.at(_spinning, _state_tick, true) if _state_tick < LASSO_TICKS else Cel.at(_throwing, _state_tick - LASSO_TICKS))
		State.HAULING:
			show_cel(Cel.at(_hauling, _state_tick, true))
		State.PUNCH:
			show_cel(Cel.at(_punching, _state_tick))


func _sheets_for(cel: Cel) -> Array[Texture2D]:
	if has_hose and cel.sheet == NORMAL_SHEET:
		return [HOSE_SHEET]
	return [BURNING_SHEET if is_burning and cel.sheet == NORMAL_SHEET and cel.row != IGNITE_ROW else cel.sheet]


static func _with_hose(row: int, column: int, ticks := 1) -> Cel:
	var cel := _chief(row, column, ticks)
	cel.sheet = HOSE_SHEET
	return cel


static func _chief(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(NORMAL_SHEET, row, column, ticks)
	cel.size = CEL_SIZE
	cel.middle = CEL_SIZE / 2
	return cel
