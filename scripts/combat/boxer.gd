class_name Boxer
extends Zombie
## A zombie from the Old Gym. Punches from the front bounce off his gloves.
## Low hits, kicks, specials and anything from behind get through, and he has
## to drop his guard to punch.

const GUARD_SHEET: Texture2D = preload("res://assets/gym/boxer_guard.png")
const CEL_SIZE := 48
const CEL_MIDDLE := 20
const LOOKS: Dictionary[Texture2D, Texture2D] = {
	SHEET: preload("res://assets/gym/boxer1_1.png"),
	NEW_SHEET: preload("res://assets/gym/boxer_moves.png"),
	CUT_SHEET: preload("res://assets/gym/boxer_cut.png"),
	KILLS: preload("res://assets/gym/boxer_special_kills.png"),
}
const BLOCK_TICKS := 16
const BLOCK_PUSH := 1.1
const WINDUP_TICKS := 30
const PUNCH_ACTIVE := 7
const PUNCH_TICKS := 40
const PUNCH_LEAP := 3.0
const PUNCH_DAMAGE := 9
const PUNCH_REACH := Rect2(0, -28, 24, 14)

static var _standing: Array[Cel] = [_guard(0, 0, 13), _guard(0, 1, 11), _guard(0, 2, 13), _guard(0, 3, 11)]
static var _stepping: Array[Cel] = [_guard(1, 0, 9), _guard(1, 1, 9), _guard(1, 2, 9), _guard(1, 3, 9), _guard(1, 4, 9), _guard(1, 5, 9)]
static var _blocking: Array[Cel] = [_guard(2, 0, 8), _guard(2, 1)]
static var _winding_up: Array[Cel] = [_guard(3, 0, 6), _guard(3, 1, 8), _guard(3, 2)]
static var _punching: Array[Cel] = [_guard(3, 3, 2), _guard(3, 4, 12), _guard(3, 5, 12), _guard(3, 6)]


func blocks(hit: Hit, away: int) -> bool:
	return hit.is_punch and away == -facing and state in [State.IDLE, State.WALK, State.BLOCK]


func block(away: int) -> void:
	hitstop = SHRUG_FREEZE
	velocity = Vector2(BLOCK_PUSH * away, 0)
	_enter(State.BLOCK)


func is_attacking() -> bool:
	return super() or state in [State.PUNCH_WINDUP, State.STRAIGHT]


func is_standing() -> bool:
	return super() or state in [State.BLOCK, State.PUNCH_WINDUP, State.STRAIGHT]


func is_striking() -> bool:
	return state == State.STRAIGHT and _state_tick < PUNCH_ACTIVE and hitstop == 0


func strike_box() -> Rect2:
	var box := PUNCH_REACH
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func strike_damage() -> int:
	return PUNCH_DAMAGE


## The arm stays out, but it can't hit twice.
func on_strike_landed(freeze: int) -> void:
	hitstop = freeze
	velocity.x = 0.0
	_state_tick = PUNCH_ACTIVE


## He has gloves on, so he can't lunge or grab. Every attack is the punch.
func _begin_attack(_windup: State) -> void:
	super(State.PUNCH_WINDUP)


func _tick_own_state() -> void:
	match state:
		State.BLOCK:
			if _state_tick >= BLOCK_TICKS:
				_recover()
		State.PUNCH_WINDUP:
			if _state_tick >= WINDUP_TICKS:
				_enter(State.STRAIGHT)
				velocity.x = PUNCH_LEAP * facing
		State.STRAIGHT:
			if _state_tick >= PUNCH_TICKS:
				_recover()


func _show() -> void:
	if not is_cut and not _corpse and state in [State.IDLE, State.WALK]:
		show_cel(Cel.at(_standing if state == State.IDLE else _stepping, _state_tick, true))
		return
	super()


func _show_own_state() -> void:
	match state:
		State.BLOCK:
			show_cel(Cel.at(_blocking, _state_tick))
		State.PUNCH_WINDUP:
			show_cel(Cel.at(_winding_up, _state_tick))
		State.STRAIGHT:
			show_cel(Cel.at(_punching, _state_tick))


func _sheets_for(cel: Cel) -> Array[Texture2D]:
	return [LOOKS.get(cel.sheet, cel.sheet)]


static func _guard(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(GUARD_SHEET, row, column, ticks)
	cel.size = CEL_SIZE
	cel.middle = CEL_MIDDLE
	return cel
