class_name Hero
extends Fighter
## The player's firefighter. Feed it one InputFrame per tick.

enum State { FREE, PRE_JUMP, AIR, ATTACK, LAND, DOWN, STUCK, HURT, GRABBED, KNOCKED_OUT }

const WALK_SPEED := 1.75
const JUMP_SPEED := -5.2
const PRE_JUMP_TICKS := 3
const LAND_TICKS := 3
const AIR_STEER := 0.12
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
## Zombies forget what they were hit with after this long without a hit.
const REPEAT_MEMORY := 300
## A special after this many landed moves in one combo becomes a finisher.
const FINISHER_CHAIN := 2
## Each move in the chain adds this much to the finisher, up to four moves.
const FINISHER_POWER := 0.5
const FINISHER_MAX_CHAIN := 4

const HURT_TICKS := 20
## A blow hurts this much more while the hero lies on the ground.
const DOWN_DAMAGE_SCALE := 1.6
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

var state := State.FREE
var health := MAX_HEALTH
var safe_ticks := 0
var has_axe := false
## Set by the Arena while an axe lies close enough to grab.
var axe_in_reach := false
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
## What the player did for this move: a chain command, or the move's own id.
var _command := ""
## The last few commands that hit, newest last.
var _recent: Array[String] = []
var _repeat_ticks := 0
var _is_stale := false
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
	_repeat_ticks = maxi(_repeat_ticks - 1, 0)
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
			if _state_tick >= LAND_TICKS:
				_enter(State.FREE)
				_tick_free(frame)
		State.DOWN:
			move_body(0.12)
			if _state_tick >= Cel.length_of(HeroMoves.get_up):
				_enter(State.FREE)
				_tick_free(frame)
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
	return safe_ticks == 0 and state not in [State.HURT, State.GRABBED, State.KNOCKED_OUT]


## Helpless for a while, which draws the zombies in.
func is_exposed() -> bool:
	return state == State.DOWN or state == State.STUCK


## The axe is so bloody that its next hit gets stuck. Any other hit wipes it.
func axe_is_bloody() -> bool:
	return has_axe and _axe_hits >= CLEAN_AXE_HITS


func will_stick() -> bool:
	return axe_is_bloody() and move.swings_axe and not _contact


## The same command too many times in a row. Zombies shrug this move off.
func is_stale() -> bool:
	if _contact:
		return _is_stale
	if HeroMoves.NORMALS.has(_command):
		return _recent.size() >= FRESH_NORMALS and _recent.slice(-FRESH_NORMALS).count(_command) == FRESH_NORMALS
	return _recent.count(_command) >= FRESH_SPECIALS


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
		_is_stale = is_stale()
		# Kicking the stuck axe free isn't a choice, so it doesn't count as variety.
		if _command != HeroMoves.AXE_KICK_FREE:
			_recent.append(_command)
		if _recent.size() > SPECIAL_WINDOW:
			_recent.pop_front()
		_repeat_ticks = REPEAT_MEMORY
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
	if move.is_air:
		velocity = Vector2(-move.rebound.x * facing, move.rebound.y)


func _tick_free(frame: InputFrame) -> void:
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
	var drop_kick := HeroMoves.named("drop_kick")
	for press in history.waiting_presses(BUFFER):
		# Too close to the ground to kick, the press waits and becomes a normal.
		if press.button.begins_with("attack_") and _airtime_left() > drop_kick.startup_ticks():
			history.consume(press)
			_start(drop_kick, _aim(frame))
			return
	velocity.x = clampf(velocity.x + frame.direction.x * AIR_STEER, -WALK_SPEED, WALK_SPEED)
	if move_body():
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
	if _contact and on_ground() and _act(frame, CANCEL_BUFFER, move):
		return
	if _upgrade_to_special():
		return
	move_tick += 1
	if move_tick == move.startup_ticks():
		velocity = Vector2(move.leap.x * facing, move.leap.y)
		if move.throws_axe:
			has_axe = false
			axe_thrown.emit()
	var landed := move_body(0.25)
	if move.is_air:
		if landed:
			_enter(State.DOWN if move.falls_down else State.LAND)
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
	if press.button == "pickup":
		if cancelling or not axe_in_reach or has_axe:
			return false
		has_axe = true
		_axe_hits = 0
		axe_picked_up.emit()
		return true
	if press.button == "throw":
		if not has_axe or (cancelling and move.is_special):
			return false
		_start(HeroMoves.named(HeroMoves.AXE_THROW), _aim(frame))
		return true
	if not (cancelling and move.is_special) and _start_special(press):
		return true
	if _start_axe_heavy(press):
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
	if has_axe:
		next = HeroMoves.WITH_AXE.get(next, next)
	_last_press = press
	_start(HeroMoves.named(next), facing if cancelling else _aim(frame))
	_command = command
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
	if not has_axe or history.held_down_at(press.tick):
		return false
	var other := "attack_b" if press.button == "attack_a" else "attack_a"
	var partner := history.pressed_together(press, other, TOGETHER_TICKS)
	if partner == null:
		return false
	history.consume(partner)
	_last_press = null
	_start(HeroMoves.named(HeroMoves.AXE_HEAVY), facing)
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
	power = 1.0
	if new_move.finisher != "" and _chain_hits >= FINISHER_CHAIN:
		new_move = HeroMoves.named(new_move.finisher)
		power += FINISHER_POWER * mini(_chain_hits, FINISHER_MAX_CHAIN)
	_enter(State.ATTACK)
	move = new_move
	# A finisher gets stale together with its special.
	_command = new_move.finishes if new_move.finishes != "" else new_move.id
	move_tick = 0
	facing = new_facing
	_contact = false
	_hit_targets.clear()
	if new_move.is_special or new_move.throws_axe:
		_last_press = null
	if not new_move.is_air:
		velocity = Vector2.ZERO
	move_started.emit(new_move)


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
				_show_with_axe(Cel.at(HeroMoves.crouch, _state_tick), Vector2(0, 5))
			elif velocity.x != 0.0:
				_show_axe_on_back(Cel.at(HeroMoves.run, _state_tick, true))
			else:
				_show_with_axe(Cel.at(HeroMoves.idle, _state_tick, true))
		State.PRE_JUMP:
			_show_with_axe(Cel.at(HeroMoves.pre_jump, 0), Vector2(0, 3))
		State.AIR:
			_show_axe_on_back(Cel.at(HeroMoves.rise if velocity.y < 0 else HeroMoves.fall, _state_tick))
		State.LAND:
			_show_with_axe(Cel.at(HeroMoves.land, 0), Vector2(0, 3))
		State.ATTACK:
			var cel := move.cel_at(move_tick)
			if _contact and not move.after_hit.is_empty():
				cel = Cel.at(move.after_hit, move_tick - _contact_tick)
			if cel.overlay or move.throws_axe:
				show_cel(cel)
			elif move.is_air:
				_show_with_axe(cel, Vector2(0, 5), true)
			elif move.axe_on_back:
				_show_axe_on_back(cel, move.axe_offset)
			else:
				_show_with_axe(cel, move.axe_offset)
		State.DOWN:
			_show_with_axe(Cel.at(HeroMoves.get_up, _state_tick), Vector2(0, 4))
		State.STUCK:
			_jitter = 1.0 if _state_tick / 3 % 4 == 0 else 0.0
			show_cel(HeroMoves.axe_stuck[0])
		State.HURT:
			_show_with_axe(Cel.at(HeroMoves.hurt, _state_tick))
		State.GRABBED:
			_show_with_axe(Cel.at(HeroMoves.struggle, _state_tick, true))
		State.KNOCKED_OUT:
			show_cel(Cel.at(HeroMoves.knocked_out, _state_tick))


func _show_with_axe(cel: Cel, offset := Vector2.ZERO, behind := false) -> void:
	show_cel(cel, HeroMoves.carried_axe if has_axe else null, offset, behind)


func _show_axe_on_back(cel: Cel, offset := Vector2(5, 1)) -> void:
	show_cel(cel, HeroMoves.axe_on_back if has_axe else null, offset, true)
