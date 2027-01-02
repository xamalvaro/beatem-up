class_name CoachMoves
extends RefCounted
## How he fights with the old coach's gloves: fists only, quick on his feet, weak
## in the air. Good boxing fills the KO Meter, and a full one turns his next
## special into a knockout. tools/draw_coach.py draws all of it.

const MOVES: Texture2D = preload("res://assets/coach/moves.png")
const GLOVES: Texture2D = preload("res://assets/coach/gloves.png")
## His other drawings, as the boxer.
const BOXER: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/coach/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/coach/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/coach/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/coach/parry.png"),
	HeroMoves.BANDAGING: preload("res://assets/coach/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/coach/special_kills.png"),
	HeroMoves.CHIEF_KILL: preload("res://assets/coach/chief_kill.png"),
}
const SIZE := 64
## The first punch for each button.
const INSTEAD_OF: Dictionary[String, String] = {
	"jab": "coach_jab", "front_kick": "coach_hook", "sweep": "coach_gut", "low_kick": "coach_scoop"}
const IN_AIR := "coach_dive"
const SPECIALS: Array[Dictionary] = [
	{"motion": "623", "button": "attack_a", "move": "coach_uppercut"},
	{"motion": "236", "button": "attack_a", "move": "coach_charge"},
	{"motion": "236", "button": "attack_b", "move": "coach_haymaker"},
	{"motion": "214", "button": "attack_b", "move": "coach_haymaker"},
	{"motion": "236", "button": "attack_a", "move": "coach_charge", "either_way": true},
]
const STOPPED_BY_GLOVES: Array[String] = ["coach_jab", "coach_cross"]
const WALK_SHARE := 1.15
## He can't be hit again this soon after a blow that didn't stop him.
const ARMOR_SAFE := 24

const KO_FULL := 100.0
## The second and the third punch of a chain. The first one is a loose hit.
const KO_FOR_CHAIN: Array[float] = [0.0, 5.0, 9.0]
const KO_FOR_SPECIAL := 8.0
const KO_FOR_PARRY := 20.0
## For each point of damage he takes.
const KO_FOR_DAMAGE := 0.8
const KO_AFTER_MISS := 50.0

static var idle: Array[Cel] = [_cel(0, 0, 8), _cel(0, 1, 8), _cel(0, 2, 8), _cel(0, 3, 8)]
static var step: Array[Cel] = [_cel(1, 0, 6), _cel(1, 1, 4), _cel(1, 2, 6), _cel(1, 3, 4)]
static var crouch := _cel(8, 0)
## For the scene.
static var looks_at_gloves := _cel(16, 0)
static var cheers := _cel(16, 1)
static var taps_gloves := _cel(16, 2)


## What a landed move adds to the meter. A knockout adds nothing.
static func ko_for(move: Move, chain_step: int) -> float:
	if move.finishes != "":
		return 0.0
	return KO_FOR_SPECIAL if move.is_special else KO_FOR_CHAIN[mini(chain_step, KO_FOR_CHAIN.size() - 1)]


static func add_to(moves: Dictionary[String, Move]) -> void:
	_add_straights(moves)
	_add_hooks(moves)
	_add_low_and_air(moves)
	_add_specials(moves)
	_add_knockouts(moves)


## S, S, S: jab, cross, and a rip under the chin.
static func _add_straights(moves: Dictionary[String, Move]) -> void:
	var jab := _move(moves, "coach_jab", "Snap jab")
	jab.startup = [_cel(2, 0, 3)]
	jab.active = [_cel(2, 1, 3)]
	jab.recovery = [_cel(2, 2, 3), _cel(2, 3, 4)]
	jab.leap = Vector2(1.2, 0)
	jab.hit = _hit(Rect2(0, -30, 23, 16), 6, 5, 18, 0.7)
	jab.chains = {"a": "coach_cross", "b": "coach_hook", "down_a": "coach_gut", "down_b": "coach_scoop"}

	var cross := _move(moves, "coach_cross", "Cross")
	cross.startup = [_cel(3, 0, 4)]
	cross.active = [_cel(3, 1, 3)]
	cross.recovery = [_cel(3, 2, 5), _cel(3, 3, 5)]
	cross.leap = Vector2(1.9, 0)
	cross.hit = _hit(Rect2(0, -30, 25, 16), 8, 7, 22, 1.0)
	cross.chains = {"a": "coach_rip", "b": "coach_turn", "down_a": "coach_gut", "down_b": "coach_scoop"}

	var rip := _move(moves, "coach_rip", "Rip")
	rip.startup = [_cel(4, 0, 6)]
	rip.active = [_cel(4, 1, 4)]
	rip.recovery = [_cel(4, 2, 7), _cel(4, 3, 5), _cel(4, 4, 3)]
	rip.leap = Vector2(1.8, 0)
	rip.hit = _hit(Rect2(-2, -38, 24, 36), 15, 11, 0, 0.0)
	rip.hit.launch = Vector2(1.2, -4.2)
	rip.hit.shake = 3.0


## D, D, D: two hooks to the body, and a hammer over the top.
static func _add_hooks(moves: Dictionary[String, Move]) -> void:
	var hook := _move(moves, "coach_hook", "Body hook")
	hook.startup = [_cel(5, 0, 7)]
	hook.active = [_cel(5, 1, 3)]
	hook.recovery = [_cel(5, 2, 6), _cel(5, 3, 6)]
	hook.leap = Vector2(1.6, 0)
	hook.hit = _hit(Rect2(0, -24, 23, 20), 11, 8, 26, 0.9)
	hook.hit.low = true
	hook.chains = {"a": "coach_cross", "b": "coach_turn", "down_a": "coach_gut", "down_b": "coach_scoop"}

	var turn := _move(moves, "coach_turn", "Turning hook")
	turn.startup = [_cel(6, 0, 6)]
	turn.active = [_cel(6, 1, 3)]
	turn.recovery = [_cel(6, 2, 7), _cel(6, 3, 6)]
	turn.leap = Vector2(1.9, 0)
	turn.hit = _hit(Rect2(0, -28, 24, 24), 12, 9, 30, 1.0)
	turn.hit.shake = 2.0
	turn.hit.low = true
	turn.chains = {"a": "coach_rip", "b": "coach_hammer", "down_a": "coach_gut", "down_b": "coach_scoop"}

	var hammer := _move(moves, "coach_hammer", "Hammer")
	hammer.startup = [_cel(7, 0, 7), _cel(7, 1, 3)]
	hammer.active = [_cel(7, 2, 4)]
	hammer.recovery = [_cel(7, 3, 11), _cel(7, 4, 7)]
	hammer.leap = Vector2(2.2, 0)
	hammer.hit = _hit(Rect2(-2, -38, 28, 36), 20, 14, 36, 4.0)
	hammer.hit.bowls = true
	hammer.hit.shake = 5.0


static func _add_low_and_air(moves: Dictionary[String, Move]) -> void:
	var gut := _move(moves, "coach_gut", "Gut shot")
	gut.startup = [_cel(8, 0, 5)]
	gut.active = [_cel(8, 1, 3)]
	gut.recovery = [_cel(8, 2, 6), _cel(8, 3, 5)]
	gut.leap = Vector2(1.6, 0)
	gut.hit = _hit(Rect2(0, -20, 25, 16), 8, 7, 26, 0.6)
	gut.hit.low = true
	gut.chains = {"a": "coach_cross", "b": "coach_turn", "down_b": "coach_scoop"}

	var scoop := _move(moves, "coach_scoop", "Scoop")
	scoop.startup = [_cel(9, 0, 7)]
	scoop.active = [_cel(9, 1, 4)]
	scoop.recovery = [_cel(9, 2, 8), _cel(9, 3, 6)]
	scoop.leap = Vector2(1.6, 0)
	scoop.hit = _hit(Rect2(0, -16, 24, 16), 9, 8, 0, 0.0)
	scoop.hit.launch = Vector2(0.9, -2.8)
	scoop.hit.low = true

	# He belongs on the ground: no kill, and a long landing.
	var dive := _move(moves, IN_AIR, "Diving fist")
	dive.is_air = true
	dive.startup = [_cel(10, 0, 5)]
	dive.active = [_cel(10, 1, 5), _cel(10, 2, 40)]
	dive.landing = [_cel(8, 3, 16)]
	dive.hit = _hit(Rect2(0, -24, 20, 24), 10, 8, 22, 1.4)
	dive.hit.one_target = true


static func _add_specials(moves: Dictionary[String, Move]) -> void:
	var uppercut := _move(moves, "coach_uppercut", "Spring uppercut", true)
	uppercut.startup = [_cel(4, 0, 6)]
	uppercut.active = [_cel(4, 1, 5)]
	uppercut.recovery = [_cel(4, 2, 10), _cel(4, 3, 6), _cel(4, 4, 4)]
	uppercut.leap = Vector2(2.2, 0)
	uppercut.hit = _hit(Rect2(-4, -42, 27, 42), 22, 13, 0, 0.0)
	uppercut.hit.launch = Vector2(0.9, -5.6)
	uppercut.hit.shake = 4.0

	var charge := _move(moves, "coach_charge", "Charging straight", true)
	charge.startup = [_cel(11, 0, 8)]
	charge.active = [_cel(11, 1, 4), _cel(11, 2, 4), _cel(11, 3, 4), _cel(11, 2, 4)]
	charge.recovery = [_cel(11, 4, 8), _cel(11, 5, 6)]
	charge.leap = Vector2(5.0, 0)
	charge.hit = _hit(Rect2(0, -28, 27, 22), 18, 9, 34, 3.6)
	charge.hit.shake = 3.0

	var haymaker := _move(moves, "coach_haymaker", "Haymaker", true)
	haymaker.is_armored = true
	haymaker.startup = [_cel(12, 0, 8), _cel(12, 1, 8), _cel(12, 2, 9), _cel(12, 3, 9)]
	haymaker.active = [_cel(12, 4, 3), _cel(12, 5, 3)]
	haymaker.recovery = [_cel(12, 5, 4), _cel(12, 6, 16), _cel(0, 3, 5)]
	haymaker.leap = Vector2(4.0, 0)
	haymaker.hit = _hit(Rect2(-4, -40, 36, 38), 36, 18, 50, 6.5)
	haymaker.hit.bowls = true
	haymaker.hit.shake = 7.0


## The same inputs with a full meter.
static func _add_knockouts(moves: Dictionary[String, Move]) -> void:
	var uppercut := _knockout(moves, "coach_uppercut", "ko_uppercut", "KO Uppercut")
	uppercut.startup = [_cel(13, 0, 4), _cel(13, 1, 6)]
	uppercut.active = [_cel(13, 2, 4), _cel(13, 3, 4)]
	uppercut.recovery = [_cel(13, 4, 22), _cel(4, 3, 7), _cel(4, 4, 4)]
	uppercut.leap = Vector2(3.4, 0)
	uppercut.hit = _hit(Rect2(-10, -64, 42, 64), Zombie.MAX_HEALTH, 34, 0, 0.0)
	uppercut.hit.launch = Vector2(0.5, -11.0)

	var charge := _knockout(moves, "coach_charge", "ko_charge", "KO Charge")
	charge.startup = [_cel(14, 0, 10)]
	for stride in 5:
		charge.active.append_array([_cel(14, 1, 3), _cel(14, 2, 3), _cel(14, 3, 3)])
	charge.recovery = [_cel(14, 4, 14), _cel(11, 5, 7)]
	charge.leap = Vector2(8.6, 0)
	charge.hit = _hit(Rect2(-6, -36, 38, 36), Zombie.MAX_HEALTH, 16, 0, 0.0)
	charge.hit.launch = Vector2(5.0, -4.4)

	var haymaker := _knockout(moves, "coach_haymaker", "ko_haymaker", "KO Haymaker")
	haymaker.is_armored = true
	haymaker.startup = [_cel(15, 0, 10), _cel(15, 1, 12), _cel(15, 2, 13), _cel(15, 3, 13)]
	haymaker.active = [_cel(15, 4, 4), _cel(15, 5, 4)]
	haymaker.recovery = [_cel(15, 5, 6), _cel(15, 6, 20), _cel(0, 3, 5)]
	haymaker.leap = Vector2(5.0, 0)
	haymaker.hit = _hit(Rect2(-14, -48, 62, 48), Zombie.MAX_HEALTH, 40, 0, 9.0)
	haymaker.hit.bowls = true
	haymaker.hit.rebounds = true
	haymaker.hit.launch = Vector2(7.6, -3.6)
	for move: Move in [uppercut, charge, haymaker]:
		move.hit.kills = true
		move.hit.is_knockout = true
		move.hit.shake = 11.0


static func _knockout(moves: Dictionary[String, Move], special: String, id: String, title: String) -> Move:
	var move := _move(moves, id, title, true)
	move.finishes = special
	moves[special].finisher = id
	return move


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


static func _cel(row: int, column: int, ticks := 1) -> Cel:
	var cel := Cel.new(MOVES, row, column, ticks)
	cel.size = SIZE
	cel.middle = SIZE / 2
	return cel
