class_name Zombie
extends Fighter
## A zombie: walks up, lunges, grabs, takes hits and dies. It asks the Arena's
## permission to attack through `may_attack`, so a crowd takes turns.

enum State {
	IDLE, WALK,
	LUNGE_WINDUP, LUNGE, PRONE,
	GRAB_WINDUP, GRABBING, STUCK, RECOVER,
	STUNNED, AIRBORNE, DOWN, RISING, DYING, DEAD,
	SPIT_WINDUP, SPIT,
	SPECIAL_KILL,
	CHOP, SWING, CHARGE_WINDUP, CHARGE, SKID, IGNITING, KNEELING,
	FETCHING_HOSE, TAKING_HOSE, HIGH_LASH, LOW_LASH, LASSO, HAULING, PUNCH,
	BLOCK, PUNCH_WINDUP, STRAIGHT,
	SLIP, HOP, TAUNT, JAB, CROSS, BODY_BLOW, UPPERCUT, COUNTER, SWAT, LEAP, QUAKE,
}

const SHEET: Texture2D = preload("res://assets/Don's sprite animation/zombie1_1.png")
const NEW_SHEET: Texture2D = preload("res://assets/zombie/zombie_moves.png")
const CUT_SHEET: Texture2D = preload("res://assets/zombie/zombie_cut.png")
const KILLS: Texture2D = preload("res://assets/zombie/special_kills.png")
const HEADS: Texture2D = preload("res://assets/zombie/heads.png")
const CUT_FALL_SPEED := 5.0
const MAX_HEALTH := 60
const HEIGHT := 28.0
const SHRUG_FLASH := Color(5, 1.2, 0.6)
const PRONE_HEIGHT := 10.0
const DOWN_TICKS := 34
const SLIDE_FRICTION := 0.16
## After this many hits in the air it can't be hit again until it gets up.
const MAX_AIR_HITS := 4

const WALK_SPEED := 0.6
## Zombies waiting for a turn stop this far from the hero.
const WAIT_DISTANCE := 52.0
const LUNGE_RANGE := 44.0
const LUNGE_WINDUP_TICKS := 28
const LUNGE_TICKS := 14
const LUNGE_SPEED := 2.6
const LUNGE_DAMAGE := 10
const PRONE_TICKS := 40
const SPIN_TICKS := 32
const STUMBLE_TICKS := 26
## Zombies hurry toward a hero who is down or has the axe stuck.
const HURRY_SPEED := 1.1
const GRAB_RANGE := 17.0
const GRAB_WINDUP_TICKS := 24
const GRAB_COOLDOWN := 240
## Holding on, it bites for this much every so many ticks.
const BITE_DAMAGE := 2
const BITE_EVERY := 24
const STUCK_DISTANCE := 15.0
const LOOSE_STUN := 24
## A parry leaves it reeling this long, enough for a whole combo.
const PARRY_STUN := 60
const SHRUG_FREEZE := 3
## The grab after a shrug bites at once, however fast the player breaks free.
const ANSWER_DAMAGE := 6
const HOLD_DISTANCE := 9.0
const RECOVER_TICKS := 26
const FIRST_ATTACK_DELAY := 40
const ATTACK_DELAY := 80
## Each zombie waits a little longer than the last, so they don't move as one.
const DELAY_SPREAD := 19
const DEAD_TICKS := 70
## A zombie that turned to water keeps the combo going this long.
const WASHED_TICKS := 45
## A combo that leaves it at this much of its health or less makes it glow.
const GLOW_SHARE := 0.67
const GLOW_TICKS := 240
const GLOW_FADES := 60
const GLOW_COLOR := Color("ffc23d")
const GLOW_EDGES: Array[Vector2] = [
	Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]

static var _glow_look := _make_glow_look()
static var _idle: Array[Cel] = [_new(0, 0, 13), _new(0, 1, 11), _new(0, 2, 13), _new(0, 3, 11)]
static var _walk: Array[Cel] = [
	_old(0, 0, 9), _old(0, 1, 9), _old(0, 2, 9), _old(0, 3, 9), _old(0, 4, 9), _old(0, 5, 9)]
## Every other zombie limps, so a crowd doesn't move in step.
static var _limp: Array[Cel] = [
	_new(8, 0, 9), _new(8, 1, 8), _new(8, 2, 8), _new(8, 3, 7), _new(8, 4, 7), _new(8, 5, 8)]
## Crouching back means a lunge is coming, arms out means a grab.
static var _lunge_windup: Array[Cel] = [_new(1, 0, 7), _new(1, 1, 8), _new(1, 2, 13)]
static var _grab_windup: Array[Cel] = [_new(2, 0, 7), _new(2, 1, 8), _new(2, 2, 9)]
static var _lunge: Array[Cel] = [_old(3, 1, 4), _old(3, 2)]
static var _prone: Array[Cel] = [_old(3, 3, 5), _new(7, 0)]
static var _bite: Array[Cel] = [_new(3, 0, 8), _new(3, 1, 5), _new(3, 2, 9), _new(3, 3, 7)]
static var _recovering: Array[Cel] = [_new(2, 1, 8), _new(2, 0, 8), _new(0, 0)]
static var _hit_high: Array[Cel] = [_new(4, 0, 4), _new(4, 1, 11), _new(4, 2)]
static var _hit_low: Array[Cel] = [_new(5, 0, 4), _new(5, 1, 12), _new(5, 2)]
static var _thrown_back: Array[Cel] = [_old(5, 4, 8), _old(5, 3)]
static var _launched: Array[Cel] = [_new(6, 0, 6), _new(6, 1, 6), _new(6, 2, 6), _new(6, 3, 6)]
static var _down: Array[Cel] = [_new(7, 0)]
static var _rising: Array[Cel] = [_new(7, 0, 4), _new(7, 1, 3), _new(7, 2, 3), _new(7, 3, 3), _new(7, 4, 3)]
static var _collapse: Array[Cel] = [
	_old(4, 1, 7), _old(4, 2, 7), _old(4, 3, 7), _old(4, 4, 7), _old(4, 5, 7), _old(5, 0, 7)]
static var _collapsed: Array[Cel] = [_old(5, 1)]
static var _fall_back: Array[Cel] = [_new(9, 0, 4), _new(9, 1, 5), _new(9, 2, 5), _new(9, 3, 5), _new(9, 4, 5)]
static var _fallen_back: Array[Cel] = [_new(9, 5)]
static var _cut: Array[Cel] = [_half(0, 5), _half(1, 6), _half(2, 6), _half(3, 5), _half(4, 6), _half(5)]

## Off for a training partner, which stands still, never dies, and heals.
## Only during the tick in which it happened.
var was_parried := false
var fights_back := true
var state := State.IDLE
var health := MAX_HEALTH
var full_health := MAX_HEALTH
var standing_height := HEIGHT
## The hero can't push it aside by walking into it.
var is_heavy := false
## How much farther from the edges it stays than others, so all of it can be seen.
var edge_room := 0.0
## True while it slides from a shove and knocks others over.
var is_bowling := false
## Comes back once it reaches the edge of the screen.
var rebounds := false
var _spin_ticks := 0
var bowled_over: Array[Zombie] = []
## False until a zombie that spawned off the street has walked onto it.
var on_street := false
## True once it can be seen at the edge of the screen, just before it is on the street.
var in_view := false
var attack_delay := FIRST_ATTACK_DELAY
var grab_delay := 0
var _state_tick := 0
var _stun_left := 0
var _air_hits := 0
var _spread := 0
var _limps := false
var _reaction := _hit_high
## Heavy blows knock it over backward, light ones make it crumple.
var _falls_back := false
## Attacking because the player repeated a move.
var _is_answering := false
var is_cut := false
var is_washed := false
## Ticks since a cut zombie reached the ground, where the halves come apart.
var _cut_ticks := 0
var _glow_left := 0
var _glow := Node2D.new()
## What is left of it after a special kill.
var _corpse: Cel
var _head: Array[HeldCel] = []


func _init() -> void:
	super()
	_glow.material = _glow_look
	_glow.show_behind_parent = true
	_glow.visible = false
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


func set_order(index: int) -> void:
	_spread = index % 4 * DELAY_SPREAD
	attack_delay += _spread
	_limps = index % 2 == 1


func can_be_hit() -> bool:
	if not in_view or is_cut:
		return false
	match state:
		State.AIRBORNE:
			return _air_hits < MAX_AIR_HITS
		State.DOWN, State.RISING, State.GRABBING, State.STUCK, State.DYING, State.DEAD, State.SPECIAL_KILL:
			return false
	return true


## Fills a drawing with one color, so copies around the zombie become an outline.
static func _make_glow_look() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform vec4 glow : source_color;
varying float strength;
void vertex() { strength = COLOR.a; }
void fragment() { COLOR = vec4(glow.rgb, step(0.5, texture(TEXTURE, UV).a) * strength); }
"""
	var look := ShaderMaterial.new()
	look.shader = shader
	look.set_shader_parameter("glow", GLOW_COLOR)
	return look


func can_start_glowing() -> bool:
	return is_alive() and health <= full_health * GLOW_SHARE


func start_glowing() -> void:
	_glow_left = GLOW_TICKS


func is_glowing() -> bool:
	return _glow_left > 0 and is_alive()


## On its feet, so the hero can get hold of it.
func is_open_to_special_kill() -> bool:
	return is_glowing() and in_view and on_ground() and is_standing()


func start_special_kill() -> void:
	health = 0
	hitstop = 0
	_jitter = 0.0
	velocity = Vector2.ZERO
	_is_answering = false
	_enter(State.SPECIAL_KILL)


func show_special_kill(cel: Cel, head: HeldCel) -> void:
	_corpse = cel
	_head.clear()
	if head:
		_head.append(head)
	show_cel(_corpse, _head)


func end_special_kill() -> void:
	position.y = 0.0
	z_index = 0
	_enter(State.DEAD)


func is_reeling() -> bool:
	if is_washed and _state_tick < WASHED_TICKS:
		return true
	return state in [State.STUNNED, State.AIRBORNE, State.DOWN, State.STUCK, State.DYING]


## Busy with an attack, and so using up one of the crowd's turns.
func is_attacking() -> bool:
	return state in [State.LUNGE_WINDUP, State.LUNGE, State.GRAB_WINDUP, State.GRABBING]


func is_standing() -> bool:
	return state in [State.IDLE, State.WALK, State.LUNGE_WINDUP, State.GRAB_WINDUP, State.RECOVER, State.STUNNED]


func is_alive() -> bool:
	return health > 0


func is_gone() -> bool:
	return state == State.DEAD and _state_tick >= DEAD_TICKS


func is_striking() -> bool:
	return state == State.LUNGE and hitstop == 0


func strike_box() -> Rect2:
	return Rect2(position.x + (0.0 if facing > 0 else -15.0), position.y - 26.0, 15.0, 18.0)


func strike_damage() -> int:
	return LUNGE_DAMAGE


## Returns false when the hero can't be hit now.
func strike(hero: Hero, freeze: int) -> bool:
	return hero.take_hit(strike_damage(), facing, freeze)


func on_strike_landed(freeze: int) -> void:
	hitstop = freeze
	velocity.x = 0.0
	_enter(State.RECOVER)


## The hero broke free.
func shake_off(away: int) -> void:
	grab_delay = GRAB_COOLDOWN
	velocity = Vector2(2.6 * away, 0)
	facing = -away
	_stun_left = 50
	_reaction = _thrown_back
	_enter(State.STUNNED)


## The hero knocked its attack aside.
func get_parried(away: int) -> void:
	was_parried = true
	hitstop = Hero.PARRY_FREEZE
	facing = -away
	velocity = Vector2(0.8 * away, 0)
	_is_answering = false
	_stun_left = PARRY_STUN
	_reaction = _hit_high
	_enter(State.STUNNED)


## Its lunge went past him: it stops in front of him, open to his counter.
func stumble() -> void:
	if state != State.LUNGE:
		return
	velocity.x = 0.0
	_stun_left = STUMBLE_TICKS
	_reaction = _hit_high
	_enter(State.STUNNED)


## Lets go without being thrown back, for example when the hero is knocked out.
func release() -> void:
	if state == State.GRABBING:
		grab_delay = GRAB_COOLDOWN
		_enter(State.RECOVER)


## The axe holds this zombie up, dead or alive, until the hero kicks it off.
func get_stuck() -> void:
	velocity = Vector2.ZERO
	_reaction = _hit_high
	_enter(State.STUCK)


func come_loose() -> void:
	if state == State.STUCK:
		_stun_left = LOOSE_STUN
		_enter(State.STUNNED)


## The killing blow split it. In the air, that also drives it to the ground.
func cut_in_half() -> void:
	is_cut = true
	if on_ground():
		velocity = Vector2.ZERO
		_enter(State.DEAD)
	else:
		velocity = Vector2(0, CUT_FALL_SPEED)
		_enter(State.AIRBORNE)


## Turns to water on the spot. Only for one that was just killed.
func wash_away() -> void:
	is_washed = true
	velocity = Vector2.ZERO
	_enter(State.DEAD)


## Whether its guard stops a hit pushing toward `away`.
func blocks(_hit: Hit, _away: int) -> bool:
	return false


func block(_away: int) -> void:
	pass


## Whether it gets out of the way of a hit.
func slips(_hit: Hit) -> bool:
	return false


func slip(_hero: Hero, _hit: Hit) -> void:
	pass


## What a hit really does to it. 0 means that it bounces off.
func damage_from(_hit: Hit, damage: int) -> int:
	return damage


## `away` is 1 or -1, the side the hit pushes toward.
func take_hit(hit: Hit, damage: int, away: int) -> void:
	health = maxi(health - damage, 0 if fights_back else 1)
	hitstop = hit.hitstop
	facing = -away
	is_bowling = hit.bowls
	rebounds = hit.rebounds
	_spin_ticks = SPIN_TICKS if hit.spins else 0
	bowled_over.clear()
	flash()
	_reaction = _thrown_back if hit.bowls else (_hit_low if hit.low else _hit_high)
	_falls_back = hit.shake > 0.0
	var airborne := state == State.AIRBORNE
	if airborne or hit.launch != Vector2.ZERO:
		if airborne:
			_air_hits += 1
		var launch := hit.launch if hit.launch != Vector2.ZERO else Vector2(hit.push * 0.6, -2.6)
		velocity = Vector2(launch.x * away, launch.y)
		_enter(State.AIRBORNE)
		return
	velocity = Vector2(hit.push * away, 0)
	_stun_left = hit.stun
	_enter(State.STUNNED if is_alive() or is_bowling else State.DYING)


## A hit it saw coming: no damage and no stun. With `strikes_back`
## the zombie grabs or lunges right away.
func shrug_off(hero: Hero, strikes_back: bool) -> void:
	hitstop = SHRUG_FREEZE
	flash(SHRUG_FLASH)
	if state == State.AIRBORNE:
		_air_hits += 1
	elif is_alive() and not is_attacking() and state != State.PRONE:
		_recover()
		if strikes_back:
			_is_answering = true
			var in_reach := absf(hero.position.x - position.x) <= GRAB_RANGE
			_begin_attack(State.GRAB_WINDUP if in_reach else State.LUNGE_WINDUP)


func tick(hero: Hero, may_attack: bool, in_front: bool) -> void:
	_tick_glow()
	if state == State.SPECIAL_KILL:
		_flash = maxi(_flash - 1, 0)
		queue_redraw()
		return
	if tick_hitstop():
		# Shaking in place sells the impact while time is frozen.
		_jitter = 1.0 if hitstop % 2 == 0 else -1.0
		queue_redraw()
		return
	_state_tick += 1
	attack_delay = maxi(attack_delay - 1, 0)
	grab_delay = maxi(grab_delay - 1, 0)
	var landed := move_body(SLIDE_FRICTION)
	match state:
		State.IDLE, State.WALK:
			if fights_back:
				_hunt(hero, may_attack, in_front)
		State.LUNGE_WINDUP:
			_track(hero)
			if _state_tick >= LUNGE_WINDUP_TICKS:
				_enter(State.LUNGE)
				velocity.x = LUNGE_SPEED * facing
		State.LUNGE:
			velocity.x = LUNGE_SPEED * facing
			if _state_tick >= LUNGE_TICKS:
				_enter(State.PRONE)
		State.PRONE:
			if _state_tick >= PRONE_TICKS:
				_enter(State.RISING)
		State.GRAB_WINDUP:
			_track(hero)
			if _state_tick >= GRAB_WINDUP_TICKS:
				_try_grab(hero)
		State.GRABBING:
			_hold(hero)
		State.STUCK:
			position.x = move_toward(position.x, hero.position.x - STUCK_DISTANCE * facing, 2.0)
		State.RECOVER:
			if _state_tick >= RECOVER_TICKS:
				_recover()
		State.STUNNED:
			_stun_left -= 1
			if _spin_ticks > 0:
				_spin_ticks -= 1
				if _spin_ticks % 4 == 0:
					facing = -facing
			if _stun_left <= 0:
				if is_alive():
					_recover()
				else:
					_enter(State.DYING)
		State.AIRBORNE:
			if landed:
				velocity.x = 0.0
				_falls_back = true
				_enter(State.DOWN if is_alive() else State.DEAD)
		State.DOWN:
			if _state_tick >= DOWN_TICKS:
				_enter(State.RISING)
		State.RISING:
			if _state_tick >= Cel.length_of(_rising):
				_recover()
		State.DYING:
			if _state_tick >= Cel.length_of(_death()):
				_enter(State.DEAD)
		_:
			_tick_own_state()
	height = PRONE_HEIGHT if state == State.PRONE else standing_height
	_show()


## Being knocked about doesn't use up the glow, because nobody can grab it then.
func _tick_glow() -> void:
	if is_standing():
		_glow_left = maxi(_glow_left - 1, 0)
	_glow.visible = is_glowing()
	if _glow.visible:
		var beat := 5 if _glow_left < GLOW_FADES else 12
		_glow.modulate.a = 1.0 if _glow_left / beat % 2 == 0 else 0.45
		_glow.queue_redraw()


func _draw_glow() -> void:
	if _cel == null:
		return
	var flipped := (facing < 0) != _cel.mirrored
	for edge in GLOW_EDGES:
		_glow.draw_set_transform(edge + Vector2(_jitter, 0), 0.0, Vector2(-1 if flipped else 1, 1))
		_draw_cel(_glow, _cel, Vector2.ZERO)


func _hunt(hero: Hero, may_attack: bool, in_front: bool) -> void:
	var gap := hero.position.x - position.x
	var distance := absf(gap)
	if gap != 0.0:
		facing = 1 if gap > 0 else -1
	if not on_street:
		velocity.x = WALK_SPEED * facing
		if state != State.WALK:
			_enter(State.WALK)
		return
	if may_attack and (attack_delay == 0 or hero.is_recovering()):
		if distance <= GRAB_RANGE and grab_delay == 0:
			_begin_attack(State.GRAB_WINDUP)
			return
		if distance <= LUNGE_RANGE:
			_begin_attack(State.LUNGE_WINDUP)
			return
	var stop_at := GRAB_RANGE - 2.0 if in_front else WAIT_DISTANCE
	if distance > stop_at:
		velocity.x = (HURRY_SPEED if hero.is_exposed() else WALK_SPEED) * facing
		if state != State.WALK:
			_enter(State.WALK)
	else:
		velocity.x = 0.0
		if state != State.IDLE:
			_enter(State.IDLE)


## For kinds of zombies with states of their own.
func _tick_own_state() -> void:
	pass


func _show_own_state() -> void:
	pass


func _begin_attack(windup: State) -> void:
	velocity.x = 0.0
	attack_delay = ATTACK_DELAY + _spread
	_enter(windup)


## A zombie answering a repeated attack isn't fooled by the hero passing by.
func _track(hero: Hero) -> void:
	if _is_answering and hero.position.x != position.x:
		facing = 1 if hero.position.x > position.x else -1


func _try_grab(hero: Hero) -> void:
	var gap := hero.position.x - position.x
	var reached := absf(gap) <= GRAB_RANGE + 3.0 and (gap == 0.0 or signf(gap) == facing) and hero.on_ground()
	if reached and hero.try_parry(position.x):
		get_parried(-facing)
	elif reached and not hero.try_slip(self) and hero.get_grabbed(self):
		_enter(State.GRABBING)
		if _is_answering:
			hero.lose_health(ANSWER_DAMAGE)
	else:
		_enter(State.RECOVER)


func _hold(hero: Hero) -> void:
	position.x = move_toward(position.x, hero.position.x - HOLD_DISTANCE * facing, 2.0)
	if _state_tick % BITE_EVERY == 0:
		hero.lose_health(BITE_DAMAGE)


func _recover() -> void:
	_is_answering = false
	is_bowling = false
	_air_hits = 0
	if not fights_back:
		health = MAX_HEALTH
	_enter(State.IDLE)


func _enter(new_state: State) -> void:
	state = new_state
	_state_tick = 0


func _show() -> void:
	if state == State.DEAD:
		modulate.a = 0.0 if is_washed else clampf(2.0 - 2.0 * _state_tick / DEAD_TICKS, 0.0, 1.0)
	if _corpse:
		show_cel(_corpse, _head)
		return
	if is_cut:
		show_cel(Cel.at(_cut, _cut_ticks))
		if on_ground():
			_cut_ticks += 1
		return
	match state:
		State.IDLE:
			show_cel(Cel.at(_idle, _state_tick, true))
		State.WALK:
			show_cel(Cel.at(_limp if _limps else _walk, _state_tick, true))
		State.LUNGE_WINDUP:
			show_cel(Cel.at(_lunge_windup, _state_tick))
		State.GRAB_WINDUP:
			show_cel(Cel.at(_grab_windup, _state_tick))
		State.LUNGE:
			show_cel(Cel.at(_lunge, _state_tick))
		State.PRONE:
			show_cel(Cel.at(_prone, _state_tick))
		State.GRABBING:
			show_cel(Cel.at(_bite, _state_tick, true))
		State.RECOVER:
			show_cel(Cel.at(_recovering, _state_tick))
		State.STUNNED, State.STUCK:
			show_cel(Cel.at(_reaction, _state_tick))
		State.AIRBORNE:
			show_cel(Cel.at(_launched, _state_tick, true))
		State.DOWN:
			show_cel(Cel.at(_down, _state_tick))
		State.RISING:
			show_cel(Cel.at(_rising, _state_tick))
		State.DYING:
			show_cel(Cel.at(_death(), _state_tick))
		State.DEAD:
			show_cel(Cel.at(_fallen_back if _falls_back else _collapsed, 0))
		_:
			_show_own_state()


func _death() -> Array[Cel]:
	return _fall_back if _falls_back else _collapse


static func _old(row: int, column: int, ticks := 1) -> Cel:
	return Cel.new(SHEET, row, column, ticks)


static func _new(row: int, column: int, ticks := 1) -> Cel:
	return Cel.new(NEW_SHEET, row, column, ticks)


static func _half(column: int, ticks := 1) -> Cel:
	var cel := Cel.new(CUT_SHEET, 0, column, ticks)
	cel.size = 64
	cel.middle = 32
	return cel
