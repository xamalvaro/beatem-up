class_name Arena
extends Node2D
## Runs the fight one tick at a time. Everything that affects the outcome goes
## through step(), so tests can play exact inputs without a screen.

signal hit_landed(at: Vector2, hit: Hit)
signal combo_changed(hits: int, damage: int)

## Each hit after the second does 10% less, down to 40%.
const DAMAGE_FALLOFF := 0.1
const MIN_DAMAGE_SCALE := 0.4
const PUSH_ZOMBIE := 1.0
const PUSH_HERO := 3.0
const MIN_BOWL_SPEED := 1.0

var hero := Hero.new()
var zombies: Array[Zombie] = []
var combo_hits := 0
var combo_damage := 0
var left_wall := 12.0
var right_wall := 600.0


func _init() -> void:
	add_child(hero)
	hero.z_index = 1


func add_zombie(x: float) -> Zombie:
	var zombie := Zombie.new()
	zombie.position.x = x
	zombie.facing = -1
	zombies.append(zombie)
	add_child(zombie)
	return zombie


func step(frame: InputFrame) -> void:
	hero.tick(frame)
	for zombie in zombies:
		zombie.tick()
	_push_bodies_apart()
	_land_hero_hits()
	_land_bowling_hits()
	if combo_hits > 0 and not zombies.any(func(zombie: Zombie) -> bool: return zombie.is_reeling()):
		combo_hits = 0
		combo_damage = 0


func _land_hero_hits() -> void:
	if not hero.is_hitting():
		return
	var hit := hero.move.hit
	var box := hero.hit_box()
	for zombie in zombies:
		if not zombie.can_be_hit() or not hero.can_hit(zombie) or not box.intersects(zombie.body_box()):
			continue
		var away := hero.facing
		if hit.both_sides and zombie.position.x != hero.position.x:
			away = 1 if zombie.position.x > hero.position.x else -1
		_apply(hit, zombie, away)
		hero.on_hit_landed(zombie)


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


func _apply(hit: Hit, zombie: Zombie, away: int) -> void:
	var scale_by := clampf(1.0 - DAMAGE_FALLOFF * (combo_hits - 1), MIN_DAMAGE_SCALE, 1.0)
	var damage := maxi(roundi(hit.damage * scale_by), 1)
	zombie.take_hit(hit, damage, away)
	combo_hits += 1
	combo_damage += damage
	hit_landed.emit(zombie.position + Vector2(-5 * away, -18), hit)
	combo_changed.emit(combo_hits, combo_damage)


## Keeps fighters from standing inside each other, and inside the street.
## The zombie gives way first, then the hero, a little per tick so nobody jumps.
func _push_bodies_apart() -> void:
	var hero_push_left := PUSH_HERO
	for zombie in zombies:
		var solid := hero.on_ground() and zombie.on_ground() and zombie.can_be_hit() and hero.hitstop == 0
		if solid:
			var gap := zombie.position.x - hero.position.x
			var side := signf(gap) if gap != 0.0 else float(hero.facing)
			zombie.position.x += side * minf(_overlap(zombie), PUSH_ZOMBIE)
			zombie.position.x = clampf(zombie.position.x, left_wall, right_wall)
			var hero_push := minf(_overlap(zombie), hero_push_left)
			hero.position.x -= side * hero_push
			hero_push_left -= hero_push
		zombie.position.x = clampf(zombie.position.x, left_wall, right_wall)
	hero.position.x = clampf(hero.position.x, left_wall, right_wall)


func _overlap(zombie: Zombie) -> float:
	return maxf(hero.half_width + zombie.half_width - absf(zombie.position.x - hero.position.x), 0.0)
