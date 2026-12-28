class_name Arena
extends Node2D
## Runs the fight one tick at a time. Everything that affects the outcome goes
## through step(), so tests can play exact inputs without a screen.

signal hit_landed(at: Vector2, hit: Hit)
signal combo_changed(hits: int, damage: int)
signal axe_stuck(at: Vector2)
signal hero_hurt(at: Vector2)
signal zombie_cut(at: Vector2)
## A zombie took no notice, because the player keeps repeating one attack.
signal hit_shrugged_off(at: Vector2)

## Fighters stay this far inside the edges of the screen or street.
const EDGE := 12.0
## Each hit after the second does 10% less, down to 40%.
const DAMAGE_FALLOFF := 0.1
const MIN_DAMAGE_SCALE := 0.4
const CROWD_STATES: Array[Zombie.State] = [Zombie.State.IDLE, Zombie.State.WALK]
const PUSH_ZOMBIE := 1.0
const PUSH_HERO := 3.0
const MIN_BOWL_SPEED := 1.0
## Only this many zombies attack at once. The rest wait their turn.
const MAX_ATTACKERS := 2
const STRIKE_FREEZE := 7
## Standing zombies keep this far apart, moving at most this much per tick.
## No zombie starts an attack this soon after the axe sticks, so a quick kick
## always gets the hero out in time.
const STUCK_MERCY := 45
## Where the axe head sits in a zombie, from the hero's feet, facing right.
const STUCK_AT := Vector2(12, -22)
const CROWD_SPACING := 14.0
const CROWD_PUSH := 0.4

var hero := Hero.new()
var zombies: Array[Zombie] = []
var axes: Array[AxePickup] = []
var bandages: Array[BandagePickup] = []
var thrown_axes: Array[ThrownAxe] = []
var acids: Array[Acid] = []
var combo_hits := 0
var combo_damage := 0
var left_wall := EDGE
var right_wall := 600.0


func _init() -> void:
	add_child(hero)
	hero.z_index = 1
	hero.axe_thrown.connect(_on_axe_thrown)
	hero.axe_picked_up.connect(_on_axe_picked_up)


func add_zombie(x: float) -> Zombie:
	return _add(Zombie.new(), x)


func add_spitter(x: float) -> Spitter:
	var spitter := Spitter.new()
	spitter.spat.connect(_on_spat)
	_add(spitter, x)
	return spitter


func _add(zombie: Zombie, x: float) -> Zombie:
	zombie.position.x = x
	zombie.facing = -1
	zombie.set_order(zombies.size())
	zombie.on_street = x >= left_wall and x <= right_wall
	zombie.in_view = zombie.on_street
	zombies.append(zombie)
	add_child(zombie)
	return zombie


func add_axe(x: float) -> AxePickup:
	var axe := AxePickup.new()
	axe.position.x = x
	axes.append(axe)
	add_child(axe)
	return axe


func add_bandage(x: float) -> BandagePickup:
	var bandage := BandagePickup.new()
	bandage.position.x = x
	bandages.append(bandage)
	add_child(bandage)
	return bandage


func step(frame: InputFrame) -> void:
	for axe in axes:
		axe.tick(hero)
	hero.axe_in_reach = axes.any(func(axe: AxePickup) -> bool: return axe.in_reach)
	hero.tick(frame)
	_tick_zombies()
	_spread_out_crowd()
	_push_bodies_apart()
	_land_hero_hits()
	_land_bowling_hits()
	_fly_axes()
	_use_bandages()
	_land_zombie_strikes()
	_fly_acid()
	_clear_the_dead()
	if combo_hits > 0 and not zombies.any(func(zombie: Zombie) -> bool: return zombie.is_reeling()):
		combo_hits = 0
		combo_damage = 0
		hero.end_combo()


func _tick_zombies() -> void:
	var attackers := 0
	var queue: Array[Zombie] = []
	for zombie in zombies:
		attackers += int(zombie.is_attacking())
		if zombie.is_alive() and not zombie is Spitter:
			queue.append(zombie)
	queue.sort_custom(func(a: Zombie, b: Zombie) -> bool: return _distance(a) < _distance(b))
	for zombie in zombies:
		var was_attacking := zombie.is_attacking()
		var may_attack := attackers < MAX_ATTACKERS and hero.can_be_attacked()
		var place := queue.find(zombie)
		zombie.tick(hero, may_attack, place >= 0 and place < MAX_ATTACKERS)
		attackers += int(zombie.is_attacking()) - int(was_attacking)


func _fly_axes() -> void:
	for i in range(thrown_axes.size() - 1, -1, -1):
		var axe := thrown_axes[i]
		axe.tick()
		var target: Zombie = null
		for zombie in zombies:
			if zombie.is_alive() and zombie.can_be_hit() and axe.hit_box().intersects(zombie.body_box()):
				if target == null or _distance(zombie) < _distance(target):
					target = zombie
		if target:
			_apply(HeroMoves.thrown_axe_hit, target, axe.direction)
			axe.done = true
		if axe.done:
			thrown_axes.remove_at(i)
			axe.queue_free()


func _use_bandages() -> void:
	for i in range(bandages.size() - 1, -1, -1):
		var bandage := bandages[i]
		bandage.tick()
		if bandage.is_touching(hero) and hero.heal(BandagePickup.HEAL):
			bandages.remove_at(i)
			bandage.queue_free()


func _on_axe_thrown() -> void:
	var axe := ThrownAxe.new(hero.position, hero.facing)
	thrown_axes.append(axe)
	add_child(axe)


func _on_axe_picked_up() -> void:
	for axe in axes:
		if axe.in_reach:
			axes.erase(axe)
			axe.queue_free()
			return


func _land_zombie_strikes() -> void:
	for zombie in zombies:
		if zombie.is_striking() and zombie.strike_box().intersects(hero.body_box()):
			if hero.try_parry(zombie.position.x):
				zombie.get_parried(-zombie.facing)
			elif hero.take_hit(Zombie.LUNGE_DAMAGE, zombie.facing, STRIKE_FREEZE):
				zombie.on_strike_landed(STRIKE_FREEZE)
				hero_hurt.emit(hero.position + Vector2(0, -18))


func _on_spat(from: Vector2, direction: int) -> void:
	var acid := Acid.new(from, direction)
	acids.append(acid)
	add_child(acid)


func _fly_acid() -> void:
	for i in range(acids.size() - 1, -1, -1):
		var acid := acids[i]
		acid.tick()
		if acid.is_gone():
			acids.remove_at(i)
			acid.queue_free()
		elif acid.is_returned and not acid.is_splashing:
			_hit_with_acid(acid)
		elif not acid.is_splashing and acid.box().intersects(hero.body_box()):
			if hero.try_parry(acid.position.x - acid.direction * 20.0):
				acid.send_back(hero.facing)
			elif hero.take_hit(Acid.DAMAGE, acid.direction, STRIKE_FREEZE):
				acid.splash()
				hero_hurt.emit(acid.position)


func _hit_with_acid(acid: Acid) -> void:
	for zombie in zombies:
		if zombie.is_alive() and zombie.can_be_hit() and acid.box().intersects(zombie.body_box()):
			_apply(HeroMoves.acid_kill if zombie is Spitter else HeroMoves.acid_hit, zombie, acid.direction)
			acid.splash()
			return
	if acid.position.x < left_wall - 40.0 or acid.position.x > right_wall + 40.0:
		acid.splash()


func _clear_the_dead() -> void:
	for i in range(zombies.size() - 1, -1, -1):
		if zombies[i].is_gone():
			zombies[i].queue_free()
			zombies.remove_at(i)


func _distance(zombie: Zombie) -> float:
	return absf(zombie.position.x - hero.position.x)


## Slides standing zombies apart so a crowd doesn't look like one zombie.
func _spread_out_crowd() -> void:
	for i in zombies.size():
		for j in range(i + 1, zombies.size()):
			var a := zombies[i]
			var b := zombies[j]
			if not (a.state in CROWD_STATES and b.state in CROWD_STATES):
				continue
			var gap := b.position.x - a.position.x
			var push := minf((CROWD_SPACING - absf(gap)) / 2.0, CROWD_PUSH)
			if push > 0.0:
				var side := 1.0 if gap >= 0.0 else -1.0
				a.position.x -= push * side
				b.position.x += push * side


func _land_hero_hits() -> void:
	if not hero.is_hitting():
		return
	var hit := hero.move.hit
	var box := hero.hit_box()
	var reached := zombies.filter(func(zombie: Zombie) -> bool: return zombie.can_be_hit() and box.intersects(zombie.body_box()))
	reached.sort_custom(func(a: Zombie, b: Zombie) -> bool: return _distance(a) < _distance(b))
	for zombie: Zombie in reached:
		if not hero.can_hit(zombie) or (hit.one_target and not zombie.is_alive()):
			continue
		var is_behind := (zombie.position.x - hero.position.x) * hero.facing < 0.0
		if not hero.move.reaches(is_behind, hero.move_tick):
			continue
		var away := hero.facing
		if hit.both_sides and zombie.position.x != hero.position.x:
			away = 1 if zombie.position.x > hero.position.x else -1
		var sticks := hero.will_stick() and zombie.is_alive() and zombie.state != Zombie.State.AIRBORNE
		if hero.is_stale() and not sticks:
			_shrug_off(zombie, away)
		else:
			_apply(hit, zombie, away, hero.power)
			if hero.move.cuts and not zombie.is_alive():
				zombie.cut_in_half()
				zombie_cut.emit(zombie.position + Vector2(0, -22))
		hero.on_hit_landed(zombie)
		if sticks:
			zombie.get_stuck()
			hero.stick_axe_in(zombie)
			for other in zombies:
				other.attack_delay = maxi(other.attack_delay, STUCK_MERCY)
			axe_stuck.emit(hero.position + Vector2(STUCK_AT.x * hero.facing, STUCK_AT.y))
			return


func _land_bowling_hits() -> void:
	for ball in zombies:
		if not ball.is_bowling or ball.hitstop > 0 or absf(ball.velocity.x) < MIN_BOWL_SPEED:
			continue
		for other in zombies:
			if other == ball or other.is_bowling or other in ball.bowled_over or not other.can_be_hit():
				continue
			if ball.body_box().intersects(other.body_box()):
				ball.bowled_over.append(other)
				_apply(HeroMoves.bowl_hit, other, 1 if ball.velocity.x > 0 else -1)


## `power` over 1 is a finisher, which long combos don't weaken.
func _apply(hit: Hit, zombie: Zombie, away: int, power := 1.0) -> void:
	var scale_by := clampf(1.0 - DAMAGE_FALLOFF * (combo_hits - 1), MIN_DAMAGE_SCALE, 1.0)
	if hit.kills or power > 1.0:
		scale_by = power
	var damage := maxi(roundi(hit.damage * scale_by), 1)
	zombie.take_hit(hit, damage, away)
	combo_hits += 1
	combo_damage += damage
	hit_landed.emit(zombie.position + Vector2(-5 * away, -18), hit)
	combo_changed.emit(combo_hits, combo_damage)


## The zombie answers only while the crowd has a turn left.
func _shrug_off(zombie: Zombie, away: int) -> void:
	var attackers := zombies.filter(func(other: Zombie) -> bool: return other.is_attacking()).size()
	zombie.shrug_off(hero, zombie.fights_back and attackers < MAX_ATTACKERS)
	hit_shrugged_off.emit(zombie.position + Vector2(-5 * away, -18))


## Keeps fighters from standing inside each other, and inside the street.
## The zombie gives way first, then the hero, a little per tick so nobody jumps.
func _push_bodies_apart() -> void:
	var hero_push_left := PUSH_HERO
	for zombie in zombies:
		var solid := hero.on_ground() and zombie.is_standing() and zombie.on_street and hero.hitstop == 0 and hero.state != Hero.State.GRABBED
		if solid:
			var gap := zombie.position.x - hero.position.x
			var side := signf(gap) if gap != 0.0 else float(hero.facing)
			zombie.position.x += side * minf(_overlap(zombie), PUSH_ZOMBIE)
			_keep_on_street(zombie)
			var hero_push := minf(_overlap(zombie), hero_push_left)
			hero.position.x -= side * hero_push
			hero_push_left -= hero_push
		_keep_on_street(zombie)
	hero.position.x = clampf(hero.position.x, left_wall, right_wall)


func _keep_on_street(zombie: Zombie) -> void:
	var inside := clampf(zombie.position.x, left_wall, right_wall)
	if zombie.position.x == inside:
		zombie.on_street = true
	elif zombie.on_street:
		zombie.position.x = inside
	# Once seen it can be hit, so a blow must not knock it out of sight again.
	var seen := clampf(zombie.position.x, left_wall - EDGE, right_wall + EDGE)
	if zombie.position.x == seen:
		zombie.in_view = true
	elif zombie.in_view:
		zombie.position.x = seen


func _overlap(zombie: Zombie) -> float:
	return maxf(hero.half_width + zombie.half_width - absf(zombie.position.x - hero.position.x), 0.0)
