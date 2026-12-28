class_name Spitter
extends Zombie
## A zombie that keeps its distance and spits acid. Up close it backs away.
## The Arena makes the acid when `spat` is emitted.

signal spat(from: Vector2, direction: int)

const SPIT_HEALTH := 40
const SPIT_RANGE := 130.0
## It backs away when the hero is closer than this, and walks up when farther
## than SPIT_RANGE.
const TOO_CLOSE := 70.0
const BACK_OFF_SPEED := 0.45
const SPIT_WINDUP_TICKS := 48
const SPIT_TICKS := 27
const SPIT_DELAY := 130
const MOUTH := Vector2(7, -23)
const ATTACK_SHEET: Texture2D = preload("res://assets/spitter/spitter_attack.png")
const LOOKS: Dictionary[Texture2D, Texture2D] = {
	SHEET: preload("res://assets/spitter/spitter1_1.png"),
	NEW_SHEET: preload("res://assets/spitter/spitter_moves.png"),
	CUT_SHEET: preload("res://assets/spitter/spitter_cut.png"),
	KILLS: preload("res://assets/spitter/spitter_special_kills.png"),
}

static var _spit_windup: Array[Cel] = [_attack(0, 10), _attack(1, 10), _attack(2, 12), _attack(3, 16)]
static var _spit: Array[Cel] = [_attack(4, 5), _attack(5, 8), _attack(6, 14)]


func _init() -> void:
	super()
	health = SPIT_HEALTH
	full_health = SPIT_HEALTH


func is_attacking() -> bool:
	return super() or state == State.SPIT_WINDUP


func is_standing() -> bool:
	return super() or state in [State.SPIT_WINDUP, State.SPIT]


func _hunt(hero: Hero, may_attack: bool, _in_front: bool) -> void:
	var gap := hero.position.x - position.x
	var distance := absf(gap)
	if gap != 0.0:
		facing = 1 if gap > 0.0 else -1
	if on_street and may_attack and attack_delay == 0 and distance <= SPIT_RANGE:
		_begin_attack(State.SPIT_WINDUP)
		attack_delay = SPIT_DELAY + _spread
		return
	velocity.x = 0.0
	if not on_street or distance > SPIT_RANGE:
		velocity.x = WALK_SPEED * facing
	elif distance < TOO_CLOSE:
		velocity.x = -BACK_OFF_SPEED * facing
	var wanted := State.IDLE if velocity.x == 0.0 else State.WALK
	if state != wanted:
		_enter(wanted)


func _tick_own_state() -> void:
	if state == State.SPIT_WINDUP and _state_tick >= SPIT_WINDUP_TICKS:
		_enter(State.SPIT)
		spat.emit(position + Vector2(MOUTH.x * facing, MOUTH.y), facing)
	elif state == State.SPIT and _state_tick >= SPIT_TICKS:
		_recover()


func _show_own_state() -> void:
	show_cel(Cel.at(_spit_windup if state == State.SPIT_WINDUP else _spit, _state_tick))


func _sheets_for(cel: Cel) -> Array[Texture2D]:
	return [LOOKS.get(cel.sheet, cel.sheet)]


static func _attack(column: int, ticks: int) -> Cel:
	return Cel.new(ATTACK_SHEET, 0, column, ticks)
