class_name Hero
extends Fighter
## The player's firefighter. Feed it one InputFrame per tick.

enum State { FREE, PRE_JUMP, AIR, ATTACK, LAND, DOWN, STUCK, HURT, GRABBED, KNOCKED_OUT, PARRY, PARRIED, AIM, SWAP, BANDAGE, SPECIAL_KILL, SCENE, RECOIL }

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
## Holding the punch button this long throws a haymaker.
const HOLD_TICKS := 16
## The haymaker winds up at least this long, then grows at each of these.
const LEAST_CHARGE := 10
const CHARGE_LEVELS: Array[int] = [28, 62]
const MOST_CHARGE := 120
## At the end of a chain it charges itself, this fast.
const KNOCKOUT_CHARGE := 3
const CHARGE_WALK := 0.6
## Presses during a flurry add this many more pairs of punches.
const MORE_PUNCHES := 3
## A slip turns into its counter from this tick on.
const COUNTER_FROM := 14
## A counter hits this much harder after a blow went past him.
const COUNTER_POWER := 2.2
const SLIP_FREEZE := 7
## How close a zombie has to be for him to weave behind it, and where he comes up.
const WEAVE_REACH := 54.0
const BEHIND := 19.0
const GLIDE_FROM := 3
const FASTEST_GLIDE := 6.8
const ECHOES := 5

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
## Someone parried him: no damage, but he can't act for this long.
const RECOIL_TICKS := 15
const RECOIL_FREEZE := 8
## A parry that works makes the next ones free of the cooldown for this long.
const PARRY_FREE_TICKS := 60
## The gun comes up this fast, and turns one step this often.
const AIM_RAISE_TICKS := 6
const AIM_TURN_TICKS := 4
const SHOT_FREEZE := 2
## Pulling the trigger of an empty gun loads it from the bag, which takes this long.
const RELOAD_TICKS := 24
## Putting one weapon away and drawing the next. Only between moves.
const PUT_AWAY_TICKS := 8
const SWAP_TICKS := 20
## Both are drawn in four steps of this many ticks.
const PUT_AWAY_STEP := 2
const DRAW_STEP := 3
const BANDAGE_TICKS := 60
const HEAL := 35
const JACKET := "jacket"
const PANTS := "pants"
## Boxing gloves make a parry easier, and it hits back. They tear after this many.
const GLOVES := "gloves"
const GLOVE_LIFE := 7
const GLOVE_WINDOW := 16
const JACKET_SHARE := 0.75
const SMALL_ROOM := 2
## The utility pants have room for this many more small weapons.
const PANTS_ROOM := 2
## Something chosen in the bag waits this long for him to have his hands free.
const WISH_TICKS := 90
## Moves the bazooka from his hands to where the axe would hang.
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
const SAFE_AFTER_KILL := 30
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
signal weapon_dropped(weapon: CarriedWeapon)
## The axe went on his back or into the bag, so it isn't the weapon in use.
signal axe_stowed
signal shot_fired(gun: Gun, from: Vector2, direction: Vector2)
signal bullets_changed(gun: Gun)
signal parried(at: Vector2)
signal gloves_worn(left: int)
signal gloves_torn
## A blow went past him during a slip.
signal slipped(at: Vector2)
signal special_kill_started(zombie: Zombie)
signal bandage_earned
signal sparda_taken
signal coached
signal ko_changed(share: float)
## A blow landed on him and didn't stop his punch.
signal shook_off(at: Vector2)

var state := State.FREE
var health := MAX_HEALTH
var safe_ticks := 0
## Ticks until the hero can parry again. Only a missed parry sets it, and not right after a good one.
var parry_cooldown := 0
var _free_parry_ticks := 0
var has_axe := false
var skills := Skills.everything()
## Below 1 while he carries something heavy.
var walk_share := 1.0
## He is Dante, with Sparda's Sword in both hands: no other weapon and no armor.
var has_sparda := false
var _sparda_ready_ticks := 0
## He wears the coach's gloves and fights with his fists only, like a boxer.
var has_coach := false
## How full the KO Meter is, up to CoachMoves.KO_FULL.
var ko := 0.0
## A knockout is on its way, and hasn't hit anyone yet.
var _ko_at_stake := false
## Set by the Arena while an axe lies close enough to grab.
var axe_in_reach: AxePickup
var gun: Gun
## Set by the Arena while a glowing zombie is close enough for a special kill.
var prey: Zombie
## Weapons he carries besides the one in use, the next one first.
var stowed: Array[CarriedWeapon] = []
## The place that the weapon in use came from.
var _slot := 0
var bandages := 0
var bag_bullets := 0
var armor: Array[String] = []
## Parries left in the gloves.
var glove_uses := 0
## His last parry hits whoever it stopped. The Arena lands it.
var strikes_back := false
## Damage smaller than one point, kept for the next hit.
var _owed_damage := 0.0
## What he swaps to. Null leaves his hands empty.
var _swap_to: CarriedWeapon
var _wish := Callable()
var _wish_ticks := 0
var _is_kneeling := false
## An empty gun that was just loaded can't fire yet.
var _reload_left := 0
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
## Whose blows went past him during this slip and its counter.
var _slipped_past: Array[Node] = []
var _hold_ticks := 0
var _charge := 0
var _charge_level := 0
var _is_knockout := false
var _more_punches := 0
var _pairs_added := 0
var _beat := 0
## Set by the Arena: the nearest zombie he could weave behind, or null. One in
## front of him comes first.
var in_reach: Zombie
var _picked_way := false
var _glide_speed := 0.0
var _weaves_behind: Zombie
## Where he was a moment ago, drawn as red shadows while he glides.
var _echoes: Array[Dictionary] = []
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
	_is_kneeling = frame.is_kneeling
	history.record(frame, facing)
	_hold_ticks = _hold_ticks + 1 if "attack_a" in frame.held and state != State.AIM else 0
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
		_throw_used_up_gun_away()
		_load_gun()
	_wish_ticks = maxi(_wish_ticks - 1, 0)
	_reload_left = maxi(_reload_left - 1, 0)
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
			if _state_tick == parry_window() and _free_parry_ticks == 0:
				parry_cooldown = PARRY_COOLDOWN
			if _state_tick >= parry_window() + PARRY_MISS_TICKS:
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
		State.SWAP:
			_tick_swap(frame)
		State.BANDAGE:
			velocity.x = 0.0
			if _state_tick >= BANDAGE_TICKS:
				bandages -= 1
				heal(HEAL)
				_enter(State.FREE)
				_tick_free(frame)
		State.STUCK:
			_tick_stuck()
		State.HURT:
			move_body(0.12)
			if _state_tick >= HURT_TICKS and on_ground():
				_enter(State.FREE)
				_tick_free(frame)
		State.RECOIL:
			move_body(0.14)
			if _state_tick >= RECOIL_TICKS and on_ground():
				_enter(State.FREE)
				_tick_free(frame)
		State.GRABBED:
			_tick_grabbed(frame)
		State.KNOCKED_OUT:
			move_body(0.12)
	_show()


func can_be_attacked() -> bool:
	return safe_ticks == 0 and state not in [State.HURT, State.GRABBED, State.KNOCKED_OUT, State.PARRIED, State.SPECIAL_KILL, State.SCENE]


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
## one loose hit too many. Never a drop kick, because he pays for it with a fall.
func is_stale() -> bool:
	if move.falls_down:
		return false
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
	return are_zombies_used_to_him() and not move.is_air and move.id != HeroMoves.AXE_KICK_FREE and not is_real_combo()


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


func parry_window() -> int:
	return GLOVE_WINDOW if GLOVES in armor else PARRY_WINDOW


func _wear_gloves_out() -> void:
	strikes_back = true
	glove_uses -= 1
	if glove_uses <= 0:
		armor.erase(GLOVES)
		gloves_torn.emit()
	gloves_worn.emit(glove_uses)


## Knocks an attack aside if the timing is right, whichever side it comes from.
## One good parry also stops the other attacks that land right after it.
func try_parry(from_x: float) -> bool:
	if state != State.PARRIED and (state != State.PARRY or _state_tick >= parry_window()):
		return false
	if state == State.PARRY and GLOVES in armor:
		_wear_gloves_out()
	if from_x != position.x:
		facing = 1 if from_x > position.x else -1
	hitstop = PARRY_FREEZE
	if state == State.PARRY:
		_fill_ko(CoachMoves.KO_FOR_PARRY)
	# It caught them off guard, so every attack works again.
	_loose_hits = 0
	_recent.clear()
	_free_parry_ticks = PARRY_FREE_TICKS
	velocity = Vector2(0.0, 0.0 if on_ground() else PARRY_LIFT)
	_enter(State.PARRIED)
	parried.emit(position + Vector2(9 * facing, -24))
	return true


## His own attack is knocked aside. He has time to parry what comes next.
func get_parried(away: int) -> void:
	_chain_hits = 0
	facing = -away
	hitstop = RECOIL_FREEZE
	velocity = Vector2(1.5 * away, 0.0 if on_ground() else -1.2)
	_enter(State.RECOIL)


## Lets a blow or a throw go past him while he slips. Not fire or spikes.
func try_slip(from: Node) -> bool:
	if state != State.ATTACK or move.dodges == Vector2i.ZERO:
		return false
	# The same blow can't come back at him while he answers it.
	if from in _slipped_past:
		return true
	var is_countering := move.finishes == "" and move.hit != null
	if move_tick < move.dodges.x or move_tick >= move.dodges.y or is_countering and _slipped_past.is_empty():
		return false
	if _slipped_past.is_empty():
		hitstop = SLIP_FREEZE
		if move.finishes != "":
			power += 1.0
		slipped.emit(position + Vector2(0, -30))
	_slipped_past.append(from)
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
	_wish_ticks = 0
	_fill_ko(damage * CoachMoves.KO_FOR_DAMAGE)
	if _is_armored():
		safe_ticks = CoachMoves.ARMOR_SAFE
		flash()
		shook_off.emit(position + Vector2(4 * facing, -20))
		lose_health(damage)
		return true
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


func can_special_kill() -> bool:
	return prey != null and state in [State.FREE, State.AIM]


func _start_special_kill() -> void:
	velocity = Vector2.ZERO
	safe_ticks = 0
	if prey.position.x != position.x:
		facing = 1 if prey.position.x > position.x else -1
	_enter(State.SPECIAL_KILL)
	special_kill_started.emit(prey)


## While a scene plays he only does what the scene shows.
func start_scene() -> void:
	velocity = Vector2.ZERO
	safe_ticks = 0
	_enter(State.SCENE)


func show_scene(cel: Cel) -> void:
	modulate.a = 1.0
	_show_holding(cel)


func end_scene() -> void:
	# The presses made during the scene are gone.
	history.forget_presses()
	history.forget_button("pickup")
	_enter(State.FREE)


## For a scene where he just stands there, with his weapons where they hang.
func show_standing(cel: Cel) -> void:
	modulate.a = 1.0
	_show_body(cel)


func show_special_kill(cel: Cel) -> void:
	modulate.a = 1.0
	_show_body(cel)


func earn_bandage() -> void:
	bandages += 1
	bandage_earned.emit()


func end_special_kill() -> void:
	position.y = 0.0
	safe_ticks = SAFE_AFTER_KILL
	# Pressing E twice must not also pick something up.
	history.forget_button("pickup")
	_enter(State.FREE)


func get_grabbed(zombie: Zombie) -> bool:
	if not can_be_attacked() or not on_ground() or _is_armored():
		return false
	_grabber = zombie
	_wish_ticks = 0
	_chain_hits = 0
	# A hit freeze must not swallow the first presses of the struggle.
	hitstop = 0
	struggle = 0.0
	velocity = Vector2.ZERO
	facing = -zombie.facing
	history.forget_presses()
	_enter(State.GRABBED)
	return true


## The grab ends without breaking free, because a blow follows.
func let_go() -> void:
	_grabber = null
	safe_ticks = 0
	_enter(State.FREE)


## Returns false when there is nothing to heal.
func heal(amount: int) -> bool:
	if health >= MAX_HEALTH or state == State.KNOCKED_OUT:
		return false
	health = mini(health + amount, MAX_HEALTH)
	health_changed.emit(health)
	return true


func lose_health(amount: int) -> void:
	if JACKET in armor:
		_owed_damage += amount * JACKET_SHARE
		amount = floori(_owed_damage)
		_owed_damage -= amount
	health = maxi(health - amount, 0)
	health_changed.emit(health)
	if health == 0 and state != State.KNOCKED_OUT:
		velocity = Vector2(-1.2 * facing, -2.4)
		if _grabber:
			_grabber.release()
			_grabber = null
		_enter(State.KNOCKED_OUT)


## The blow that is landing now. A burst ends with a different one.
func current_hit() -> Hit:
	return move.last_hit if move.last_hit and _beat == move.beats.size() - 1 else move.hit


func is_hitting() -> bool:
	if state == State.ATTACK and not move.beats.is_empty() and move.beat_at(move_tick) < 0:
		return false
	return state == State.ATTACK and hitstop == 0 and move.hit != null and move.is_active_at(move_tick)


func hit_box() -> Rect2:
	var box := current_hit().box
	if facing < 0:
		box.position.x = -box.end.x
	box.position += position
	return box


func can_hit(target: Fighter) -> bool:
	return target not in _hit_targets and not (_contact and move.hit.one_target)


## A hit with Sparda's Sword stops everyone, not only him and the zombie.
func stops_the_fight() -> bool:
	return state == State.ATTACK and hitstop > 0 and (has_sparda and SpardaMoves.uses_sword(move) or move.hit != null and move.hit.is_knockout)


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
		if not _is_stale:
			_fill_ko(CoachMoves.ko_for(move, _chain_step))
		_ko_at_stake = false
	_contact = true
	_contact_tick = move_tick
	hitstop = Zombie.SHRUG_FREEZE if _is_stale else current_hit().hitstop
	if move.rebound != Vector2.ZERO:
		velocity = Vector2(-move.rebound.x * facing, move.rebound.y)


## The weapon in use, or null.
func held_weapon() -> CarriedWeapon:
	if gun == null and not has_axe:
		return null
	var weapon := CarriedWeapon.of_gun(gun) if gun else CarriedWeapon.of_axe(_axe_wear, _axe_hits)
	weapon.slot = _slot
	return weapon


## Everything he carries, the weapon in use first.
func weapons() -> Array[CarriedWeapon]:
	var all: Array[CarriedWeapon] = []
	if held_weapon():
		all.append(held_weapon())
	all.append_array(stowed)
	return all


## Every place for a weapon: the one on his back, then the small ones. Null is
## an empty place. A weapon stays in its place while he uses it.
func weapon_places() -> Array[CarriedWeapon]:
	var places: Array[CarriedWeapon] = []
	places.resize(1 + small_room())
	for weapon in weapons():
		var at := 0 if weapon.is_big() else 1 + weapon.slot
		if places[at] and not weapon.is_big():
			at = places.find(null, 1)
		places[at] = weapon
	return places


func carries_axe() -> bool:
	return has_axe or stowed.any(func(weapon: CarriedWeapon) -> bool: return weapon.gun == null)


func small_room() -> int:
	return SMALL_ROOM + (PANTS_ROOM if PANTS in armor else 0)


func give_everything_away() -> void:
	stowed.clear()
	armor.clear()
	_wish_ticks = 0
	_let_go()


## Costs everything he carries and wears.
func take_sparda() -> void:
	give_everything_away()
	has_sparda = true
	sparda_taken.emit()


## The old coach's gloves. They cost the same, and his fists are all he has left.
func take_coach_gloves() -> void:
	give_everything_away()
	has_coach = true
	ko = 0.0
	walk_share = CoachMoves.WALK_SHARE
	coached.emit()
	ko_changed.emit(0.0)


## True while he is someone else, who needs no weapons and no armor.
func is_transformed() -> bool:
	return has_sparda or has_coach


func is_ko_full() -> bool:
	return has_coach and ko >= CoachMoves.KO_FULL


func _fill_ko(amount: float) -> void:
	if not has_coach or amount <= 0.0 or _ko_at_stake:
		return
	ko = minf(ko + amount, CoachMoves.KO_FULL)
	ko_changed.emit(ko / CoachMoves.KO_FULL)


func _is_armored() -> bool:
	return state == State.ATTACK and move.is_armored and not _contact and move_tick < move.startup_ticks() + Cel.length_of(move.active)


func wear(id: String) -> void:
	if is_transformed():
		return
	if id not in armor:
		armor.append(id)
	if id == GLOVES:
		glove_uses = GLOVE_LIFE
		gloves_worn.emit(glove_uses)


## Puts the weapon in use away and takes this one. Null leaves his hands empty.
func _equip(weapon: CarriedWeapon) -> void:
	var before := held_weapon()
	if before:
		stowed.append(before)
	_let_go()
	if weapon == null:
		return
	stowed.erase(weapon)
	_slot = weapon.slot
	gun = weapon.gun
	has_axe = gun == null
	if gun:
		_load_gun()
		bullets_changed.emit(gun)
		return
	_axe_in_hands = true
	_axe_idle_ticks = 0
	_axe_hits = weapon.axe_blood
	_axe_wear = weapon.axe_wear
	axe_worn.emit(AXE_LIFE - _axe_wear)


func _let_go() -> void:
	if has_axe:
		axe_stowed.emit()
	gun = null
	has_axe = false
	bullets_changed.emit(null)


## One big weapon, and as many small ones as his hips and pants hold. What
## doesn't fit is dropped, first of all the one in use.
func _take(weapon: CarriedWeapon) -> void:
	_wish_ticks = 0
	_break_worn_axe()
	var same := weapons().filter(func(other: CarriedWeapon) -> bool: return other.is_big() == weapon.is_big())
	if same.size() >= (1 if weapon.is_big() else small_room()):
		weapon.slot = same[0].slot
		drop(same[0])
	elif not weapon.is_big():
		weapon.slot = weapon_places().find(null, 1) - 1
	_equip(weapon)


## `weapon` is one from weapons().
func drop(weapon: CarriedWeapon) -> void:
	if weapon in stowed:
		stowed.erase(weapon)
	else:
		_let_go()
	weapon_dropped.emit(weapon)


## Something picked in the bag. It happens as soon as his hands are free.
func wish(action: Callable) -> void:
	_wish = action
	_wish_ticks = WISH_TICKS


func bandaged_share() -> float:
	return float(_state_tick) / BANDAGE_TICKS


## True when no move is under way, so nothing is cut short.
func is_at_rest() -> bool:
	return state == State.FREE


## Him with everything he wears and carries, for a menu.
func draw_look(canvas: CanvasItem, cel: Cel) -> void:
	_draw_all(canvas, cel, _on_body(cel, false))


func use_bandage() -> void:
	if bandages > 0 and health < MAX_HEALTH:
		_enter(State.BANDAGE)


func swap_to(weapon: CarriedWeapon) -> void:
	if weapon and weapon not in stowed:
		return
	_wish_ticks = 0
	_swap_to = weapon
	_enter(State.SWAP)
	_axe_in_hands = false
	if held_weapon() == null:
		_equip(weapon)
		_state_tick = PUT_AWAY_TICKS


## The next weapon, or his bare hands if all he has is the axe.
func _swap_to_next() -> bool:
	if stowed.is_empty() and not has_axe:
		return false
	swap_to(_next_weapon())
	return true


## The one in the next place that isn't empty.
func _next_weapon() -> CarriedWeapon:
	var places := weapon_places()
	var from := -1
	for i in places.size():
		if places[i] and places[i] not in stowed:
			from = i
	for i in places.size():
		var next := places[(from + 1 + i) % places.size()]
		if next in stowed:
			return next
	return null


func _tick_swap(frame: InputFrame) -> void:
	velocity.x = 0.0
	if _state_tick == PUT_AWAY_TICKS:
		_equip(_swap_to)
	if _state_tick >= SWAP_TICKS or _state_tick >= PUT_AWAY_TICKS and _swap_to == null:
		_enter(State.FREE)
		_tick_free(frame)


func _load_gun() -> void:
	if gun == null:
		return
	var was_empty := gun.bullets == 0
	var taken := gun.load_from(bag_bullets)
	if taken > 0:
		if was_empty:
			_reload_left = RELOAD_TICKS
		bag_bullets -= taken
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
	_loose_hits = 0 if is_real_combo() else _loose_hits + 1


func _forget_loose_hits() -> void:
	if _loose_hits == 0:
		return
	_loose_ticks += 1
	if _loose_ticks >= LOOSE_MEMORY:
		_loose_ticks = 0
		_loose_hits -= 1


func is_real_combo() -> bool:
	return _chain_step >= REAL_CHAIN - 1 or HeroMoves.is_motion(move)


func _wants_to_aim(frame: InputFrame) -> bool:
	return gun != null and "shoot" in frame.held


func _start_aiming(frame: InputFrame) -> void:
	_forget_old_chain()
	facing = _aim(frame)
	aim_step = 0
	_aim_turn_ticks = 0
	_shot_ticks = maxi(AIM_RAISE_TICKS, _reload_left)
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
	if _shot_ticks == 0 and _throw_used_up_gun_away():
		_enter(State.FREE)
		_tick_free(frame)
		return
	if frame.direction.x != 0:
		facing = frame.direction.x
	_turn_gun(-frame.direction.y)
	if _shot_ticks > 0:
		return
	if not _wants_to_aim(frame) or _wish_ticks > 0:
		_enter(State.FREE)
		_tick_free(frame)
		return
	for press in history.waiting_presses(BUFFER):
		if press.button == "attack_a":
			history.consume(press)
			_pull_trigger()
			return
		if (press.button in ["jump", "parry", "switch"] or press.button == "pickup" and prey) and _act_on(press, frame, null):
			history.consume(press)
			return


func _throw_used_up_gun_away() -> bool:
	if gun == null or not gun.is_used_up():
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
	if gun.bullets == 0 and gun.bullet_cost > 0 and bag_bullets >= gun.bullet_cost:
		_load_gun()
		_shot_ticks = _reload_left
		return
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
	if _wish_ticks > 0:
		_wish_ticks = 0
		_wish.call()
		if state != State.FREE:
			return
	if _wants_to_aim(frame):
		_start_aiming(frame)
		return
	if _start_haymaker(frame):
		return
	if _act(frame, BUFFER, _chain_from if _chain_ticks > 0 else null):
		return
	if frame.direction.x != 0:
		facing = frame.direction.x
	velocity.x = 0.0 if frame.direction.y > 0 else frame.direction.x * WALK_SPEED * walk_share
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
		var attack := HeroMoves.named(HeroMoves.FALLING_CHOP if chops else CoachMoves.IN_AIR if has_coach else "drop_kick")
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
	if _start_counter(frame) or _start_haymaker(frame):
		return
	if move.id == HeroMoves.HAYMAKER:
		_tick_charge(frame)
		return
	if not move.beats.is_empty():
		_tick_burst()
	if _contact and on_ground() and _is_burst_over() and _act(frame, CANCEL_BUFFER, move):
		return
	if _upgrade_to_special():
		return
	move_tick += 1
	if move_tick == move.startup_ticks():
		velocity = Vector2(move.leap.x * facing, move.leap.y)
	if move.glide > 0.0:
		_glide()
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
	if press.button == "parry" and _can_slip(press):
		if cancelling and move.is_special:
			return false
		_start(HeroMoves.named(HeroMoves.SLIP), _aim(frame))
		_picked_way = frame.direction.x != 0
		return true
	if press.button == "parry":
		return not cancelling and _start_parry(frame)
	# Only between moves, or random pressing earns bandages.
	if press.button == "pickup" and prey and not cancelling:
		_start_special_kill()
		return true
	if press.button == "pickup":
		if cancelling:
			return false
		if gun_in_reach:
			_take(CarriedWeapon.of_gun(gun_in_reach))
			gun_picked_up.emit()
			return true
		if axe_in_reach == null:
			return false
		var axe := axe_in_reach
		axe_picked_up.emit()
		_take(CarriedWeapon.of_axe(axe.wear, axe.blood))
		return true
	if press.button == "switch":
		return not cancelling and _swap_to_next()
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
	elif has_sparda:
		next = SpardaMoves.INSTEAD_OF.get(next, next)
	elif has_coach:
		next = CoachMoves.INSTEAD_OF.get(next, next)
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


func _tick_charge(frame: InputFrame) -> void:
	_charge += KNOCKOUT_CHARGE if _is_knockout else 1
	var level := 0
	for from in CHARGE_LEVELS:
		level += int(_charge >= from)
	if level > _charge_level:
		_charge_level = level
		flash(Color(3, 1.4, 1.2))
	if frame.direction.x != 0:
		facing = frame.direction.x
	velocity.x = frame.direction.x * CHARGE_WALK
	move_body()
	var lets_go := "attack_a" not in frame.held and _charge >= LEAST_CHARGE
	if _is_knockout:
		lets_go = _charge_level == CHARGE_LEVELS.size()
	if not lets_go and _charge < MOST_CHARGE:
		return
	var chain := _chain_hits
	var harder := power
	_start(HeroMoves.named(HeroMoves.KNOCKOUT if _is_knockout else "haymaker_%d" % (_charge_level + 1)), facing)
	_command = HeroMoves.HAYMAKER
	_chain_hits = chain
	power = harder


## Every punch of a burst can hit again, and pressing S keeps it going.
func _tick_burst() -> void:
	for press in history.waiting_presses(BUFFER):
		if press.button == "attack_a" and move_tick < move.loop_end and press.tick > history.now - move_tick - 1:
			history.consume(press)
			_more_punches = mini(_more_punches + 1, MORE_PUNCHES)
			break
	if move_tick == move.loop_end - 1 and _more_punches > 0 and _contact and not _is_stale and _pairs_added < MORE_PUNCHES:
		_more_punches -= 1
		_pairs_added += 1
		move_tick -= move.loop_ticks
	var beat := move.beat_at(move_tick + 1)
	if beat >= 0:
		_beat = beat
		_hit_targets.clear()


func _is_burst_over() -> bool:
	return move.beats.is_empty() or move_tick >= move.startup_ticks() + move.beats[-1]


## Low and fast along the ground, through whoever stands there.
func _glide() -> void:
	if move_tick == GLIDE_FROM:
		_weaves_behind = in_reach if move.gets_behind else null
		if _weaves_behind and (_weaves_behind.position.x - position.x) * facing < 0.0:
			# Nobody in front, so he goes for the one behind him, unless the
			# player is steering him away.
			if _picked_way:
				_weaves_behind = null
			else:
				facing = -facing
		_glide_speed = move.glide / move.glide_ticks
	var is_gliding := move_tick >= GLIDE_FROM and move_tick < GLIDE_FROM + move.glide_ticks
	if is_gliding and _weaves_behind:
		# Zombies step forward with a punch, so he keeps an eye on where it is.
		var left := (_weaves_behind.position.x - position.x) * facing + BEHIND
		_glide_speed = clampf(left / (GLIDE_FROM + move.glide_ticks - move_tick), 0.0, FASTEST_GLIDE)
	velocity.x = _glide_speed * facing if is_gliding else 0.0
	if is_gliding:
		_echoes.push_front({"at": position, "cel": move.cel_at(move_tick), "facing": facing})
		if _echoes.size() > ECHOES:
			_echoes.pop_back()
	if move_tick == GLIDE_FROM + move.glide_ticks and _weaves_behind and (_weaves_behind.position.x - position.x) * facing < 0.0:
		facing = -facing


func is_gliding() -> bool:
	return state == State.ATTACK and move.glide > 0.0 and move_tick < GLIDE_FROM + move.glide_ticks + 2


func _draw() -> void:
	if state != State.ATTACK or move.glide == 0.0:
		_echoes.clear()
	for i in _echoes.size():
		var echo := _echoes[i]
		draw_set_transform(echo["at"] - position, 0.0, Vector2(echo["facing"], 1))
		var cel: Cel = echo["cel"]
		var size := Vector2(cel.size, cel.size)
		draw_texture_rect_region(cel.sheet, Rect2(Vector2(-cel.middle, -cel.size), size), Rect2(Vector2(cel.column, cel.row) * cel.size, size), Color(2.2, 0.5, 0.5, 0.55 - i * 0.1))
	super()


func _can_slip(press: InputHistory.Press) -> bool:
	# Letting go of Down a moment before the button still counts.
	var is_ducking := range(4).any(func(ago: int) -> bool: return history.held_down_at(press.tick - ago))
	return is_ducking and HeroMoves.SLIP in skills.specials and _has_bare_hands() and on_ground()


func _has_bare_hands() -> bool:
	return not is_transformed() and not _can_swing()


## Holding the punch button, at once or after the punch it started.
func _start_haymaker(frame: InputFrame) -> bool:
	if _hold_ticks < HOLD_TICKS or not _has_bare_hands() or not HeroMoves.HAYMAKER in skills.specials or not on_ground():
		return false
	if state == State.ATTACK and (move.is_special or move_tick < move.startup_ticks() + Cel.length_of(move.active)):
		return false
	# Once for each time he holds it.
	_hold_ticks = -100000
	history.forget_button("attack_a")
	var ends_chain := _chain_hits >= FINISHER_CHAIN
	_start(HeroMoves.named(HeroMoves.HAYMAKER), _aim(frame))
	_is_knockout = ends_chain
	if ends_chain:
		power += FINISHER_POWER * mini(_chain_hits, FINISHER_MAX_CHAIN)
	return true


func _start_counter(frame: InputFrame) -> bool:
	if move.counter == "" or move_tick < COUNTER_FROM:
		return false
	for press in history.waiting_presses(CANCEL_BUFFER):
		if press.button != "attack_a":
			continue
		history.consume(press)
		var past := _slipped_past.duplicate()
		var way := _aim(frame)
		if _weaves_behind:
			way = facing
		# A lunge carries the zombie past him, so he turns to where it went.
		if not past.is_empty() and past[-1] is Zombie and past[-1].position.x != position.x:
			way = 1 if past[-1].position.x > position.x else -1
		_start(HeroMoves.named(move.counter), way)
		_slipped_past = past
		if not past.is_empty():
			power = COUNTER_POWER
		return true
	return false


func _start_special(press: InputHistory.Press) -> bool:
	for special in CoachMoves.SPECIALS if has_coach else HeroMoves.SPECIALS:
		if special["button"] != press.button or HeroMoves.named(special["move"]).bare_hands and not _has_bare_hands():
			continue
		var found: InputHistory.MotionMatch
		if special["motion"] == "252":
			found = InputHistory.MotionMatch.new(facing) if history.match_double_down(press) else null
		elif special.get("either_way", false):
			found = history.match_motion_either_way(special["motion"], press)
		else:
			found = history.match_motion(special["motion"], press)
		if found and has_coach or found and skills.allows(special["move"], _with_finisher(HeroMoves.named(special["move"]))):
			_start(HeroMoves.named(special["move"]), found.facing)
			return true
	return false


## What this special turns into after a chain, or the special itself. The
## haymaker has to charge first.
func _with_finisher(special: Move) -> Move:
	if has_coach:
		return HeroMoves.named(special.finisher) if special.finisher != "" and is_ko_full() else special
	if special.finisher == "" or special.id == HeroMoves.HAYMAKER or _chain_hits < FINISHER_CHAIN:
		return special
	if has_sparda and special.sword_finisher != "":
		return HeroMoves.named(special.sword_finisher)
	if _can_swing() and special.axe_finisher != "":
		return HeroMoves.named(special.axe_finisher)
	return HeroMoves.named(special.finisher)


func _start(new_move: Move, new_facing: int) -> void:
	# The last swing shows its axe until the next move.
	_break_worn_axe()
	power = 1.0
	var finished := _with_finisher(new_move)
	if finished != new_move:
		new_move = finished
		power += FINISHER_POWER * mini(_chain_hits, FINISHER_MAX_CHAIN)
	_enter(State.ATTACK)
	move = new_move
	if has_coach and new_move.finishes != "":
		ko = 0.0
		ko_changed.emit(0.0)
		_ko_at_stake = true
	# A finisher gets stale together with its special.
	_command = new_move.finishes if new_move.finishes != "" else new_move.id
	_chain_step = 0
	move_tick = 0
	facing = new_facing
	_contact = false
	_hit_targets.clear()
	_slipped_past.clear()
	_charge = 0
	_charge_level = 0
	_is_knockout = false
	_more_punches = 0
	_pairs_added = 0
	_beat = 0
	if new_move.is_special or new_move.throws_axe():
		_last_press = null
	if not new_move.is_air:
		velocity = Vector2.ZERO
	_draw_axe_for(new_move)
	_sparda_ready_ticks = SpardaMoves.READY_TICKS if SpardaMoves.uses_sword(new_move) else 0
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
	if _ko_at_stake:
		# Nobody was there, so only part of it is gone.
		_ko_at_stake = false
		_fill_ko(CoachMoves.KO_AFTER_MISS)
	state = new_state
	_state_tick = 0


func _show() -> void:
	# Blink while nothing can touch the hero.
	modulate.a = 0.5 if safe_ticks > 0 and state != State.HURT and safe_ticks % 6 < 3 else 1.0
	match state:
		State.FREE:
			if _is_kneeling or history.held_down_at(history.now):
				_show_body(CoachMoves.crouch if has_coach else Cel.at(HeroMoves.crouch, _state_tick))
			elif velocity.x != 0.0:
				_show_body(Cel.at(CoachMoves.step if has_coach else HeroMoves.run, _state_tick, true))
			elif has_axe and _axe_in_hands:
				_show_putting_axe_away()
			elif has_sparda and _sparda_ready_ticks > 0:
				_sparda_ready_ticks -= 1
				_show_holding(SpardaMoves.ready_at(_sparda_ready_ticks))
			else:
				_show_body(Cel.at(CoachMoves.idle if has_coach else HeroMoves.idle, _state_tick, true))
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
			var missed_for := _state_tick - parry_window()
			if missed_for < 0:
				_show_body(Cel.at(HeroMoves.parry if on_ground() else HeroMoves.parry_in_air, _state_tick))
			else:
				_show_body(Cel.at(HeroMoves.parry_missed if on_ground() else HeroMoves.parry_missed_in_air, missed_for))
		State.PARRIED:
			_show_body(Cel.at(HeroMoves.parried if on_ground() else HeroMoves.parried_in_air, _state_tick))
		State.AIM:
			var aiming := HeroMoves.aim(aim_step)
			var held := _on_body(aiming, true)
			held.append(HeldCel.new(gun.drawing(aim_step)))
			show_cel(aiming, held)
		State.SWAP:
			_show_swap()
		State.BANDAGE:
			_show_body(Cel.at(HeroMoves.bandaging, _state_tick))
		State.STUCK:
			_jitter = 1.0 if _state_tick / 3 % 4 == 0 else 0.0
			_show_holding(HeroMoves.axe_stuck[0])
		State.RECOIL:
			_show_body(HeroMoves.flinch)
		State.HURT:
			_show_body(Cel.at(HeroMoves.hurt, _state_tick))
		State.GRABBED:
			_show_body(Cel.at(HeroMoves.struggle, _state_tick, true))
		State.KNOCKED_OUT:
			_show_body(Cel.at(HeroMoves.knocked_out, _state_tick))


## The old weapon goes back where it hangs, then the new one comes off.
func _show_swap() -> void:
	var steps := HeroMoves.drawing_steps(held_weapon())
	var step := 3 - _state_tick / PUT_AWAY_STEP
	if _state_tick >= PUT_AWAY_TICKS:
		step = (_state_tick - PUT_AWAY_TICKS) / DRAW_STEP
	step = clampi(step, 0, 3)
	if steps.is_empty():
		_show_body(HeroMoves.idle[0])
	else:
		show_cel(steps[step], _on_body(steps[step], step > 0))


func _show_attack() -> void:
	if move.id == HeroMoves.HAYMAKER:
		_jitter = float(_charge / 2 % 2) if _charge_level == CHARGE_LEVELS.size() else 0.0
		_show_body(HeroMoves.winding_up(_charge_level, _charge))
		return
	if move_tick < _axe_draw_ticks / 2:
		show_cel(HeroMoves.axe_reach, _on_body(HeroMoves.axe_reach, false))
	elif move_tick < _axe_draw_ticks:
		_show_holding(HeroMoves.axe_lift)
	elif _contact and not move.after_hit.is_empty():
		_show_body(Cel.at(move.after_hit, move_tick - _contact_tick))
	else:
		_show_body(move.cel_at(move_tick))


## Stands ready for a moment, then lifts the axe over his shoulder.
func _show_putting_axe_away() -> void:
	_axe_idle_ticks += 1
	var lifting := _axe_idle_ticks - AXE_READY_TICKS
	if lifting < 0:
		_show_holding(HeroMoves.axe_ready)
	elif lifting < AXE_LIFT_TICKS:
		_show_holding(HeroMoves.axe_lift)
	elif lifting < AXE_LIFT_TICKS + AXE_LOWER_TICKS:
		_axe_slide = 4
		show_cel(HeroMoves.axe_reach, _on_body(HeroMoves.axe_reach, false))
	else:
		_axe_slide = 0
		show_cel(HeroMoves.axe_reach, _on_body(HeroMoves.axe_reach, false))
		if lifting >= AXE_LIFT_TICKS + AXE_LOWER_TICKS + AXE_LET_GO_TICKS:
			_axe_in_hands = false


## Any drawing. What he doesn't hold in it hangs on his body.
func _show_body(cel: Cel) -> void:
	if HeroMoves.has_weapon_drawn(cel):
		_show_holding(cel)
		return
	if _axe_in_hands:
		# On the move there is no time to put it away calmly.
		_axe_in_hands = false
		_axe_slide = 6
	_axe_slide = maxi(_axe_slide - 1, 0)
	show_cel(cel, _on_body(cel, false))


func _show_holding(cel: Cel) -> void:
	show_cel(cel, _on_body(cel, true))


## The big weapon on his back, and the small ones on his hips.
func _on_body(cel: Cel, hands_full: bool) -> Array[HeldCel]:
	var shown: Array[HeldCel] = []
	if has_sparda:
		if not hands_full:
			shown.append(SpardaMoves.on_back(cel))
		return shown
	var small := 0
	var carried := weapons()
	for i in carried.size():
		var weapon := carried[i]
		var in_hand := hands_full and i == 0 and (gun or has_axe)
		var part: HeldCel = null
		if not weapon.is_big():
			part = BodyPlaces.holster(cel, small, in_hand, weapon.gun.is_ray)
			small += 1
		elif not in_hand:
			part = _on_back(cel, weapon)
		if part:
			shown.append(part)
	return shown


func _on_back(cel: Cel, weapon: CarriedWeapon) -> HeldCel:
	if weapon.gun and not weapon.gun.is_bazooka:
		return BodyPlaces.rifle(cel)
	var back := BackAxe.for_drawing(cel)
	if weapon.gun:
		return HeldCel.new(weapon.gun.drawing(0), back.offset + BAZOOKA_AT, back.is_behind)
	return HeldCel.new(back.cel, back.offset + Vector2(0, -_axe_slide), back.is_behind)


func _sheets_for(cel: Cel) -> Array[Texture2D]:
	if has_sparda:
		return [SpardaMoves.DANTE.get(cel.sheet, cel.sheet)]
	if has_coach:
		return [CoachMoves.BOXER.get(cel.sheet, cel.sheet)]
	return HeroClothes.layers(cel.sheet, armor, _carries_big())


func _carries_big() -> bool:
	return weapons().any(func(weapon: CarriedWeapon) -> bool: return weapon.is_big())
