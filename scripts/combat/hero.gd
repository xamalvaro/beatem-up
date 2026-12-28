class_name Hero
extends Fighter
## The player's firefighter. Feed it one InputFrame per tick.

enum State { FREE, PRE_JUMP, AIR, ATTACK, LAND, DOWN, STUCK, HURT, GRABBED, KNOCKED_OUT, PARRY, PARRIED, AIM }

const WALK_SPEED := 1.75
const JUMP_SPEED := -5.2
const PRE_JUMP_TICKS := 3
const AIR_STEER := 0.12
## After a swing he holds the axe this long, then puts it on his back:
## he lifts it over the shoulder, lowers it, and lets go.
const AXE_READY_TICKS := 40
const AXE_LIFT_TICKS := 5
const AXE_LOWER_TICKS := 5
const AXE_LET_GO_TICKS := 6
## Drawing the axe takes this much of the first swing's startup, never more time.
const AXE_DRAW_TICKS := 6
## A press this many ticks early still counts once the hero is free.
const BUFFER := 10
## During a move, a press waits longer because hits freeze time.
const CANCEL_BUFFER := 28
## After a move ends, the chain can still continue for this long.
const CHAIN_GRACE := 12
## A normal can turn into a special this early, for a button pressed too soon.
const UPGRADE_TICKS := 5
## Two buttons this close together count as pressed at once.
const TOGETHER_TICKS := 3

const MAX_HEALTH := 100
## This many axe hits in a row are clean, and the next one gets stuck.
const CLEAN_AXE_HITS := 3
## The axe breaks once this many of its swings have hit.
const AXE_LIFE := 10
## The hero tugs at least this long before a kick can free the axe.
const STUCK_TICKS := 10
## Without a kick from the player, the hero does it alone this late.
const STUCK_TICKS_ALONE := 80

## Zombies shrug off a normal after this many hits in a row with that command.
const FRESH_NORMALS := 3
## A special, or a drop kick, is shrugged off once this many of the last few
## hits were that same move, so two specials can't take turns forever.
const FRESH_SPECIALS := 2
const SPECIAL_WINDOW := 4
## Zombies get used to loose hits: after this many, they shrug off the rest until
## a special or the third move of a chain lands.
const LOOSE_LIMIT := 6
## A chain of this many moves counts as a real combo.
const REAL_CHAIN := 3
## They forget one loose hit after this long, so a careful pace never gets there.
const LOOSE_MEMORY := 150
## Zombies forget what they were hit with after this long without a hit.
const REPEAT_MEMORY := 420
## A special after this many landed moves in one combo becomes a finisher.
const FINISHER_CHAIN := 2
## Each move in the chain adds this much to the finisher, up to four moves.
const FINISHER_POWER := 0.5
const FINISHER_MAX_CHAIN := 4

const HURT_TICKS := 20
## An attack that lands this soon after the press is parried.
const PARRY_WINDOW := 10
## Parrying at nothing leaves him open this long.
const PARRY_MISS_TICKS := 24
const PARRY_FREEZE := 10
## After a miss he can't parry again for this long, counted from the miss.
const PARRY_COOLDOWN := 60
## A parry that works makes the next ones free of the cooldown for this long.
const PARRY_FREE_TICKS := 60
## The gun comes up this fast, and turns one step this often.
const AIM_RAISE_TICKS := 6
const AIM_TURN_TICKS := 4
const SHOT_FREEZE := 2
## Moves a long gun from his hands to where the axe would hang.
const GUN_BACK_AT := Vector2(-2, 5)
const GUN_FLAT_AT := Vector2(-3, 6)
const BAZOOKA_AT := Vector2(-4, -2)
## A parry in the air holds him up for a moment.
const PARRY_LIFT := -1.4
## A blow hurts this much more while the hero lies on the ground.
const DOWN_DAMAGE_SCALE := 1.6
## Share of a kick's speed that is left when he falls on his back.
const FALL_SLIDE := 0.5
## After getting up from a hit or a grab, nothing can touch the hero this long.
const SAFE_AFTER_HURT := 40
const SAFE_AFTER_GRAB := 60
## Breaking free: every press fills the meter, and it slowly drains.
const STRUGGLE_PER_PRESS := 0.2
const STRUGGLE_DRAIN := 0.0025

signal move_started(move: Move)
signal health_changed(health: int)
signal axe_thrown
signal axe_picked_up
signal axe_kicked_free
signal axe_worn(hits_left: int)
signal axe_broke
signal gun_picked_up
## The weapon he held lands on the street: his gun, or the axe if gun is null.
signal weapon_dropped(gun: Gun, axe_wear: int, axe_blood: int)
signal shot_fired(gun: Gun, from: Vector2, direction: Vector2)
signal bullets_changed(gun: Gun)
signal parried(at: Vector2)

var state := State.FREE
var health := MAX_HEALTH
var safe_ticks := 0
## Ticks until the hero can parry again. Only a missed parry sets it, and not right after a good one.
var parry_cooldown := 0
var _free_parry_ticks := 0
var has_axe := false
## Set by the Arena while an axe lies close enough to grab.
var axe_in_reach: AxePickup
var gun: Gun
## Set by the Arena while a gun lies close enough to grab.
var gun_in_reach: Gun
## Which way the gun points, in steps from straight ahead.
var aim_step := 0
var _aim_turn_ticks := 0
var _shot_ticks := 0
## 0 to 1. At 1 the hero breaks free of a grab.
var struggle := 0.0
var move: Move
var move_tick := 0
var history := InputHistory.new()
var _state_tick := 0
var _contact := false
var _contact_tick := 0
var _hit_targets: Array[Fighter] = []
var _last_press: InputHistory.Press
var _chain_from: Move
var _chain_ticks := 0
var _grabber: Zombie
var _axe_hits := 0
## Swings that have hit with this axe.
var _axe_wear := 0
## Only for looks: whether the axe is in his hands or on his back.
var _axe_in_hands := false
var _axe_idle_ticks := 0
var _axe_draw_ticks := 0
## Pixels the axe still has to slide down into the strap.
var _axe_slide := 0
var _landing: Array[Cel] = HeroMoves.land
## What the player did for this move: a chain command, or the move's own id.
var _command := ""
## The last few commands that hit, newest last.
var _recent: Array[String] = []
var _repeat_ticks := 0
var _is_stale := false
var _loose_hits := 0
var _loose_ticks := 0
## Moves the current one was chained from. 0 for a move on its own.
var _chain_step := 0
## Moves that landed in this combo since the last finisher.
var _chain_hits := 0
## How much harder the current move hits because of the chain before it.
var power := 1.0
var _stuck_in: Zombie
var _kick_wanted := false


func _init() -> void:
	super()
	half_width = 5.0


func tick(frame: InputFrame) -> void:
	history.record(frame, facing)
	if state == State.STUCK and "attack_b" in frame.pressed:
		_kick_wanted = true
	if tick_hitstop():
		return
	_state_tick += 1
	_chain_ticks = maxi(_chain_ticks - 1, 0)
	safe_ticks = maxi(safe_ticks - 1, 0)
	parry_cooldown = maxi(parry_cooldown - 1, 0)
	_free_parry_ticks = maxi(_free_parry_ticks - 1, 0)
	_repeat_ticks = maxi(_repeat_ticks - 1, 0)
	_forget_loose_hits()
	if state not in [State.ATTACK, State.STUCK]:
		_break_worn_axe()
	if state != State.AIM:
		_throw_empty_bazooka_away()
	if _repeat_ticks == 0:
		_recent.clear()
	match state:
		State.FREE:
			_tick_free(frame)
		State.PRE_JUMP:
			_tick_pre_jump(frame)
		State.AIR:
			_tick_air(frame)
		State.ATTACK:
			_tick_attack(frame)
		State.LAND:
			velocity.x = 0.0
			if _state_tick >= Cel.length_of(_landing):
				_enter(State.FREE)
				_tick_free(frame)
		State.DOWN:
			move_body(0.12)
			if _state_tick >= Cel.length_of(HeroMoves.get_up):
				_enter(State.FREE)
				_tick_free(frame)
		State.PARRY:
			_stand_or_fall()
			if _state_tick == PARRY_WINDOW and _free_parry_ticks == 0:
				parry_cooldown = PARRY_COOLDOWN
			if _state_tick >= PARRY_WINDOW + PARRY_MISS_TICKS:
				_end_parry(frame)
		State.PARRIED:
			if _state_tick == 1:
				# Tapping twice must not follow a good parry with a miss.
				history.forget_button("parry")
			if _act_in_air(frame) if not on_ground() else _act(frame, BUFFER, null):
				return
			_stand_or_fall()
			if _state_tick >= Cel.length_of(HeroMoves.parried):
				_end_parry(frame)
		State.AIM:
			_tick_aim(frame)
		State.STUCK:
			_tick_stuck()
		State.HURT:
			move_body(0.12)
			if _state_tick >= HURT_TICKS and on_ground():
				_enter(State.FREE)
				_tick_free(frame)
		State.GRABBED:
			_tick_grabbed(frame)
		State.KNOCKED_OUT:
			move_body(0.12)
	_show()


func can_be_attacked() -> bool:
	return safe_ticks == 0 and state not in [State.HURT, State.GRABBED, State.KNOCKED_OUT, State.PARRIED]


## Helpless for a while, which draws the zombies in.
func is_exposed() -> bool:
	return is_recovering() or state == State.STUCK


## Paying for a one-hit kill: getting up from a drop kick or a falling chop.
func is_recovering() -> bool:
	return state == State.DOWN or state == State.LAND and _landing != HeroMoves.land


## The axe is so bloody that its next hit gets stuck. Any other hit wipes it.
func axe_is_bloody() -> bool:
	return has_axe and _axe_hits >= CLEAN_AXE_HITS


func will_stick() -> bool:
	return axe_is_bloody() and move.swings_axe and not _contact and not is_too_loose()


## Zombies shrug this move off: the same command too many times in a row, or
## one loose hit too many.
func is_stale() -> bool:
	if _contact:
		return _is_stale
	if is_too_loose():
		return true
	if HeroMoves.NORMALS.has(_command):
		return _recent.size() >= FRESH_NORMALS and _recent.slice(-FRESH_NORMALS).count(_command) == FRESH_NORMALS
	return _recent.count(_command) >= FRESH_SPECIALS


## Too many loose hits lately. Only a special or a real chain gets through.
func are_zombies_used_to_him() -> bool:
	return _loose_hits >= LOOSE_LIMIT


## This move is one loose hit too many. Kicking a stuck axe free isn't a choice,
## and air attacks already cost him a fall.
func is_too_loose() -> bool:
	return are_zombies_used_to_him() and not move.is_air and move.id != HeroMoves.AXE_KICK_FREE and not _is_real_combo()


## The zombies got away, so the next chain starts from nothing.
func end_combo() -> void:
	_chain_hits = 0


func stick_axe_in(zombie: Zombie) -> void:
	velocity = Vector2.ZERO
	history.forget_presses()
	_axe_hits = 0
	_kick_wanted = false
	_enter(State.STUCK)
	_stuck_in = zombie


## Knocks an attack aside if the timing is right, whichever side it comes from.
## One good parry also stops the other attacks that land right after it.
func try_parry(from_x: float) -> bool:
	if state != State.PARRIED and (state != State.PARRY or _state_tick >= PARRY_WINDOW):
		return false
	if from_x != position.x:
		facing = 1 if from_x > position.x else -1
	hitstop = PARRY_FREEZE
	# It caught them off guard, so every attack works again.
	_loose_hits = 0
	_recent.clear()
	_free_parry_ticks = PARRY_FREE_TICKS
	velocity = Vector2(0.0, 0.0 if on_ground() else PARRY_LIFT)
	_enter(State.PARRIED)
	parried.emit(position + Vector2(9 * facing, -24))
	return true


func _start_parry(frame: InputFrame) -> bool:
	if parry_cooldown > 0:
		return false
	facing = _aim(frame)
	_enter(State.PARRY)
	return true


func _stand_or_fall() -> void:
	if on_ground():
		velocity.x = 0.0
	move_body()


func _end_parry(frame: InputFrame) -> void:
	_enter(State.FREE if on_ground() else State.AIR)
	if on_ground():
		_tick_free(frame)


## Returns false when the hero can't be hurt right now.
func take_hit(damage: int, away: int, freeze: int) -> bool:
	if not can_be_attacked():
		return false
	_chain_hits = 0
	if state == State.DOWN:
		# A blow must not help the hero up early, nor hit a second time.
		hitstop = freeze
		safe_ticks = Cel.length_of(HeroMoves.get_up) - _state_tick + SAFE_AFTER_HURT
		flash()
		lose_health(roundi(damage * DOWN_DAMAGE_SCALE))
		return true
	facing = -away
	hitstop = freeze
	velocity = Vector2(1.8 * away, 0.0 if on_ground() else -2.0)
	safe_ticks = HURT_TICKS + SAFE_AFTER_HURT
	flash()
	history.forget_presses()
	_enter(State.HURT)
	lose_health(damage)
	return true


func get_grabbed(zombie: Zombie) -> bool:
	if not can_be_attacked() or not on_ground():
		return false
	_grabber = zombie
	_chain_hits = 0
	# A hit freeze must not swallow the first presses of the struggle.
	hitstop = 0
	struggle = 0.0
	velocity = Vector2.ZERO
	facing = -zombie.facing
	history.forget_presses()
	_enter(State.GRABBED)
	return true


## Returns false when there is nothing to heal.
func heal(amount: int) -> bool:
	if health >= MAX_HEALTH or state == State.KNOCKED_OUT:
		return false
	health = mini(health + amount, MAX_HEALTH)
	health_changed.emit(health)
	return true


func lose_health(amount: int) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health)
	if health == 0 and state != State.KNOCKED_OUT:
		velocity = Vector2(-1.2 * facing, -2.4)
		if _grabber:
			_grabber.release()
			_grabber = null
		_enter(State.KNOCKED_OUT)


func is_hitting() -> bool:
	return state == State.ATTACK and hitstop == 0 and move.hit != null and move.is_active_at(move_tick)


func hit_box() -> Rect2:
	var box := move.hit.box
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func can_hit(target: Fighter) -> bool:
	return target not in _hit_targets and not (_contact and move.hit.one_target)


func on_hit_landed(target: Fighter) -> void:
	_hit_targets.append(target)
	if not _contact:
		var sticks := will_stick()
		_is_stale = is_stale()
		# Kicking the stuck axe free isn't a choice, so it doesn't count as variety.
		if _command != HeroMoves.AXE_KICK_FREE:
			_recent.append(_command)
		if _recent.size() > SPECIAL_WINDOW:
			_recent.pop_front()
		_repeat_ticks = REPEAT_MEMORY
		_count_loose_hit()
		if has_axe and move.wears_axe and (sticks or not _is_stale):
			_axe_wear += 1
			axe_worn.emit(AXE_LIFE - _axe_wear)
		if not move.swings_axe:
			_axe_hits = 0
		elif not _is_stale:
			_axe_hits += 1
		if move.finishes != "":
			_chain_hits = 0
		elif not _is_stale and move.id != HeroMoves.AXE_KICK_FREE:
			_chain_hits += 1
	_contact = true
	_contact_tick = move_tick
	hitstop = Zombie.SHRUG_FREEZE if _is_stale else move.hit.hitstop
	if move.rebound != Vector2.ZERO:
		velocity = Vector2(-move.rebound.x * facing, move.rebound.y)


## He carries one weapon at a time.
func _drop_weapon() -> void:
	_break_worn_axe()
	if gun or has_axe:
		weapon_dropped.emit(gun, _axe_wear, _axe_hits)
	gun = null
	has_axe = false
	bullets_changed.emit(null)


func reload() -> void:
	gun.reload()
	bullets_changed.emit(gun)


func _can_swing() -> bool:
	return has_axe and _axe_wear < AXE_LIFE


func _break_worn_axe() -> void:
	if has_axe and not _can_swing():
		has_axe = false
		axe_broke.emit()


func _count_loose_hit() -> void:
	if _command == HeroMoves.AXE_KICK_FREE or _is_stale:
		return
	_loose_ticks = 0
	_loose_hits = 0 if _is_real_combo() else _loose_hits + 1


func _forget_loose_hits() -> void:
	if _loose_hits == 0:
		return
	_loose_ticks += 1
	if _loose_ticks >= LOOSE_MEMORY:
		_loose_ticks = 0
		_loose_hits -= 1


func _is_real_combo() -> bool:
	return _chain_step >= REAL_CHAIN - 1 or HeroMoves.is_motion(move)


func _wants_to_aim(frame: InputFrame) -> bool:
	return gun != null and "shoot" in frame.held


func _start_aiming(frame: InputFrame) -> void:
	_forget_old_chain()
	facing = _aim(frame)
	aim_step = 0
	_aim_turn_ticks = 0
	_shot_ticks = AIM_RAISE_TICKS
	_enter(State.AIM)


## A shot can carry on a chain, but not one that ended long ago.
func _forget_old_chain() -> void:
	if _chain_ticks == 0:
		_chain_from = null
		_chain_step = 0


## He stands still and turns his arms with up and down. S fires.
func _tick_aim(frame: InputFrame) -> void:
	velocity.x = 0.0
	_shot_ticks = maxi(_shot_ticks - 1, 0)
	if _shot_ticks == 0 and _throw_empty_bazooka_away():
		_enter(State.FREE)
		_tick_free(frame)
		return
	if frame.direction.x != 0:
		facing = frame.direction.x
	_turn_gun(-frame.direction.y)
	if _shot_ticks > 0:
		return
	if not _wants_to_aim(frame):
		_enter(State.FREE)
		_tick_free(frame)
		return
	for press in history.waiting_presses(BUFFER):
		if press.button == "attack_a":
			history.consume(press)
			_pull_trigger()
			return
		if press.button in ["jump", "parry"] and _act_on(press, frame, null):
			history.consume(press)
			return


func _throw_empty_bazooka_away() -> bool:
	if gun == null or not gun.is_bazooka or gun.bullets > 0:
		return false
	gun = null
	bullets_changed.emit(null)
	return true


func _turn_gun(way: int) -> void:
	if gun.is_bazooka:
		return
	_aim_turn_ticks = _aim_turn_ticks + 1 if way != 0 else 0
	if _aim_turn_ticks % AIM_TURN_TICKS == 1:
		aim_step = clampi(aim_step + way, Gun.LOWEST, Gun.HIGHEST)


func _pull_trigger() -> void:
	if gun.bullets == 0:
		_start(HeroMoves.named(gun.empty_move), facing)
		_command = gun.empty_move
		_chain_step = 0
		return
	gun.bullets -= 1
	_shot_ticks = gun.shot_ticks
	bullets_changed.emit(gun)
	shot_fired.emit(gun, position + gun.muzzle_at(aim_step, facing), Gun.direction(aim_step, facing))


## A shot carries the combo on: the chain picks up where it was, and it counts
## toward a finisher. Zombies never get used to bullets.
func on_shot_landed() -> void:
	_forget_old_chain()
	_chain_hits += 1
	_chain_ticks = _shot_ticks + CHAIN_GRACE
	hitstop = SHOT_FREEZE


func _tick_free(frame: InputFrame) -> void:
	if _wants_to_aim(frame):
		_start_aiming(frame)
		return
	if _act(frame, BUFFER, _chain_from if _chain_ticks > 0 else null):
		return
	if frame.direction.x != 0:
		facing = frame.direction.x
	velocity.x = 0.0 if frame.direction.y > 0 else frame.direction.x * WALK_SPEED
	move_body()


func _tick_pre_jump(frame: InputFrame) -> void:
	velocity.x = 0.0
	if _state_tick < PRE_JUMP_TICKS:
		return
	velocity = Vector2(frame.direction.x * WALK_SPEED, JUMP_SPEED)
	_enter(State.AIR)
	move_body()


func _tick_air(frame: InputFrame) -> void:
	if _act_in_air(frame):
		return
	velocity.x = clampf(velocity.x + frame.direction.x * AIR_STEER, -WALK_SPEED, WALK_SPEED)
	if move_body():
		_land(HeroMoves.land)


func _act_in_air(frame: InputFrame) -> bool:
	for press in history.waiting_presses(BUFFER):
		if press.button == "parry" and _start_parry(frame):
			history.consume(press)
			return true
		if not press.button.begins_with("attack_"):
			continue
		var chops := has_axe and press.button == "attack_b" and history.held_down_at(press.tick)
		var attack := HeroMoves.named(HeroMoves.FALLING_CHOP if chops else "drop_kick")
		# Too close to the ground to attack, the press waits and becomes a normal.
		if _airtime_left() > attack.startup_ticks():
			history.consume(press)
			_start(attack, _aim(frame))
			return true
	return false


func _land(cels: Array[Cel]) -> void:
	_landing = cels
	_enter(State.LAND)


func _airtime_left() -> int:
	var height_left := -position.y
	var speed := velocity.y
	var ticks := 0
	while height_left > 0.0:
		speed += GRAVITY
		height_left -= speed
		ticks += 1
	return ticks


func _tick_grabbed(frame: InputFrame) -> void:
	struggle = clampf(struggle - STRUGGLE_DRAIN + STRUGGLE_PER_PRESS * frame.pressed.size(), 0.0, 1.0)
	if struggle < 1.0:
		return
	_grabber.shake_off(facing)
	_grabber = null
	safe_ticks = SAFE_AFTER_GRAB
	history.forget_presses()
	_enter(State.FREE)


func _tick_stuck() -> void:
	if _state_tick < STUCK_TICKS:
		return
	if _kick_wanted or _state_tick >= STUCK_TICKS_ALONE:
		history.forget_presses()
		_start(HeroMoves.named(HeroMoves.AXE_KICK_FREE), facing)
		axe_kicked_free.emit()


func _tick_attack(frame: InputFrame) -> void:
	# A hit flows straight into aiming.
	if _contact and on_ground() and not move.is_special and _wants_to_aim(frame):
		_chain_from = move
		_chain_ticks = AIM_RAISE_TICKS + CHAIN_GRACE
		_start_aiming(frame)
		return
	if _contact and on_ground() and _act(frame, CANCEL_BUFFER, move):
		return
	if _upgrade_to_special():
		return
	move_tick += 1
	if move_tick == move.startup_ticks():
		velocity = Vector2(move.leap.x * facing, move.leap.y)
	if move_tick == move.throw_tick:
		has_axe = false
		axe_thrown.emit()
	var landed := move_body(0.25)
	if move.falls_down:
		if landed:
			velocity.x *= FALL_SLIDE
			_enter(State.DOWN)
	elif move.is_air:
		if landed:
			_land(HeroMoves.land if move.landing.is_empty() else move.landing)
	elif move_tick >= move.total_ticks() and on_ground():
		_chain_from = move
		_chain_ticks = CHAIN_GRACE if _contact else 0
		_enter(State.FREE)
		_tick_free(frame)


## Starts the oldest waiting press that is allowed now. A press that isn't
## allowed must not hold up the ones after it.
## `from` is the move being continued, or null when starting fresh.
func _act(frame: InputFrame, max_age: int, from: Move) -> bool:
	for press in history.waiting_presses(max_age):
		if _act_on(press, frame, from):
			history.consume(press)
			return true
	return false


func _act_on(press: InputHistory.Press, frame: InputFrame, from: Move) -> bool:
	var cancelling := state == State.ATTACK
	if press.button == "jump":
		if cancelling and not move.jump_cancel:
			return false
		facing = _aim(frame)
		_enter(State.PRE_JUMP)
		return true
	if press.button == "parry":
		return not cancelling and _start_parry(frame)
	if press.button == "pickup":
		if cancelling:
			return false
		if gun_in_reach:
			_drop_weapon()
			gun = gun_in_reach
			gun_picked_up.emit()
			bullets_changed.emit(gun)
			return true
		if not axe_in_reach or has_axe:
			return false
		_drop_weapon()
		has_axe = true
		_axe_in_hands = true
		_axe_idle_ticks = 0
		_axe_hits = axe_in_reach.blood
		_axe_wear = axe_in_reach.wear
		axe_picked_up.emit()
		axe_worn.emit(AXE_LIFE - _axe_wear)
		return true
	if press.button == "throw":
		if not _can_swing() or (cancelling and move.is_special):
			return false
		_start(HeroMoves.named(HeroMoves.AXE_THROW), _aim(frame))
		return true
	if not (cancelling and move.is_special) and _start_special(press):
		return true
	# A finisher plays out, so the axe whirlwind can't be cut short to keep the axe.
	if not (cancelling and move.finishes != "") and _start_axe_heavy(press):
		return true
	var command := press.button.trim_prefix("attack_")
	if history.held_down_at(press.tick):
		command = "down_" + command
	var next := ""
	if from and from.chains.has(command):
		next = from.chains[command]
	elif not cancelling:
		next = HeroMoves.NORMALS[command]
	if next == "":
		return false
	if _can_swing():
		next = HeroMoves.WITH_AXE.get(next, next)
	_last_press = press
	var step := _chain_step + 1 if from and from.chains.has(command) else 0
	_start(HeroMoves.named(next), facing if cancelling else _aim(frame))
	_command = command
	_chain_step = step
	return true


## The way the player is pointing, or where the hero already looks.
func _aim(frame: InputFrame) -> int:
	return frame.direction.x if frame.direction.x != 0 else facing


func _upgrade_to_special() -> bool:
	if move.is_special or move.is_air or _contact or move_tick > UPGRADE_TICKS or _last_press == null:
		return false
	return _start_special(_last_press) or _start_axe_heavy(_last_press)


## Both attack buttons rarely land on the same tick. When the second comes a
## little later, the swing the first one started turns into the heavy one.
func _start_axe_heavy(press: InputHistory.Press) -> bool:
	if not _can_swing() or history.held_down_at(press.tick):
		return false
	var other := "attack_b" if press.button == "attack_a" else "attack_a"
	var partner := history.pressed_together(press, other, TOGETHER_TICKS)
	if partner == null:
		return false
	history.consume(partner)
	_last_press = null
	var step := 0
	if state == State.ATTACK and not _contact:
		step = _chain_step
	else:
		var from := move if state == State.ATTACK else _chain_from if _chain_ticks > 0 else null
		if from and not from.chains.is_empty():
			step = _chain_step + 1
	_start(HeroMoves.named(HeroMoves.AXE_HEAVY), facing)
	_chain_step = step
	return true


func _start_special(press: InputHistory.Press) -> bool:
	for special in HeroMoves.SPECIALS:
		if special["button"] != press.button:
			continue
		var found: InputHistory.MotionMatch
		if special.get("either_way", false):
			found = history.match_motion_either_way(special["motion"], press)
		else:
			found = history.match_motion(special["motion"], press)
		if found:
			_start(HeroMoves.named(special["move"]), found.facing)
			return true
	return false


func _start(new_move: Move, new_facing: int) -> void:
	# The last swing shows its axe until the next move.
	_break_worn_axe()
	power = 1.0
	if new_move.finisher != "" and _chain_hits >= FINISHER_CHAIN:
		var with_axe := _can_swing() and new_move.axe_finisher != ""
		new_move = HeroMoves.named(new_move.axe_finisher if with_axe else new_move.finisher)
		power += FINISHER_POWER * mini(_chain_hits, FINISHER_MAX_CHAIN)
	_enter(State.ATTACK)
	move = new_move
	# A finisher gets stale together with its special.
	_command = new_move.finishes if new_move.finishes != "" else new_move.id
	_chain_step = 0
	move_tick = 0
	facing = new_facing
	_contact = false
	_hit_targets.clear()
	if new_move.is_special or new_move.throws_axe():
		_last_press = null
	if not new_move.is_air:
		velocity = Vector2.ZERO
	_draw_axe_for(new_move)
	move_started.emit(new_move)


## The axe comes off his back during the startup, so the swing isn't any later.
func _draw_axe_for(new_move: Move) -> void:
	_axe_draw_ticks = 0
	_axe_idle_ticks = 0
	if not HeroMoves.has_axe_drawn(new_move.startup[0]):
		return
	# In the air the wind-up drawing already has the axe over his head.
	if not _axe_in_hands and not new_move.is_air:
		_axe_draw_ticks = mini(AXE_DRAW_TICKS, new_move.startup_ticks() - 1)
	_axe_in_hands = true


func _enter(new_state: State) -> void:
	if _stuck_in:
		_stuck_in.come_loose()
		_stuck_in = null
	state = new_state
	_state_tick = 0


func _show() -> void:
	# Blink while nothing can touch the hero.
	modulate.a = 0.5 if safe_ticks > 0 and state != State.HURT and safe_ticks % 6 < 3 else 1.0
	match state:
		State.FREE:
			if history.held_down_at(history.now):
				_show_body(Cel.at(HeroMoves.crouch, _state_tick))
			elif velocity.x != 0.0:
				_show_body(Cel.at(HeroMoves.run, _state_tick, true))
			elif has_axe and _axe_in_hands:
				_show_putting_axe_away()
			else:
				_show_body(Cel.at(HeroMoves.idle, _state_tick, true))
		State.PRE_JUMP:
			_show_body(Cel.at(HeroMoves.pre_jump, 0))
		State.AIR:
			_show_body(Cel.at(HeroMoves.rise if velocity.y < 0 else HeroMoves.fall, _state_tick))
		State.LAND:
			_show_body(Cel.at(_landing, _state_tick))
		State.ATTACK:
			_show_attack()
		State.DOWN:
			_show_body(Cel.at(HeroMoves.get_up, _state_tick))
		State.PARRY:
			var missed_for := _state_tick - PARRY_WINDOW
			if missed_for < 0:
				_show_body(Cel.at(HeroMoves.parry if on_ground() else HeroMoves.parry_in_air, _state_tick))
			else:
				_show_body(Cel.at(HeroMoves.parry_missed if on_ground() else HeroMoves.parry_missed_in_air, missed_for))
		State.PARRIED:
			_show_body(Cel.at(HeroMoves.parried if on_ground() else HeroMoves.parried_in_air, _state_tick))
		State.AIM:
			show_cel(HeroMoves.aim(aim_step), gun.drawing(aim_step))
		State.STUCK:
			_jitter = 1.0 if _state_tick / 3 % 4 == 0 else 0.0
			show_cel(HeroMoves.axe_stuck[0])
		State.HURT:
			_show_body(Cel.at(HeroMoves.hurt, _state_tick))
		State.GRABBED:
			_show_body(Cel.at(HeroMoves.struggle, _state_tick, true))
		State.KNOCKED_OUT:
			_show_body(Cel.at(HeroMoves.knocked_out, _state_tick))


func _show_attack() -> void:
	if move_tick < _axe_draw_ticks / 2:
		_show_on_back(HeroMoves.axe_reach, 0)
	elif move_tick < _axe_draw_ticks:
		show_cel(HeroMoves.axe_lift)
	elif _contact and not move.after_hit.is_empty():
		_show_body(Cel.at(move.after_hit, move_tick - _contact_tick))
	else:
		_show_body(move.cel_at(move_tick))


## Stands ready for a moment, then lifts the axe over his shoulder.
func _show_putting_axe_away() -> void:
	_axe_idle_ticks += 1
	var lifting := _axe_idle_ticks - AXE_READY_TICKS
	if lifting < 0:
		show_cel(HeroMoves.axe_ready)
	elif lifting < AXE_LIFT_TICKS:
		show_cel(HeroMoves.axe_lift)
	elif lifting < AXE_LIFT_TICKS + AXE_LOWER_TICKS:
		_show_on_back(HeroMoves.axe_reach, 4)
	else:
		_show_on_back(HeroMoves.axe_reach, 0)
		if lifting >= AXE_LIFT_TICKS + AXE_LOWER_TICKS + AXE_LET_GO_TICKS:
			_axe_in_hands = false


## Any drawing. Unless he holds the axe in it, the axe is on his back.
func _show_body(cel: Cel) -> void:
	if gun and cel.size == Cel.SIZE:
		_show_with_gun_on_back(cel)
		return
	if not has_axe or HeroMoves.has_axe_drawn(cel):
		show_cel(cel)
		return
	if _axe_in_hands:
		# On the move there is no time to put it away calmly.
		_axe_in_hands = false
		_axe_slide = 6
	_axe_slide = maxi(_axe_slide - 1, 0)
	_show_on_back(cel, _axe_slide)


func _show_with_gun_on_back(cel: Cel) -> void:
	var place := BackAxe.for_drawing(cel)
	var at := BAZOOKA_AT if gun.is_bazooka else GUN_FLAT_AT if place.lies_flat else GUN_BACK_AT
	var offset := place.offset + at
	show_cel(cel, gun.drawing_on_back(place.lies_flat), offset, place.is_behind)


func _show_on_back(cel: Cel, raised: int) -> void:
	var axe := BackAxe.for_drawing(cel)
	show_cel(cel, axe.cel, axe.offset + Vector2(0, -raised), axe.is_behind)


func _sheet_for(cel: Cel) -> Texture2D:
	return HeroMoves.STRAPPED.get(cel.sheet, cel.sheet) if has_axe else cel.sheet
