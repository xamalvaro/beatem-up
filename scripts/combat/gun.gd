class_name Gun
extends RefCounted
## A gun the hero carries: its bullets, and what one shot does.

## Steps the arms can turn, from straight down to straight up.
const LOWEST := -4
const HIGHEST := 4
const DEGREES: Array[float] = [-90, -68, -45, -18, 0, 10, 45, 75, 90]
const CELL := 64
## Where the bullet leaves the gun in each drawing, seen from the hero's feet.
const HANDGUN_MUZZLES: Array[Vector2] = [
	Vector2(1, -7), Vector2(2, -8), Vector2(9, -12), Vector2(13, -23), Vector2(13, -26),
	Vector2(13, -27), Vector2(8, -34), Vector2(0, -34), Vector2(-2, -36)]
const RIFLE_MUZZLES: Array[Vector2] = [
	Vector2(0, -1), Vector2(9, -3), Vector2(13, -7), Vector2(16, -17), Vector2(18, -24),
	Vector2(17, -27), Vector2(11, -35), Vector2(5, -37), Vector2(1, -38)]
## Its nozzle is this much longer than the handgun.
const RAY_LONGER := 5.0
const BAZOOKA_MUZZLE := Vector2(11, -21)

var id := ""
var title := ""
var bullets := 0
var capacity := 0
## Bullets from the bag that one shot takes. 0 means it can't be loaded.
var bullet_cost := 0
## Goes on his back. The rest hang on his hips.
var is_big := false
var hit := Hit.new()
## Goes through everyone in the line instead of stopping at the first.
var pierces := false
## Until the next shot, or until he can lower the gun.
var shot_ticks := 0
var muzzles: Array[Vector2] = []
var sheet: Texture2D
## Its place among the pictures on the street and on the screen.
var picture := 0
## Fires a rocket, only straight ahead, and is thrown away once empty.
var is_bazooka := false
## The Hydro ray: shoots rings of water, and is thrown away once empty.
var is_ray := false
## What S does once it is empty.
var empty_move := ""


## Light and quick, so it keeps a combo going.
static func handgun() -> Gun:
	var gun := Gun.new()
	gun.id = "handgun"
	gun.title = "Handgun"
	gun.hit.title = gun.title
	gun.capacity = 8
	gun.bullet_cost = 1
	gun.bullets = 4
	gun.shot_ticks = 14
	gun.muzzles = HANDGUN_MUZZLES
	gun.sheet = preload("res://assets/guns/handgun.png")
	gun.empty_move = "gun_whip"
	gun.hit.damage = 12
	gun.hit.hitstop = 5
	gun.hit.stun = 34
	gun.hit.push = 0.6
	return gun


## Slow, but one bullet knocks down a whole line.
static func rifle() -> Gun:
	var gun := Gun.new()
	gun.id = "rifle"
	gun.title = "Rifle"
	gun.hit.title = gun.title
	gun.capacity = 4
	gun.bullet_cost = 2
	gun.is_big = true
	gun.bullets = 2
	gun.shot_ticks = 38
	gun.muzzles = RIFLE_MUZZLES
	gun.sheet = preload("res://assets/guns/rifle.png")
	gun.picture = 1
	gun.empty_move = "rifle_butt"
	gun.pierces = true
	gun.hit.damage = 30
	gun.hit.hitstop = 9
	gun.hit.launch = Vector2(2.2, -2.8)
	gun.hit.shake = 3.0
	return gun


## The secret one. A single rocket for everyone around where it lands.
static func bazooka() -> Gun:
	var gun := Gun.new()
	gun.id = "bazooka"
	gun.title = "Bazooka"
	gun.hit.title = gun.title
	gun.capacity = 1
	gun.bullets = 1
	gun.shot_ticks = 44
	gun.is_bazooka = true
	gun.is_big = true
	gun.sheet = preload("res://assets/guns/bazooka.png")
	gun.picture = 2
	gun.hit.damage = Zombie.MAX_HEALTH
	gun.hit.kills = true
	gun.hit.hitstop = 10
	gun.hit.launch = Vector2(3.4, -4.2)
	gun.hit.shake = 7.0
	return gun


## The one from the slot machine. Nobody it hits is left, but it can't be loaded.
static func ray() -> Gun:
	var gun := Gun.new()
	gun.id = "ray"
	gun.title = "Hydro ray"
	gun.hit.title = gun.title
	gun.capacity = 10
	gun.bullets = 10
	gun.shot_ticks = 24
	gun.is_ray = true
	for i in HANDGUN_MUZZLES.size():
		gun.muzzles.append(HANDGUN_MUZZLES[i] + direction(i + LOWEST, 1) * RAY_LONGER)
	gun.sheet = preload("res://assets/guns/ray.png")
	gun.picture = 3
	gun.hit.damage = Zombie.MAX_HEALTH
	gun.hit.kills = true
	gun.hit.washes = true
	gun.hit.hitstop = 0
	gun.hit.shake = 2.0
	return gun


## These can't be loaded again, so he doesn't keep them.
func is_used_up() -> bool:
	return bullets == 0 and (is_bazooka or is_ray)


## Loads what fits, and returns how many bullets it took from the bag.
func load_from(bag_bullets: int) -> int:
	if bullet_cost == 0:
		return 0
	var shots := mini(capacity - bullets, bag_bullets / bullet_cost)
	bullets += shots
	return shots * bullet_cost


static func direction(step: int, facing: int) -> Vector2:
	var angle := deg_to_rad(DEGREES[step - LOWEST])
	return Vector2(cos(angle) * facing, -sin(angle))


func muzzle_at(step: int, facing: int) -> Vector2:
	var at := BAZOOKA_MUZZLE if is_bazooka else muzzles[step - LOWEST]
	return Vector2(at.x * facing, at.y)


## The gun in his hands, drawn over the hero.
func drawing(step: int) -> Cel:
	var column := step if step >= 0 else 7 - step
	if is_bazooka:
		column = 1 if bullets == 0 else 0
	return _cel(column)


func _cel(column: int) -> Cel:
	var cel := Cel.new(sheet, 0, column)
	cel.size = CELL
	cel.middle = CELL / 2
	return cel
