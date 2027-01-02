class_name HeroMoves
extends RefCounted
## Every hero move and drawing in one place. Tune the feel of combat here.

const BODY: Texture2D = preload("res://assets/Don's sprite animation/Player_Concept_3.png")
const SWINGS: Texture2D = preload("res://assets/axe/swings.png")
const SWING_SIZE := 36
const SPIN: Texture2D = preload("res://assets/hero/spinning_sweep.png")
const NEW: Texture2D = preload("res://assets/hero/hero_moves.png")
## Hero and axe in one drawing.
const WHIRLWIND: Texture2D = preload("res://assets/axe/axe_whirlwind.png")
const CHOP: Texture2D = preload("res://assets/axe/falling_chop.png")
const HANDGUN_HIT: Texture2D = preload("res://assets/guns/handgun_hit.png")
const RIFLE_HIT: Texture2D = preload("res://assets/guns/rifle_hit.png")
const RAY_DRAW: Texture2D = preload("res://assets/guns/ray_draw.png")
const HANDGUN_DRAW: Texture2D = preload("res://assets/guns/handgun_draw.png")
const RIFLE_DRAW: Texture2D = preload("res://assets/guns/rifle_draw.png")
const AIM: Texture2D = preload("res://assets/hero/aim.png")
## Wider drawings of his boxing moves. Made by tools/draw_boxing.py.
const BOXING: Texture2D = preload("res://assets/hero/boxing.png")
const BOXING_SIZE := 64
## With a weight plate. The lower half has only the arm that goes over it.
const CARRYING: Texture2D = preload("res://assets/hero/carrying.png")
const CARRYING_ARM := 2
## Where the middle of the lower edge of the plate is in each drawing.
const PLATE_AT: Dictionary[Vector2i, Vector2] = {
	Vector2i(0, 0): Vector2(7, -8), Vector2i(0, 1): Vector2(7, -7), Vector2i(0, 2): Vector2(7, -8), Vector2i(0, 3): Vector2(7, -9),
	Vector2i(0, 4): Vector2(7, -8), Vector2i(0, 5): Vector2(7, -7), Vector2i(0, 6): Vector2(7, -8), Vector2i(0, 7): Vector2(7, -9),
	Vector2i(1, 0): Vector2(7, -8), Vector2i(1, 1): Vector2(7, -7), Vector2i(1, 2): Vector2(8, 0), Vector2i(1, 3): Vector2(8, -4),
	Vector2i(1, 4): Vector2(9, -22), Vector2i(1, 5): Vector2(7, -8), Vector2i(1, 6): Vector2(7, -8),
}
const PARRY: Texture2D = preload("res://assets/hero/parry.png")
const BANDAGING: Texture2D = preload("res://assets/hero/bandaging.png")
const KILLS: Texture2D = preload("res://assets/hero/special_kills.png")
## He ends the boss fight with the Chief's axe in his hands.
const CHIEF_KILL: Texture2D = preload("res://assets/chief/finish/hero.png")
const BIG_SIZE := 64
## The same drawings with the strap he wears while he has a big weapon.
const STRAPPED: Dictionary[Texture2D, Texture2D] = {
	BODY: preload("res://assets/axe/hero_strap.png"),
	NEW: preload("res://assets/axe/hero_moves_strap.png"),
	SPIN: preload("res://assets/axe/spinning_sweep_strap.png"),
	PARRY: preload("res://assets/axe/parry_strap.png"),
	BOXING: preload("res://assets/axe/boxing_strap.png"),
	CARRYING: preload("res://assets/axe/carrying_strap.png"),
	BANDAGING: preload("res://assets/axe/bandaging_strap.png"),
	KILLS: preload("res://assets/axe/special_kills_strap.png"),
	CHIEF_KILL: preload("res://assets/chief/finish/hero_strap.png"),
}

## Checked in order, so 623 wins over 236 when both fit.
const SPECIALS: Array[Dictionary] = [
	{"motion": "623", "button": "attack_a", "move": "uppercut"},
	{"motion": "236", "button": "attack_a", "move": "shove"},
	{"motion": "236", "button": "attack_b", "move": "flying_kick"},
	{"motion": "214", "button": "attack_b", "move": "spin_sweep"},
	# Down twice.
	{"motion": "252", "button": "attack_a", "move": "body_hook"},
	# A quarter circle toward the other side turns the hero around.
	{"motion": "236", "button": "attack_a", "move": "shove", "either_way": true},
]
const NORMALS: Dictionary[String, String] = {
	"a": "jab", "b": "front_kick", "down_a": "sweep", "down_b": "low_kick",
}
## Holding the punch button throws this one.
const HAYMAKER := "haymaker"
const KNOCKOUT := "knockout"
## Down and the parry button.
const SLIP := "slip"
## With the axe in hand, these bare-hand moves become swings.
const WITH_AXE: Dictionary[String, String] = {
	"jab": "axe_chop", "cross": "axe_rise", "front_kick": "axe_swing",
}
## What a boxer's raised gloves stop.
const STOPPED_BY_GLOVES: Array[String] = ["jab", "cross", "gun_whip", "rifle_butt"]
## Both attack buttons at once, with the axe.
const AXE_HEAVY := "axe_heavy"
const AXE_THROW := "axe_throw"
## Down and the kick button in the air, with the axe.
const FALLING_CHOP := "falling_chop"
## Boots a zombie off the stuck axe.
const AXE_KICK_FREE := "axe_kick_free"

static var idle: Array[Cel] = [_body(0, 1, 14), _body(0, 2, 14), _body(0, 3, 14), _body(0, 1, 14)]
static var run: Array[Cel] = [
	_body(1, 6, 5), _body(1, 7, 5), _body(1, 8, 5), _body(1, 9, 5),
	_body(1, 10, 5), _body(2, 0, 5), _body(2, 1, 5), _body(2, 2, 5)]
static var carry_walk: Array[Cel] = [
	_carrying(0, 0, 3), _carrying(0, 1, 3), _carrying(0, 2, 3), _carrying(0, 3, 3),
	_carrying(0, 4, 3), _carrying(0, 5, 3), _carrying(0, 6, 3), _carrying(0, 7, 3)]
static var carry_idle: Array[Cel] = [_carrying(1, 0, 20), _carrying(1, 1, 20)]
static var carry_low: Array[Cel] = [_carrying(1, 3)]
static var lift_plate: Array[Cel] = [_carrying(1, 2, 6), _carrying(1, 3, 6)]
static var unhang_plate: Array[Cel] = [_carrying(1, 4, 8)]
## The plate is on the hook already.
static var hang_plate: Array[Cel] = [_carrying(1, 4, 6), _carrying(1, 5, 5), _carrying(1, 6, 5)]
static var crouch: Array[Cel] = [_body(4, 0, 3), _body(4, 7, 1)]
static var pre_jump: Array[Cel] = [_body(2, 4)]
static var rise: Array[Cel] = [_body(2, 5, 6), _body(2, 6)]
static var fall: Array[Cel] = [_body(2, 6)]
static var land: Array[Cel] = [_body(2, 4, 3)]
static var hurt: Array[Cel] = [_new(5, 0, 7), _new(5, 1, 8), _new(5, 2, 5)]
static var knocked_out: Array[Cel] = [_new(6, 0, 7), _new(6, 1, 12), _new(6, 2, 6), _new(6, 3)]
## For scenes: shielding his face, arms crossed, and fists up.
static var flinch := _body(0, 4)
static var arms_crossed := _new(5, 1)
static var guard := _new(0, 0)
## Flat on the ground after a drop kick, then slowly back up.
static var get_up: Array[Cel] = [
	_body(3, 1, 3), _body(3, 2, 26), _body(3, 3, 12), _body(3, 8, 12), _body(3, 9, 11), _body(3, 10, 10)]
## The arm goes up and stays up while a parry can still work.
static var parry: Array[Cel] = [_parry(0, 2), _parry(1, 8)]
static var parry_in_air: Array[Cel] = [_parry(5)]
## His arm meets nothing, he drops his guard, and only then stands ready again.
static var parry_missed: Array[Cel] = [_parry(3, 7), _body(7, 1, 12), _parry(4)]
static var parry_missed_in_air: Array[Cel] = [_parry(7, 7), _body(2, 6)]
static var parried: Array[Cel] = [_parry(2, 6), _parry(3, 5), _parry(4, 4)]
static var parried_in_air: Array[Cel] = [_parry(6, 9), _parry(7)]
static var struggle: Array[Cel] = [_body(0, 4, 5), _body(0, 5, 5), _body(0, 6, 5), _body(0, 7, 5)]

## Drawing the axe: a hand on it over the shoulder, then lifted clear of the back.
## Putting it away plays the same two the other way round.
static var axe_reach := _new(4, 0)
## He takes a roll from his hip, wraps his arm and pulls it tight.
static var bandaging := _row(BANDAGING, [6, 6, 5, 5, 5, 5, 5, 5, 8, 10])
static var axe_lift := _swing(4, 1)
## Holding the axe, ready for the next swing.
static var axe_ready := _swing(7, 1)
## Both hands on the axe while it is stuck in a zombie.
static var axe_stuck: Array[Cel] = [_swing(7, 1)]

## What a shoved zombie does to the ones it slides into.
static var bowl_hit := _bowl_hit()
static var thrown_axe_hit := _thrown_axe_hit()
static var glove_hit := _hit(Rect2(), 20, 10, Zombie.PARRY_STUN, 1.2)
static var acid_hit := _acid_hit(false)
static var acid_kill := _acid_hit(true)

static var _moves: Dictionary[String, Move] = _build()


static func named(id: String) -> Move:
	return _moves[id]


static func all() -> Array[Move]:
	return _moves.values()


## A special done with a motion, or the finisher it turned into.
static func is_motion(move: Move) -> bool:
	if move.finishes != "" and move.id != FALLING_CHOP:
		return true
	if move.bare_hands:
		return true
	return SPECIALS.any(func(special: Dictionary) -> bool: return special["move"] == move.id)


static func _build() -> Dictionary[String, Move]:
	var moves: Dictionary[String, Move] = {}

	var jab := _move(moves, "jab", "Jab")
	jab.startup = [_new(0, 0, 1), _new(0, 1, 3)]
	jab.active = [_new(0, 2, 3)]
	jab.recovery = [_new(0, 2, 2), _new(0, 3, 3), _new(0, 4, 3)]
	jab.hit = _hit(Rect2(0, -28, 20, 14), 5, 5, 18, 0.9)
	jab.chains = {"a": "cross", "b": "front_kick", "down_a": "sweep", "down_b": "low_kick"}

	var cross := _move(moves, "cross", "Cross")
	cross.startup = [_new(1, 1, 3), _new(1, 2, 2)]
	cross.active = [_new(1, 3, 3)]
	cross.recovery = [_new(1, 3, 4), _new(1, 4, 4), _new(1, 5, 3)]
	cross.leap = Vector2(1.6, 0)
	cross.hit = _hit(Rect2(0, -28, 22, 14), 6, 6, 20, 1.1)
	cross.chains = {"a": "low_kick", "b": "front_kick", "down_a": "sweep", "down_b": "low_kick"}

	var low_kick := _move(moves, "low_kick", "Low kick")
	low_kick.startup = [_body(5, 10, 3), _body(6, 0, 2)]
	low_kick.active = [_body(6, 1, 3)]
	low_kick.recovery = [_body(6, 2, 6), _body(6, 3, 4)]
	low_kick.leap = Vector2(1.6, 0)
	low_kick.hit = _hit(Rect2(0, -16, 22, 16), 6, 6, 20, 1.0)
	low_kick.hit.low = true
	low_kick.chains = {"b": "front_kick", "down_a": "sweep"}

	var front_kick := _move(moves, "front_kick", "Front kick")
	front_kick.startup = [_body(6, 4, 2), _body(6, 6, 3), _body(6, 8, 2)]
	front_kick.active = [_body(6, 9, 4)]
	front_kick.recovery = [_body(6, 9, 4), _body(6, 10, 5), _body(7, 0, 5)]
	front_kick.leap = Vector2(1.8, 0)
	front_kick.hit = _hit(Rect2(0, -24, 24, 14), 11, 9, 26, 2.2)
	front_kick.hit.shake = 2.0
	front_kick.hit.low = true

	var sweep := _move(moves, "sweep", "Sweep")
	sweep.startup = [_body(4, 9, 2), _body(5, 0, 3)]
	sweep.active = [_body(5, 1, 2), _body(5, 2, 2)]
	sweep.recovery = [_body(5, 3, 5), _body(5, 4, 4), _body(5, 5, 4)]
	sweep.leap = Vector2(1.6, 0)
	sweep.hit = _hit(Rect2(0, -12, 24, 12), 8, 8, 0, 0.0)
	sweep.hit.launch = Vector2(0.8, -2.4)

	var drop_kick := _move(moves, "drop_kick", "Drop kick")
	drop_kick.is_air = true
	drop_kick.startup = [_body(2, 7, 2), _body(2, 8, 2)]
	drop_kick.active = [_body(2, 9, 2), _body(2, 10, 40)]
	# Flies on through the zombie it kills.
	drop_kick.leap = Vector2(3.9, 1.8)
	drop_kick.after_hit = [_body(2, 10, 14), _body(3, 0, 8), _body(3, 1)]
	drop_kick.falls_down = true
	drop_kick.hit = _hit(Rect2(-4, -26, 24, 26), Zombie.MAX_HEALTH, 13, 0, 0.0)
	drop_kick.hit.kills = true
	drop_kick.hit.one_target = true
	drop_kick.hit.launch = Vector2(3.2, -2.8)
	drop_kick.hit.shake = 4.0

	var uppercut := _move(moves, "uppercut", "Rising uppercut", true)
	uppercut.startup = [_new(2, 1, 3), _new(2, 2, 2)]
	uppercut.active = [_new(2, 3, 5)]
	uppercut.recovery = [_new(2, 3, 7), _new(2, 4, 6), _new(2, 5, 5)]
	uppercut.jump_cancel = true
	uppercut.leap = Vector2(1.6, 0)
	uppercut.hit = _hit(Rect2(-2, -36, 22, 34), 18, 11, 0, 0.0)
	uppercut.hit.launch = Vector2(0.9, -5.4)
	uppercut.hit.shake = 3.0

	var shove := _move(moves, "shove", "Breach shove", true)
	shove.startup = [_new(3, 0, 2), _new(3, 1, 5)]
	shove.active = [_new(3, 2, 5)]
	shove.recovery = [_new(3, 2, 6), _new(3, 3, 5), _new(3, 4, 4)]
	shove.leap = Vector2(2.6, 0)
	shove.hit = _hit(Rect2(0, -28, 24, 20), 12, 10, 40, 5.0)
	shove.hit.bowls = true
	shove.hit.shake = 3.0

	var flying_kick := _move(moves, "flying_kick", "Flying kick", true)
	flying_kick.startup = [_body(2, 4, 3), _body(2, 7, 2), _body(2, 8, 3)]
	flying_kick.active = [_body(2, 9, 2), _body(2, 10, 60)]
	# A short hop. He bounces off whoever he hits, then drops.
	flying_kick.leap = Vector2(2.4, -2.4)
	flying_kick.rebound = Vector2(0.6, -2.6)
	flying_kick.after_hit = [_body(2, 10, 8), _body(3, 0, 10), _body(3, 1)]
	flying_kick.falls_down = true
	flying_kick.hit = _hit(Rect2(-4, -26, 26, 26), Zombie.MAX_HEALTH, 13, 0, 0.0)
	flying_kick.hit.kills = true
	flying_kick.hit.one_target = true
	flying_kick.hit.launch = Vector2(2.4, -2.8)
	flying_kick.hit.shake = 3.0

	var spin := _move(moves, "spin_sweep", "Spinning sweep", true)
	spin.startup = [_turn(0, 3), _turn(1, 5)]
	spin.active = [_turn(2, 4), _turn(3, 4), _turn(4, 4), _turn(5, 5), _turn(6, 4), _turn(7, 5)]
	spin.recovery = [_turn(7, 3), _turn(8, 7)]
	spin.hit = _hit(Rect2(-26, -16, 52, 16), 14, 8, 0, 0.0)
	spin.hit.both_sides = true
	spin.hit.launch = Vector2(1.6, -3.0)
	spin.hit.shake = 3.0

	_add_axe_moves(moves)
	_add_gun_moves(moves)
	_add_finishers(moves)
	_add_boxing(moves)
	_add_axe_finishers(moves)
	SpardaMoves.add_to(moves)
	for move: Move in moves.values():
		if move.hit:
			move.hit.title = move.title
		if move.last_hit:
			move.last_hit.title = move.title
	for id in STOPPED_BY_GLOVES:
		moves[id].hit.is_punch = true
	return moves


## Hitting with an empty gun.
static func _add_gun_moves(moves: Dictionary[String, Move]) -> void:
	var whip := _move(moves, "gun_whip", "Gun whip")
	whip.startup = [_big(HANDGUN_HIT, 0, 5), _big(HANDGUN_HIT, 1, 2)]
	whip.active = [_big(HANDGUN_HIT, 2, 3)]
	whip.recovery = [_big(HANDGUN_HIT, 2, 5), _big(HANDGUN_HIT, 3, 7)]
	whip.leap = Vector2(1.6, 0)
	whip.hit = _hit(Rect2(0, -30, 23, 16), 10, 8, 24, 1.6)
	whip.chains = {"b": "front_kick"}

	var butt := _move(moves, "rifle_butt", "Rifle butt")
	butt.startup = [_big(RIFLE_HIT, 0, 6), _big(RIFLE_HIT, 1, 2)]
	butt.active = [_big(RIFLE_HIT, 2, 4)]
	butt.recovery = [_big(RIFLE_HIT, 2, 7), _big(RIFLE_HIT, 3, 9)]
	butt.leap = Vector2(1.8, 0)
	butt.hit = _hit(Rect2(0, -30, 26, 18), 15, 10, 28, 3.0)
	butt.hit.shake = 2.0
	butt.chains = {"b": "front_kick"}


## Stronger versions of the specials, for ending a chain.
static func _add_finishers(moves: Dictionary[String, Move]) -> void:
	var ram := _finisher(moves, "shove", "battering_ram", "Battering ram")
	ram.leap = Vector2(4.2, 0)
	ram.hit.hitstop = 18
	ram.hit.stun = 60
	ram.hit.push = 9.0

	var rocket := _finisher(moves, "flying_kick", "rocket_kick", "Rocket kick")
	rocket.leap = Vector2(5.4, -2.2)
	rocket.hit.hitstop = 12
	rocket.hit.kills = true
	rocket.hit.launch = Vector2(4.6, -3.6)

	var whirlwind := _finisher(moves, "spin_sweep", "whirlwind", "Whirlwind")
	whirlwind.hit.box = Rect2(-44, -30, 88, 30)
	whirlwind.hit.hitstop = 14
	whirlwind.hit.back_ticks = Vector2i(12, 17)
	whirlwind.hit.launch = Vector2(2.4, -5.4)

	var breaker := _finisher(moves, "uppercut", "sky_breaker", "Sky breaker")
	breaker.leap = Vector2(3.4, 0)
	breaker.hit.hitstop = 20
	breaker.hit.launch = Vector2(0.9, -6.0)


## What he learned in the ring, long before the axe. He wears his old gloves.
static func _add_boxing(moves: Dictionary[String, Move]) -> void:
	# Under the blow and out behind whoever threw it.
	var weave := _boxing(moves, SLIP, "Weave")
	weave.startup = [_box(0, 0, 2), _box(0, 1, 2), _box(0, 2, 4), _box(0, 3, 4), _box(0, 4, 2)]
	weave.recovery = [_box(0, 5, 4), _box(0, 6, 8)]
	weave.hit = null
	weave.dodges = Vector2i(1, 15)
	weave.glide = 26.0
	weave.gets_behind = true
	weave.counter = "slip_counter"

	var hook := _boxing(moves, "slip_counter", "Spinning hook")
	hook.startup = [_box(1, 0, 3), _box(1, 1, 1)]
	hook.active = [_box(1, 1, 1), _box(1, 2, 3)]
	hook.recovery = [_box(1, 2, 3), _box(1, 3, 6), _box(1, 4, 5), _box(1, 5, 3)]
	hook.leap = Vector2(1.6, 0)
	hook.dodges = Vector2i(0, 8)
	hook.hit = _hit(Rect2(-4, -34, 28, 26), 14, 11, 54, 1.6)
	hook.hit.spins = true
	hook.hit.shake = 3.0

	# Through the whole crowd. They only notice once he stands still.
	var ghost := _boxing(moves, "ghost_counter", "Ghost walk")
	ghost.finishes = SLIP
	weave.finisher = ghost.id
	ghost.startup = [_box(0, 0, 1), _box(0, 1, 2), _box(0, 2, 7), _box(0, 3, 7), _box(0, 4, 2), _box(0, 5, 5), _box(1, 5, 12)]
	ghost.active = [_box(1, 5, 2)]
	ghost.recovery = [_box(1, 5, 16)]
	ghost.glide = 100.0
	ghost.glide_ticks = 15
	ghost.dodges = Vector2i(0, 37)
	ghost.hit = _hit(Rect2(-112, -38, 124, 38), 18, 20, 0, 0.0)
	ghost.hit.both_sides = true
	ghost.hit.launch = Vector2(1.2, -5.0)
	ghost.hit.shake = 6.0

	_burst(_boxing(moves, "body_hook", "Flurry"), 3)
	var flurry := moves["body_hook"]
	flurry.last_hit.launch = Vector2(0.7, -4.2)
	var liver := _boxing(moves, "liver_shot", "Liver shot")
	liver.finishes = flurry.id
	flurry.finisher = liver.id
	_burst(liver, 6)
	liver.hit.damage = 1
	liver.last_hit.damage = 12
	liver.last_hit.hitstop = 24
	liver.last_hit.stun = 110
	liver.last_hit.shake = 7.0

	var charging := _boxing(moves, HAYMAKER, "Haymaker")
	charging.startup = [_box(3, 0, 1)]
	charging.hit = null
	for level in 3:
		var thrown := _thrown(moves, "haymaker_%d" % (level + 1), "Haymaker", level)
		thrown.hit = _hit(Rect2(-2, -36, 32, 34), [14, 26, 42][level], [9, 14, 22][level], [36, 50, 60][level], [3.5, 6.5, 9.0][level])
		thrown.hit.bowls = level > 0
		thrown.hit.rebounds = level > 1
		thrown.hit.shake = [2.0, 5.0, 9.0][level]
	var knockout := _thrown(moves, KNOCKOUT, "Knockout", 2)
	knockout.finishes = HAYMAKER
	charging.finisher = knockout.id
	knockout.hit = _hit(Rect2(-2, -38, 36, 38), Zombie.MAX_HEALTH, 30, 0, 9.0)
	knockout.hit.kills = true
	knockout.hit.one_target = true
	knockout.hit.bowls = true
	knockout.hit.rebounds = true
	knockout.hit.launch = Vector2(7.0, -3.4)
	knockout.hit.shake = 10.0


## Left, right, left, right, and one from the floor.
static func _burst(move: Move, pairs: int) -> void:
	move.startup = [_box(2, 0, 3)]
	for pair in pairs:
		move.beats.append_array([pair * 8, pair * 8 + 4])
		move.active.append_array([_box(2, 1, 4), _box(2, 2, 4)])
	move.loop_ticks = 8
	move.loop_end = move.startup_ticks() + pairs * 8
	move.beats.append(pairs * 8 + 6)
	move.active.append_array([_box(2, 3, 6), _box(2, 4, 3)])
	move.recovery = [_box(2, 4, 2), _box(2, 5, 8), _box(2, 6, 5)]
	move.leap = Vector2(1.8, 0)
	move.hit = _hit(Rect2(0, -26, 26, 22), 3, 2, 26, 0.0)
	move.hit.low = true
	move.last_hit = _hit(Rect2(0, -32, 27, 30), 9, 13, 30, 0.0)
	move.last_hit.low = true
	move.last_hit.shake = 4.0


static func _thrown(moves: Dictionary[String, Move], id: String, title: String, level: int) -> Move:
	var move := _boxing(moves, id, title)
	var row := 6 + level
	move.startup = [_box(row, 0, 5), _box(row, 1, 2)]
	move.active = [_box(row, 1, 2), _box(row, 2, 3)]
	move.recovery = [_box(row, 2, 4), _box(row, 3, 13), _box(row, 4, 8), _box(1, 5, 4)]
	move.leap = Vector2(3.4 + level, 0)
	return move


## Winding up: faster and with a bigger glove the longer he holds it.
static func winding_up(level: int, tick: int) -> Cel:
	return _box(3 + level, tick / (4 - level) % 6, 1)


static func _boxing(moves: Dictionary[String, Move], id: String, title: String) -> Move:
	var move := _move(moves, id, title, true)
	move.bare_hands = true
	return move


static func _box(row: int, column: int, ticks: int) -> Cel:
	var cel := Cel.new(BOXING, row, column, ticks)
	cel.size = BOXING_SIZE
	cel.middle = BOXING_SIZE / 2
	return cel


## With the axe in hand. They never stick, and leave the axe clean.
static func _add_axe_finishers(moves: Dictionary[String, Move]) -> void:
	var low := _swing(7, 2)
	low.overlay = _up_trail(2)
	var high := _swing(4, 7)
	high.overlay = _up_trail(3)
	high.mirrored = true
	var rising := _move(moves, "rising_axe", "Rising axe", true)
	rising.finishes = "uppercut"
	moves["uppercut"].axe_finisher = rising.id
	rising.startup = [_swing(9, 5), low]
	rising.active = [high]
	rising.recovery = [_swing(5, 12), _swing(3, 8)]
	rising.jump_cancel = true
	rising.wears_axe = true
	rising.leap = Vector2(3.4, 0)
	rising.hit = _hit(Rect2(-2, -44, 32, 44), 18, 18, 0, 0.0)
	rising.hit.launch = Vector2(0.9, -6.0)
	rising.hit.shake = 6.0

	var whirl := _move(moves, "axe_whirlwind", "Axe whirlwind", true)
	whirl.finishes = "spin_sweep"
	moves["spin_sweep"].axe_finisher = whirl.id
	whirl.startup = [_big(WHIRLWIND, 7, 5)]
	for eighth in 8:
		whirl.active.append(_big(WHIRLWIND, eighth, 4))
	whirl.recovery = [_big(WHIRLWIND, 8, 12), _big(WHIRLWIND, 9, 12)]
	whirl.throw_tick = whirl.startup_ticks() + Cel.length_of(whirl.active)
	whirl.hit = _hit(Rect2(-52, -36, 104, 36), 16, 8, 0, 0.0)
	whirl.hit.both_sides = true
	whirl.hit.back_ticks = Vector2i(16, 24)
	whirl.hit.launch = Vector2(2.6, -4.6)
	whirl.hit.shake = 5.0

	var chop := _move(moves, FALLING_CHOP, "Falling chop", true)
	chop.finishes = "drop_kick"
	chop.is_air = true
	chop.wears_axe = true
	chop.startup = [_big(CHOP, 0, 7)]
	chop.active = [_big(CHOP, 1, 3), _big(CHOP, 2, 60)]
	chop.landing = [_big(CHOP, 3, 6), _big(CHOP, 4, 40), _big(CHOP, 5, 28)]
	chop.leap = Vector2(1.2, 2.0)
	chop.rebound = Vector2(-0.4, 5.0)
	chop.hit = _hit(Rect2(-6, -44, 34, 30), Zombie.MAX_HEALTH, 14, 0, 0.0)
	chop.hit.kills = true
	chop.hit.one_target = true
	chop.hit.shake = 8.0
	chop.cuts = true


static func _finisher(moves: Dictionary[String, Move], special: String, id: String, title: String) -> Move:
	var base := moves[special]
	var move := _move(moves, id, title, true)
	move.finishes = special
	move.startup = base.startup
	move.active = base.active
	move.recovery = base.recovery
	move.jump_cancel = base.jump_cancel
	move.leap = base.leap
	move.falls_down = base.falls_down
	move.hit = _hit(base.hit.box, base.hit.damage, base.hit.hitstop, base.hit.stun, base.hit.push)
	move.hit.launch = base.hit.launch
	move.hit.bowls = base.hit.bowls
	move.hit.both_sides = base.hit.both_sides
	move.hit.shake = 6.0
	base.finisher = id
	return move


static func _add_axe_moves(moves: Dictionary[String, Move]) -> void:
	var chop := _move(moves, "axe_chop", "Axe chop")
	chop.startup = [_swing(3, 3), _swing(5, 2)]
	chop.active = [_swing(6, 3)]
	chop.recovery = [_swing(7, 6), _swing(2, 4)]
	chop.swings_axe = true
	chop.wears_axe = true
	chop.leap = Vector2(1.2, 0)
	chop.hit = _hit(Rect2(0, -34, 26, 28), 11, 7, 22, 1.0)
	chop.chains = {"a": "axe_rise", "b": "axe_swing", "down_a": "sweep", "down_b": "low_kick"}

	var rise := _move(moves, "axe_rise", "Rising chop")
	rise.startup = [_swing(9, 4)]
	rise.active = [_swing(8, 3)]
	rise.recovery = [_swing(7, 6), _swing(3, 4)]
	rise.swings_axe = true
	rise.wears_axe = true
	rise.leap = Vector2(1.6, 0)
	rise.hit = _hit(Rect2(0, -28, 26, 26), 11, 7, 24, 1.0)
	rise.chains = {"b": "axe_swing", "down_a": "sweep", "down_b": "low_kick"}

	var swing := _move(moves, "axe_swing", "Full swing")
	swing.startup = [_swing(3, 2), _swing(4, 3), _swing(5, 4)]
	swing.active = [_swing(6, 2), _swing(8, 3)]
	swing.recovery = [_swing(9, 9), _swing(2, 5)]
	swing.swings_axe = true
	swing.wears_axe = true
	swing.leap = Vector2(2.0, 0)
	swing.hit = _hit(Rect2(0, -36, 28, 34), 19, 11, 28, 2.6)
	swing.hit.shake = 3.0

	var heavy := _move(moves, AXE_HEAVY, "Axe slam")
	heavy.startup = [_swing(4, 6), _swing(5, 9)]
	heavy.active = [_swing(6, 2), _swing(8, 4)]
	heavy.recovery = [_swing(9, 14), _swing(2, 6)]
	heavy.swings_axe = true
	heavy.wears_axe = true
	heavy.leap = Vector2(3.0, 0)
	heavy.hit = _hit(Rect2(-2, -38, 32, 38), 32, 14, 0, 0.0)
	heavy.hit.launch = Vector2(2.0, -3.6)
	heavy.hit.shake = 5.0

	var kick_free := _move(moves, AXE_KICK_FREE, "Kick free", true)
	kick_free.startup = [_with_stuck_axe(_body(6, 6, 4)), _with_stuck_axe(_body(6, 8, 3))]
	kick_free.active = [_with_stuck_axe(_body(6, 9, 4))]
	kick_free.recovery = [_with_stuck_axe(_body(6, 9, 5)), _with_stuck_axe(_body(6, 10, 6)), _with_stuck_axe(_body(7, 0, 5))]
	kick_free.hit = _hit(Rect2(0, -26, 26, 18), 10, 9, 0, 0.0)
	kick_free.hit.launch = Vector2(2.6, -2.4)
	kick_free.hit.shake = 3.0

	var throwing := _move(moves, AXE_THROW, "Axe throw")
	var windup := _new(4, 0, 7)
	windup.overlay = _axe_only(5)
	throwing.startup = [windup]
	throwing.active = [_new(4, 1, 3)]
	throwing.recovery = [_new(4, 2, 9), _new(4, 3, 5), _new(4, 4, 4)]
	throwing.throw_tick = throwing.startup_ticks()
	throwing.hit = null


static func _move(moves: Dictionary[String, Move], id: String, title: String, special := false) -> Move:
	var move := Move.new()
	move.id = id
	move.title = title
	move.is_special = special
	moves[id] = move
	return move


static func _hit(box: Rect2, damage: int, hitstop: int, stun: int, push: float) -> Hit:
	var hit := Hit.new()
	hit.box = box
	hit.damage = damage
	hit.hitstop = hitstop
	hit.stun = stun
	hit.push = push
	return hit


static func _thrown_axe_hit() -> Hit:
	var hit := _hit(Rect2(), Zombie.MAX_HEALTH, 12, 0, 0.0)
	hit.title = "Thrown axe"
	hit.kills = true
	hit.launch = Vector2(2.4, -3.0)
	hit.shake = 4.0
	return hit


## Acid sent back by a parry. It always kills a Spitter, and hurts others.
static func _acid_hit(kills: bool) -> Hit:
	var hit := _hit(Rect2(), Spitter.SPIT_HEALTH, 10, 0, 0.0)
	hit.kills = kills
	hit.launch = Vector2(2.0, -3.0)
	hit.shake = 3.0
	return hit


static func aim(step: int) -> Cel:
	return Cel.new(AIM, 0, step - Gun.LOWEST)


static func _parry(column: int, ticks := 1) -> Cel:
	return Cel.new(PARRY, 0, column, ticks)


static func _bowl_hit() -> Hit:
	var hit := _hit(Rect2(), 6, 4, 0, 0.0)
	hit.launch = Vector2(1.6, -2.6)
	return hit


static func _body(row: int, column: int, ticks := 1, mirrored := false) -> Cel:
	return Cel.new(BODY, row, column, ticks, mirrored)


## Frame 0 to 9 of the swing: the hero with the axe on top.
static func _swing(frame: int, ticks: int) -> Cel:
	# The last frame has no body of its own and shares the one before it.
	var body := mini(frame, 8)
	var cel := Cel.new(SWINGS, 4 + body / 5, body % 5, ticks)
	cel.size = SWING_SIZE
	cel.overlay = _axe_only(frame)
	return cel


## One frame of the spinning sweep's full turn.
static func _turn(frame: int, ticks: int) -> Cel:
	return Cel.new(SPIN, 0, frame, ticks)


static func _with_stuck_axe(cel: Cel) -> Cel:
	cel.overlay = _axe_only(7)
	return cel


## The axe swinging upward, with a trail below it.
static func _up_trail(column: int) -> Cel:
	var cel := Cel.new(BackAxe.PARTS, 0, column)
	cel.size = SWING_SIZE
	return cel


static func _big(sheet: Texture2D, column: int, ticks: int) -> Cel:
	var cel := Cel.new(sheet, 0, column, ticks)
	cel.size = BIG_SIZE
	cel.middle = BIG_SIZE / 2
	return cel


## Four drawings of taking a weapon from where it hangs. Backward, it goes back.
static func drawing_steps(weapon: CarriedWeapon) -> Array[Cel]:
	if weapon == null:
		return []
	if weapon.gun == null:
		return [axe_reach, axe_reach, axe_lift, axe_ready]
	if weapon.gun.is_bazooka:
		var shouldered := aim(0)
		shouldered.overlay = weapon.gun.drawing(0)
		return [axe_reach, axe_reach, shouldered, shouldered]
	var sheet := RIFLE_DRAW if weapon.is_big() else HANDGUN_DRAW
	var bodies: Array[Cel] = [_new(1, 1), _new(1, 1), Cel.new(AIM, 0, 2), Cel.new(BODY, 7, 1)]
	if weapon.gun.is_ray:
		sheet = RAY_DRAW
	if weapon.is_big():
		bodies = [axe_reach, axe_reach, Cel.new(AIM, 0, 6), Cel.new(BODY, 7, 1)]
	for step in range(1, 4):
		var body := bodies[step]
		bodies[step] = Cel.new(body.sheet, body.row, body.column)
		bodies[step].overlay = Cel.new(sheet, 0, step)
		bodies[step].overlay.size = 64
		bodies[step].overlay.middle = 32
	return bodies


static func has_weapon_drawn(cel: Cel) -> bool:
	return has_axe_drawn(cel) or cel.sheet in [HANDGUN_HIT, RIFLE_HIT, SpardaMoves.BLADE, SpardaMoves.WHIP]


## The axe is part of this drawing, so it isn't on his back.
static func has_axe_drawn(cel: Cel) -> bool:
	return cel.overlay != null or cel.sheet in [WHIRLWIND, CHOP]


static func _axe_only(frame: int) -> Cel:
	var cel := Cel.new(SWINGS, frame / 5, frame % 5)
	cel.size = SWING_SIZE
	return cel


static func _row(sheet: Texture2D, ticks: Array[int]) -> Array[Cel]:
	var cels: Array[Cel] = []
	for column in ticks.size():
		cels.append(Cel.new(sheet, 0, column, ticks[column]))
	return cels


static func _carrying(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(CARRYING, row, column, ticks)
	cel.size = 64
	cel.middle = 32
	return cel


static func _new(row: int, column: int, ticks := 1) -> Cel:
	return Cel.new(NEW, row, column, ticks)
