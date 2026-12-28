class_name Chief
extends Zombie
## The boss: the hero's old fire chief. Hits don't stagger him, so he has to be
## parried. At half health he catches fire, gets faster and leaves flames behind.
## Beaten, he kneels until the hero ends it with a special kill of his own.

signal caught_fire
signal fell_to_his_knees
signal struck_ground(at: Vector2)
signal fire_dropped(x: float)

const CHIEF_HEALTH := 440
const CHIEF_HEIGHT := 44.0
const CHIEF_HALF_WIDTH := 9.0
## A hit that kills anyone else takes this share of his health, and only while
## he is stunned.
const KILLING_SHARE := 0.125
const NORMAL_SHEET: Texture2D = preload("res://assets/chief/chief.png")
const BURNING_SHEET: Texture2D = preload("res://assets/chief/chief_burning.png")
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
const CHARGE_TICKS := 85
## He backs away a little to get a run-up.
const RUN_UP_SPEED := 0.5
const SKID_TICKS := 38
const IGNITE_TICKS := 76
const SWING_STUN := 60
const CHARGE_STUN := 150
## A combo goes on if the next hit lands within this many ticks.
const COMBO_TICKS := 40
const HIT_FREEZE := 4
const FLINCH_TICKS := 8
const GLOW_PULSE := 24
## Dimmer than other fighters' flash, because he is so big and is hit so often.
const HIT_FLASH := Color(1.7, 1.6, 1.5)
const FIRE_EVERY := 38.0
const CHOP_FIRES: Array[float] = [34.0, 62.0]

const DAMAGE: Dictionary[State, int] = {State.CHOP: 14, State.SWING: 10, State.CHARGE: 12}
## Where each attack hits, facing right. The swing is low enough to jump over.
const REACH: Dictionary[State, Rect2] = {
	State.CHOP: Rect2(4, -48, 40, 48),
	State.SWING: Rect2(-4, -16, 50, 16),
	State.CHARGE: Rect2(-6, -26, 24, 26),
}
## He repeats these in order, so the player can learn them.
const PLAN: Array[State] = [State.CHOP, State.SWING, State.CHARGE_WINDUP, State.SWING, State.CHOP, State.CHARGE_WINDUP]

static var _standing: Array[Cel] = [_chief(0, 0, 14), _chief(0, 1, 12), _chief(0, 2, 14), _chief(0, 3, 12)]
static var _stride: Array[Cel] = [
	_chief(1, 0, 10), _chief(1, 1, 9), _chief(1, 2, 9), _chief(1, 3, 10), _chief(1, 4, 9), _chief(1, 5, 9)]
static var _windups: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 0, 10), _chief(2, 1, 12), _chief(2, 2, 20)],
	State.SWING: [_chief(3, 0, 10), _chief(3, 1, 12), _chief(3, 2, 16)],
	State.CHARGE_WINDUP: [_chief(4, 0, 12), _chief(4, 1, 10), _chief(4, 2, 12), _chief(4, 1, 6), _chief(4, 2, 8)],
}
static var _strikes: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 3, 3), _chief(2, 4, 4)],
	State.SWING: [_chief(3, 3, 4), _chief(3, 4, 4), _chief(3, 5, 4)],
}
static var _followthroughs: Dictionary[State, Array] = {
	State.CHOP: [_chief(2, 5, 20), _chief(2, 6, 9), _chief(2, 7, 9)],
	State.SWING: [_chief(3, 6, 12), _chief(3, 7, 12)],
}
static var _charging: Array[Cel] = [_chief(4, 3, 5), _chief(4, 4, 5), _chief(4, 5, 5), _chief(4, 6, 5)]
static var _skidding: Array[Cel] = [_chief(4, 7, 14), _chief(4, 8)]
static var _dizzy: Array[Cel] = [_chief(5, 2, 9), _chief(5, 3, 9), _chief(5, 4, 9)]
static var _reeling: Array[Cel] = [_chief(5, 0, 6), _chief(5, 1, 8)]
static var _flinching: Array[Cel] = [_chief(6, 0, 4), _chief(6, 1)]
static var _igniting: Array[Cel] = [
	_chief(7, 0, 10), _chief(7, 1, 10), _chief(7, 2, 12), _chief(7, 3, 12), _chief(7, 4, 14), _chief(7, 5, 18)]
static var _kneeling: Array[Cel] = [_chief(8, 0, 20), _chief(8, 1, 20)]

var is_burning := false
var _plan_step := 0
var _has_struck := false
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


func is_stunned() -> bool:
	return state == State.STUNNED


func is_beaten() -> bool:
	return state == State.KNEELING or not is_alive()


func can_be_hit() -> bool:
	return in_view and state not in [State.IGNITING, State.KNEELING, State.SPECIAL_KILL, State.DEAD]


## Only the end of the fight makes him glow, not a combo.
func can_start_glowing() -> bool:
	return false


func is_open_to_special_kill() -> bool:
	return state == State.KNEELING


func is_attacking() -> bool:
	return state in [State.CHOP, State.SWING, State.CHARGE_WINDUP, State.CHARGE]


func is_standing() -> bool:
	return state not in [State.CHARGE, State.SPECIAL_KILL, State.DEAD]


## He doesn't stagger, but quick hits still count as one combo.
func is_reeling() -> bool:
	return _combo_left > 0


func is_striking() -> bool:
	if _has_struck or hitstop > 0:
		return false
	if state == State.CHARGE:
		return true
	var tick := _state_tick - _windup_ticks()
	return _strikes.has(state) and tick >= 0 and tick < Cel.length_of(_cels(_strikes))


func strike_box() -> Rect2:
	var box: Rect2 = REACH[state]
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func strike_damage() -> int:
	return DAMAGE[state]


## The attack goes on, but it can't hit twice.
func on_strike_landed(freeze: int) -> void:
	hitstop = freeze
	_has_struck = true


## The charge is the big opening: its parry stuns him longest.
func get_parried(away: int) -> void:
	var stun := CHARGE_STUN if state == State.CHARGE else SWING_STUN
	super(away)
	_stun_left = stun


func damage_from(hit: Hit, damage: int) -> int:
	if not hit.kills:
		return damage
	return ceili(full_health * KILLING_SHARE) if is_stunned() else 0


## No hit pushes, launches or stops him. The last one brings him to his knees,
## but never before he has caught fire.
func take_hit(hit: Hit, damage: int, _away: int) -> void:
	health = maxi(health - damage, 1 if is_burning else full_health / 4)
	hitstop = hit.hitstop if is_stunned() else mini(hit.hitstop, HIT_FREEZE)
	_combo_left = COMBO_TICKS
	_flinch_left = FLINCH_TICKS
	flash(HIT_FLASH)
	if health == 1 and state != State.KNEELING:
		_kneel()


## He strikes back at once when the hero keeps repeating himself.
func shrug_off(_hero: Hero, strikes_back: bool) -> void:
	hitstop = SHRUG_FREEZE
	flash(SHRUG_FLASH)
	if strikes_back and state in [State.IDLE, State.WALK]:
		_begin_attack(State.CHOP)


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


## Beaten, he glows until the hero comes, however long that takes.
func _tick_glow() -> void:
	if state == State.KNEELING:
		_glow_left = GLOW_TICKS - _state_tick % GLOW_PULSE
	super()


func _hunt(hero: Hero, may_attack: bool, _in_front: bool) -> void:
	if not is_burning and health * 2 <= full_health:
		velocity.x = 0.0
		is_burning = true
		_enter(State.IGNITING)
		caught_fire.emit()
		return
	var gap := hero.position.x - position.x
	if gap != 0.0:
		facing = 1 if gap > 0.0 else -1
	var next := PLAN[_plan_step]
	var in_range := next == State.CHARGE_WINDUP or absf(gap) <= SWING_RANGE
	if on_street and may_attack and attack_delay == 0 and in_range:
		_plan_step = (_plan_step + 1) % PLAN.size()
		_begin_attack(next)
		return
	velocity.x = 0.0
	if not on_street or absf(gap) > STAND_OFF:
		velocity.x = (BURNING_WALK_SPEED if is_burning else CHIEF_WALK_SPEED) * facing
	var wanted := State.IDLE if velocity.x == 0.0 else State.WALK
	if state != wanted:
		_enter(wanted)


func _tick_own_state() -> void:
	match state:
		State.CHOP, State.SWING:
			var struck_for := _state_tick - _windup_ticks()
			if state == State.CHOP and struck_for == Cel.length_of(_cels(_strikes)):
				_hit_the_ground()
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


func _charge() -> void:
	var speed := BURNING_CHARGE_SPEED if is_burning else CHARGE_SPEED
	# The Arena holds him inside the walls, so standing still means he hit one.
	var hit_a_wall := _state_tick > 2 and absf(position.x - _charge_x) < 1.0
	_charge_x = position.x
	velocity.x = speed * facing
	if is_burning and absf(position.x - _last_fire_x) >= FIRE_EVERY:
		_last_fire_x = position.x
		fire_dropped.emit(position.x)
	if hit_a_wall or _state_tick >= CHARGE_TICKS:
		_enter(State.SKID)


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
	attack_delay = BURNING_WAIT if is_burning else WAIT
	_enter(State.IDLE)


func _windup_ticks() -> int:
	if not _windups.has(state):
		return 0
	var length := Cel.length_of(_cels(_windups))
	return roundi(length * BURNING_HASTE) if is_burning else length


func _cels(from: Dictionary[State, Array]) -> Array[Cel]:
	var cels: Array[Cel] = []
	cels.assign(from[state])
	return cels


func _show() -> void:
	if state in [State.IDLE, State.WALK] and _flinch_left > 0:
		show_cel(Cel.at(_flinching, FLINCH_TICKS - _flinch_left))
		return
	match state:
		State.IDLE:
			show_cel(Cel.at(_standing, _state_tick, true))
		State.WALK:
			show_cel(Cel.at(_stride, _state_tick, true))
		State.STUNNED:
			var reeling_for := Cel.length_of(_reeling)
			show_cel(Cel.at(_reeling, _state_tick) if _state_tick < reeling_for else Cel.at(_dizzy, _state_tick - reeling_for, true))
		_:
			super()


func _show_own_state() -> void:
	match state:
		State.CHOP, State.SWING, State.CHARGE_WINDUP:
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


func _sheets_for(cel: Cel) -> Array[Texture2D]:
	return [BURNING_SHEET if is_burning and cel.sheet == NORMAL_SHEET and cel.row != IGNITE_ROW else cel.sheet]


static func _chief(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(NORMAL_SHEET, row, column, ticks)
	cel.size = CEL_SIZE
	cel.middle = CEL_SIZE / 2
	return cel
