class_name Arena
extends Node2D
## Runs the fight one tick at a time. Everything that affects the outcome goes
## through step(), so tests can play exact inputs without a screen.

signal hit_landed(at: Vector2, hit: Hit)
signal combo_changed(hits: int, damage: int)
signal axe_stuck(at: Vector2)
signal hero_hurt(at: Vector2)
signal zombie_cut(at: Vector2)
signal zombie_washed(at: Vector2)
## A zombie took no notice, because the player keeps repeating one attack.
signal hit_shrugged_off(at: Vector2)
signal bullet_flew(gun: Gun, from: Vector2, to: Vector2)
signal exploded(at: Vector2)
signal special_kill_landed(at: Vector2)
## The Chief can't be killed in one hit, and has to be stunned to feel it at all.
signal hit_bounced_off(at: Vector2)
## A punch met a raised guard.
signal hit_blocked(at: Vector2)
## A zombie flew into the edge of the screen and comes back.
signal hit_edge(at: Vector2)

## Fighters stay this far inside the edges of the screen or street.
const EDGE := 12.0
## Share of its speed a zombie keeps when it bounces off the edge.
const BOUNCE := 0.85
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
const SPECIAL_KILL_REACH := 34.0
## After a special kill, no zombie glows for this long.
const GLOW_WAIT := 600
## The others leave him alone for this long after a special kill starts.
const SPECIAL_KILL_MERCY := 90
## How far a bullet flies, and how finely its path is checked.
const BULLET_RANGE := 300.0
const BULLET_STEP := 3.0
const BULLET_BACK := 12.0
## No zombie starts an attack this soon after the axe sticks, so a quick kick
## always gets the hero out in time.
const STUCK_MERCY := 45
## Where the axe head sits in a zombie, from the hero's feet, facing right.
const STUCK_AT := Vector2(12, -22)
## Standing zombies keep this far apart, moving at most this much per tick.
const CROWD_SPACING := 14.0
const CROWD_PUSH := 0.4

var hero := Hero.new()
var zombies: Array[Zombie] = []
var axes: Array[AxePickup] = []
var guns: Array[GunPickup] = []
var bullet_boxes: Array[BulletPickup] = []
var armor: Array[ArmorPickup] = []
var thrown_axes: Array[ThrownAxe] = []
var acids: Array[Acid] = []
var rockets: Array[Rocket] = []
var water_shots: Array[WaterShot] = []
var fires: Array[StreetFire] = []
var spikes: Array[SpikeWave] = []
var combo_hits := 0
var combo_damage := 0
var left_wall := EDGE
var right_wall := 600.0
## Edges of what the camera shows. Rockets blow up there.
var view_left := -INF
var view_right := INF
var _just_dropped: Node2D
## Which special kill comes next. All five play before one comes back.
var next_kill := 0
var special_kill: SpecialKill
var _glow_wait := 0


func _init() -> void:
	add_child(hero)
	hero.z_index = 1
	hero.axe_thrown.connect(_on_axe_thrown)
	hero.axe_picked_up.connect(_on_axe_picked_up)
	hero.gun_picked_up.connect(_on_gun_picked_up)
	hero.weapon_dropped.connect(_on_weapon_dropped)
	hero.shot_fired.connect(_on_shot_fired)
	hero.special_kill_started.connect(_on_special_kill_started)


func add_zombie(x: float) -> Zombie:
	return _add(Zombie.new(), x)


func add_spitter(x: float) -> Spitter:
	var spitter := Spitter.new()
	spitter.spat.connect(_on_spat)
	_add(spitter, x)
	return spitter


func add_boxer(x: float) -> Boxer:
	return _add(Boxer.new(), x)


func add_rival(x: float) -> Rival:
	var rival := Rival.new()
	rival.struck_ground.connect(_on_ground_struck)
	rival.walls = Vector2(left_wall, right_wall)
	_add(rival, x)
	return rival


func add_chief(x: float) -> Chief:
	var chief := Chief.new()
	chief.fire_dropped.connect(_on_fire_dropped)
	chief.fell_to_his_knees.connect(_put_fires_out)
	chief.took_hose.connect(_put_fires_out)
	chief.punched.connect(func() -> void: hero_hurt.emit(hero.position + Vector2(0, -18)))
	_add(chief, x)
	return chief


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


func add_gun(gun: Gun, x: float) -> GunPickup:
	var pickup := GunPickup.new(gun)
	pickup.position.x = x
	guns.append(pickup)
	add_child(pickup)
	return pickup


func add_bullets(x: float) -> BulletPickup:
	var pickup := BulletPickup.new()
	pickup.position.x = x
	bullet_boxes.append(pickup)
	add_child(pickup)
	return pickup


func add_armor(id: String, x: float) -> ArmorPickup:
	var pickup := ArmorPickup.new(id)
	pickup.position.x = x
	armor.append(pickup)
	add_child(pickup)
	return pickup


func step(frame: InputFrame) -> void:
	_glow_wait = maxi(_glow_wait - 1, 0)
	hero.prey = _find_prey()
	hero.in_reach = _find_in_reach()
	_offer_weapon()
	hero.tick(frame)
	_tick_zombies()
	_spread_out_crowd()
	if special_kill and special_kill.tick():
		special_kill = null
		_glow_wait = GLOW_WAIT
	_push_bodies_apart()
	_land_hero_hits()
	_land_bowling_hits()
	_fly_axes()
	_fly_rockets()
	_fly_water()
	_pick_up_supplies()
	_land_zombie_strikes()
	_fly_acid()
	_raise_spikes()
	_strike_back()
	_burn()
	_clear_the_dead()
	if combo_hits > 0 and not zombies.any(func(zombie: Zombie) -> bool: return zombie.is_reeling()):
		combo_hits = 0
		combo_damage = 0
		hero.end_combo()


## Real combos make a weak zombie glow, one at a time.
func _maybe_glow(zombie: Zombie) -> void:
	if special_kill == null and _glow_wait == 0 and hero.is_real_combo() and zombie.fights_back and zombie.can_start_glowing() and glowing_zombie() == null:
		zombie.start_glowing()


## True when nothing is moving but him.
func is_quiet() -> bool:
	return zombies.is_empty() and thrown_axes.is_empty() and acids.is_empty() and rockets.is_empty() and water_shots.is_empty()


func glowing_zombie() -> Zombie:
	for zombie in zombies:
		if zombie.is_glowing():
			return zombie
	return null


func _find_in_reach() -> Zombie:
	var best: Zombie = null
	var best_gap := INF
	for zombie in zombies:
		var gap := (zombie.position.x - hero.position.x) * hero.facing
		if not zombie.is_alive() or not zombie.on_street or absf(gap) > Hero.WEAVE_REACH:
			continue
		# Anyone in front comes before anyone behind.
		var far := gap if gap > 0.0 else Hero.WEAVE_REACH - gap
		if far < best_gap:
			best = zombie
			best_gap = far
	return best


func _find_prey() -> Zombie:
	var zombie := glowing_zombie()
	if zombie and hero.on_ground() and zombie.is_open_to_special_kill() and _distance(zombie) <= SPECIAL_KILL_REACH:
		return zombie
	return null


func _on_special_kill_started(zombie: Zombie) -> void:
	zombie.start_special_kill()
	if zombie is Chief:
		special_kill = ChiefKill.new(hero, zombie, left_wall, right_wall)
	else:
		special_kill = SpecialKill.new(SpecialKill.ALL[next_kill], hero, zombie, left_wall, right_wall)
		next_kill = (next_kill + 2) % SpecialKill.ALL.size()
	special_kill.landed.connect(special_kill_landed.emit)
	for other in zombies:
		other.attack_delay = maxi(other.attack_delay, SPECIAL_KILL_MERCY)


## Only one weapon can be taken at a time: the nearest. The one he just put
## down comes last, so pressing pick up again goes through all of them.
func _offer_weapon() -> void:
	var near: Array[Node2D] = []
	for axe in axes:
		axe.tick(hero)
		if axe.in_reach:
			near.append(axe)
	for pickup in guns:
		pickup.tick(hero)
		if pickup.in_reach:
			near.append(pickup)
	var best: Node2D = null
	for pickup in near:
		if best == null or best == _just_dropped or (pickup != _just_dropped and _gap_to(pickup) < _gap_to(best)):
			best = pickup
	# Sparda's Sword takes both hands, and so do the coach's gloves.
	if hero.is_transformed():
		best = null
	for pickup in near:
		pickup.set("in_reach", pickup == best)
	hero.axe_in_reach = best as AxePickup
	hero.gun_in_reach = (best as GunPickup).gun if best is GunPickup else null


func _gap_to(pickup: Node2D) -> float:
	return absf(pickup.position.x - hero.position.x)


func _on_gun_picked_up() -> void:
	for pickup in guns:
		if pickup.gun == hero.gun:
			guns.erase(pickup)
			pickup.queue_free()
			return


func _on_weapon_dropped(weapon: CarriedWeapon) -> void:
	if weapon.gun:
		_just_dropped = add_gun(weapon.gun, hero.position.x)
		return
	var axe := add_axe(hero.position.x)
	axe.wear = weapon.axe_wear
	axe.blood = weapon.axe_blood
	_just_dropped = axe


## Bullets and armor go straight into his bag, however many he has.
func _pick_up_supplies() -> void:
	for i in range(bullet_boxes.size() - 1, -1, -1):
		bullet_boxes[i].tick()
		if bullet_boxes[i].is_touching(hero):
			hero.bag_bullets += BulletPickup.BULLETS
			bullet_boxes.pop_at(i).queue_free()
	for i in range(armor.size() - 1, -1, -1):
		armor[i].tick()
		if not hero.is_transformed() and armor[i].is_touching(hero):
			hero.wear(armor[i].id)
			armor.pop_at(i).queue_free()


## The bullet arrives at once. It stops at the first zombie unless it pierces,
## and at the ground.
func _on_shot_fired(gun: Gun, from: Vector2, direction: Vector2) -> void:
	var struck: Array[Zombie] = []
	if gun.is_bazooka:
		_launch_rocket(gun, from)
		return
	if gun.is_ray:
		var shot := WaterShot.new(from, direction, gun.hit)
		water_shots.append(shot)
		add_child(shot)
		# First in line, so the far half of its rings is behind everyone.
		move_child(shot, 0)
		return
	# From well behind the muzzle, so a zombie right against him is hit too.
	var at := from - direction * BULLET_BACK
	var flown := 0.0
	while flown < BULLET_RANGE and at.y < 0.0:
		for zombie in zombies:
			if zombie not in struck and zombie.is_alive() and zombie.can_be_hit() and zombie.body_box().has_point(at):
				struck.append(zombie)
		if struck and not gun.pierces:
			break
		at += direction * BULLET_STEP
		flown += BULLET_STEP
	for zombie in struck:
		_apply(gun.hit, zombie, hero.facing)
	if struck:
		hero.on_shot_landed()
	bullet_flew.emit(gun, from, at)


func _launch_rocket(gun: Gun, from: Vector2) -> void:
	var rocket := Rocket.new(from, hero.facing, gun.hit)
	rockets.append(rocket)
	add_child(rocket)


func _fly_rockets() -> void:
	for i in range(rockets.size() - 1, -1, -1):
		var rocket := rockets[i]
		rocket.tick()
		var box := rocket.hit_box()
		var struck := zombies.any(func(zombie: Zombie) -> bool: return zombie.is_alive() and zombie.can_be_hit() and box.intersects(zombie.body_box()))
		if struck or rocket.position.x < maxf(left_wall, view_left) or rocket.position.x > minf(right_wall, view_right):
			_explode(rocket)
			rockets.remove_at(i)
			rocket.queue_free()


## Goes through everyone, and ends once its last ring is out of view.
func _fly_water() -> void:
	for i in range(water_shots.size() - 1, -1, -1):
		var shot := water_shots[i]
		shot.tick()
		for zombie in zombies:
			if shot.hits_the_ground():
				break
			if zombie not in shot.struck and zombie.is_alive() and zombie.can_be_hit() and shot.hit_box().intersects(zombie.body_box()):
				shot.struck.append(zombie)
				_apply(shot.hit, zombie, 1 if zombie.position.x >= hero.position.x else -1)
		if shot.is_gone(maxf(left_wall, view_left) - EDGE, minf(right_wall, view_right) + EDGE):
			water_shots.remove_at(i)
			shot.queue_free()


func _explode(rocket: Rocket) -> void:
	for zombie in zombies:
		var gap := zombie.position.x - rocket.position.x
		if zombie.is_alive() and zombie.can_be_hit() and absf(gap) <= Rocket.BLAST_RADIUS:
			_apply(rocket.hit, zombie, 1 if gap >= 0.0 else -1)
	exploded.emit(rocket.position)


func _tick_zombies() -> void:
	var attackers := 0
	var queue: Array[Zombie] = []
	for zombie in zombies:
		attackers += int(zombie.is_attacking())
		if zombie.is_alive() and not zombie is Spitter:
			queue.append(zombie)
	queue.sort_custom(func(a: Zombie, b: Zombie) -> bool: return _distance(a) < _distance(b))
	for zombie in zombies:
		if hero.stops_the_fight() and zombie.hitstop == 0:
			continue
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


func _on_axe_thrown() -> void:
	var axe := ThrownAxe.new(hero.position, hero.facing)
	thrown_axes.append(axe)
	add_child(axe)


## With gloves on, a parry also hits whoever it stopped.
func _strike_back() -> void:
	for zombie in zombies:
		if zombie.was_parried and hero.strikes_back and zombie.is_alive():
			_apply(HeroMoves.glove_hit, zombie, zombie.facing * -1)
		zombie.was_parried = false
	hero.strikes_back = false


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
			elif hero.try_slip(zombie):
				zombie.stumble()
			elif zombie.strike(hero, STRIKE_FREEZE):
				zombie.on_strike_landed(STRIKE_FREEZE)
				hero_hurt.emit(hero.position + Vector2(0, -18))


func _on_fire_dropped(x: float) -> void:
	if x < left_wall or x > right_wall:
		return
	var fire := StreetFire.new(x)
	fires.append(fire)
	add_child(fire)


func _put_fires_out() -> void:
	for fire in fires:
		fire.die_down()


func _burn() -> void:
	for i in range(fires.size() - 1, -1, -1):
		var fire := fires[i]
		fire.tick()
		if fire.is_gone():
			fires.remove_at(i)
			fire.queue_free()
		elif fire.is_hot() and fire.box().intersects(hero.body_box()):
			var away := 1 if hero.position.x >= fire.position.x else -1
			if hero.take_hit(StreetFire.DAMAGE, away, STRIKE_FREEZE):
				hero_hurt.emit(hero.position + Vector2(0, -10))


func _on_ground_struck(at: Vector2, direction: int) -> void:
	var wave := SpikeWave.new(at.x, direction)
	spikes.append(wave)
	add_child(wave)


## They get him wherever he is, also in the air. Only a parry stops them.
func _raise_spikes() -> void:
	for i in range(spikes.size() - 1, -1, -1):
		var wave := spikes[i]
		wave.tick(hero.position, left_wall - EDGE, right_wall + EDGE)
		if wave.is_gone():
			spikes.remove_at(i)
			wave.queue_free()
		elif wave.reaches(hero.position.x):
			if hero.try_parry(wave.front):
				wave.shatter()
			else:
				wave.pass_him()
				if hero.take_hit(SpikeWave.DAMAGE, wave.direction, STRIKE_FREEZE):
					hero_hurt.emit(hero.position + Vector2(0, -18))


func _on_spat(from: Vector2, direction: int) -> void:
	var acid := Acid.new(from, direction)
	acids.append(acid)
	add_child(acid)


func _fly_acid() -> void:
	if hero.stops_the_fight():
		return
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
			elif hero.try_slip(acid):
				continue
			elif hero.take_hit(Acid.DAMAGE, acid.direction, STRIKE_FREEZE):
				acid.splash()
				hero_hurt.emit(acid.position)


func _hit_with_acid(acid: Acid) -> void:
	for zombie in zombies:
		if zombie.is_alive() and zombie.can_be_hit() and acid.box().intersects(zombie.body_box()):
			_apply(HeroMoves.acid_kill if zombie is Spitter else HeroMoves.acid_hit, zombie, acid.direction)
			acid.splash()
			return
	if acid.position.x < maxf(left_wall, view_left) - 40.0 or acid.position.x > minf(right_wall, view_right) + 40.0:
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
	var hit := hero.current_hit()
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
		# The rival has his own way of punishing repeats.
		if hero.is_stale() and not sticks and not zombie is Rival:
			_shrug_off(zombie, away)
		else:
			if not _apply(hit, zombie, away, hero.power):
				continue
			if hit.pull_to != 0.0:
				_pull(zombie, hero.position.x + hit.pull_to * hero.facing)
			_maybe_glow(zombie)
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
## Returns false when the zombie got out of the way.
func _apply(hit: Hit, zombie: Zombie, away: int, power := 1.0) -> bool:
	if zombie.slips(hit):
		zombie.slip(hero, hit)
		return false
	if zombie.blocks(hit, away):
		zombie.block(away)
		hit_blocked.emit(zombie.position + Vector2(-7 * away, -22))
		return true
	var scale_by := clampf(1.0 - DAMAGE_FALLOFF * (combo_hits - 1), MIN_DAMAGE_SCALE, 1.0)
	if hit.kills or power > 1.0:
		scale_by = power
	var damage := zombie.damage_from(hit, maxi(roundi(hit.damage * scale_by), 1))
	if damage == 0:
		zombie.shrug_off(hero, false)
		hit_bounced_off.emit(zombie.position + Vector2(-5 * away, -18))
		return true
	zombie.take_hit(hit, damage, away)
	if hit.washes and not zombie.is_alive() and not zombie is Chief:
		zombie.wash_away()
		zombie_washed.emit(zombie.position)
	combo_hits += 1
	combo_damage += damage
	hit_landed.emit(zombie.position + Vector2(-5 * away, -18), hit)
	combo_changed.emit(combo_hits, combo_damage)
	return true


## Sends it off just fast enough to stop at `x`, on the ground or in the air.
func _pull(zombie: Zombie, x: float) -> void:
	var gap := clampf(x, left_wall, right_wall) - zombie.position.x
	if zombie.velocity.y < 0.0:
		zombie.velocity.x = gap * Fighter.GRAVITY / (-2.0 * zombie.velocity.y)
	else:
		zombie.velocity.x = signf(gap) * sqrt(2.0 * Zombie.SLIDE_FRICTION * absf(gap))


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
		var solid := hero.on_ground() and not hero.is_gliding() and zombie.is_standing() and zombie.on_street and hero.hitstop == 0 and hero.state not in [Hero.State.GRABBED, Hero.State.SPECIAL_KILL]
		if solid:
			var gap := zombie.position.x - hero.position.x
			var side := signf(gap) if gap != 0.0 else float(hero.facing)
			zombie.position.x += side * minf(_overlap(zombie), 0.0 if zombie.is_heavy else PUSH_ZOMBIE)
			_keep_on_street(zombie)
			var hero_push := minf(_overlap(zombie), hero_push_left)
			hero.position.x -= side * hero_push
			hero_push_left -= hero_push
		_bounce_off_edge(zombie)
		_keep_on_street(zombie)
	hero.position.x = clampf(hero.position.x, left_wall, right_wall)


## A full haymaker sends a zombie into the edge of the screen and back.
func _bounce_off_edge(zombie: Zombie) -> void:
	if not zombie.rebounds or zombie.hitstop > 0:
		return
	var left := maxf(left_wall, view_left + 6.0)
	var right := minf(right_wall, view_right - 6.0)
	var inside := clampf(zombie.position.x, left, right)
	if zombie.position.x == inside or signf(zombie.velocity.x) != signf(zombie.position.x - inside):
		return
	zombie.position.x = inside
	zombie.velocity.x *= -BOUNCE
	zombie.rebounds = false
	zombie.bowled_over.clear()
	hit_edge.emit(zombie.position + Vector2(0, -16))


func _keep_on_street(zombie: Zombie) -> void:
	var inside := clampf(zombie.position.x, left_wall + zombie.edge_room, right_wall - zombie.edge_room)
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
