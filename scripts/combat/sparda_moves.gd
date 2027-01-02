class_name SpardaMoves
extends RefCounted
## Everything he does with Sparda's Sword. It is a sword, a scythe or a whip,
## depending on the buttons of the combo. tools/draw_sparda.py draws it, and
## tools/draw_dante.py draws him.

const BLADE: Texture2D = preload("res://assets/sparda/blade_moves.png")
const WHIP: Texture2D = preload("res://assets/sparda/whip_moves.png")
const ON_BACK: Texture2D = preload("res://assets/sparda/on_back.png")
## His other drawings, as Dante.
const DANTE: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/dante/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/dante/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/dante/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/dante/parry.png"),
	HeroMoves.CARRYING: preload("res://assets/dante/carrying.png"),
	HeroMoves.BANDAGING: preload("res://assets/dante/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/dante/special_kills.png"),
	HeroMoves.CHIEF_KILL: preload("res://assets/dante/chief_kill.png"),
}
## The first move of a combo. The buttons after it pick the form.
const INSTEAD_OF: Dictionary[String, String] = {"jab": "sword_cut", "front_kick": "scythe_hook"}
const FLOOR := 20
const BLADE_SIZE := 128
const WHIP_SIZE := 256
const BACK_SIZE := 96
## After a swing he stands ready this long, then lifts the sword onto his back.
const READY_TICKS := 46
const LIFT_TICKS := 12
const READY_ROW := 8


static func add_to(moves: Dictionary[String, Move]) -> void:
	_add_sword(moves)
	_add_scythe(moves)
	_add_whip(moves)
	_add_finishers(moves)


static func uses_sword(move: Move) -> bool:
	return move.startup[0].sheet in [BLADE, WHIP]


## `left` counts down to 0, when the sword is on his back.
static func ready_at(left: int) -> Cel:
	if left >= LIFT_TICKS:
		return _blade(READY_ROW, 0)
	return _blade(READY_ROW, 1 if left >= LIFT_TICKS / 2 else 2)


static func on_back(cel: Cel) -> HeldCel:
	var place := BackAxe.for_drawing(cel)
	var part := Cel.new(ON_BACK, 0, int(place.lies_flat))
	part.size = BACK_SIZE
	part.middle = BACK_SIZE / 2
	return HeldCel.new(part, place.offset, place.is_behind)


## S, S, S: three wide cuts.
static func _add_sword(moves: Dictionary[String, Move]) -> void:
	var cut := _move(moves, "sword_cut", "Demon cut")
	cut.startup = [_blade(0, 0, 7), _blade(0, 1, 5)]
	cut.active = [_blade(0, 2, 2), _blade(0, 3, 3)]
	cut.recovery = [_blade(0, 3, 5), _blade(0, 4, 13)]
	cut.leap = Vector2(1.6, 0)
	cut.hit = _hit(Rect2(-4, -44, 54, 44), 22, 11, 30, 1.2, 3.5)
	cut.chains = {"a": "sword_rise", "b": "whip_lash", "down_a": "sweep", "down_b": "low_kick"}

	var rise := _move(moves, "sword_rise", "Demon rise")
	rise.startup = [_blade(1, 0, 8)]
	rise.active = [_blade(1, 1, 2), _blade(1, 2, 3)]
	rise.recovery = [_blade(1, 2, 5), _blade(1, 3, 13)]
	rise.leap = Vector2(1.8, 0)
	rise.hit = _hit(Rect2(-4, -56, 54, 56), 22, 12, 34, 1.2, 4.0)
	rise.chains = {"a": "sword_drop", "b": "scythe_lift", "down_a": "sweep", "down_b": "low_kick"}

	var drop := _move(moves, "sword_drop", "Demon splitter")
	drop.startup = [_blade(2, 0, 7), _blade(2, 1, 5)]
	drop.active = [_blade(2, 2, 2), _blade(2, 3, 4)]
	drop.recovery = [_blade(2, 3, 8), _blade(2, 4, 16)]
	drop.leap = Vector2(2.0, 0)
	drop.hit = _hit(Rect2(-4, -52, 56, 52), 38, 18, 34, 3.2, 7.0)
	drop.cuts = true


## D, D, D: slower and wider, on both sides.
static func _add_scythe(moves: Dictionary[String, Move]) -> void:
	var hook := _move(moves, "scythe_hook", "Scythe hook")
	hook.startup = [_blade(3, 0, 8), _blade(3, 1, 7)]
	hook.active = [_blade(3, 2, 2), _blade(3, 3, 3)]
	hook.recovery = [_blade(3, 3, 7), _blade(3, 4, 14)]
	hook.leap = Vector2(1.4, 0)
	hook.hit = _hit(Rect2(0, -44, 62, 44), 24, 11, 36, 0.0, 3.5)
	# The hook drags them a little closer.
	hook.hit.pull_to = 24.0
	hook.chains = {"a": "sword_rise", "b": "scythe_back", "down_a": "sweep", "down_b": "low_kick"}

	var back := _move(moves, "scythe_back", "Scythe reversal")
	back.startup = [_blade(4, 0, 8)]
	back.active = [_blade(4, 1, 3), _blade(4, 2, 2), _blade(4, 3, 4)]
	back.recovery = [_blade(4, 3, 4), _blade(4, 4, 12)]
	back.hit = _hit(Rect2(-60, -50, 112, 50), 24, 12, 36, 0.8, 4.0)
	back.hit.both_sides = true
	back.hit.back_ticks = Vector2i(5, 9)
	back.chains = {"a": "sword_drop", "b": "scythe_lift", "down_a": "sweep", "down_b": "low_kick"}

	var lift := _move(moves, "scythe_lift", "Scythe lift")
	lift.startup = [_blade(5, 0, 7), _blade(5, 1, 3)]
	lift.active = [_blade(5, 2, 3), _blade(5, 3, 3)]
	lift.recovery = [_blade(5, 3, 7), _blade(5, 4, 16)]
	lift.leap = Vector2(2.0, 0)
	lift.jump_cancel = true
	lift.hit = _hit(Rect2(-6, -62, 66, 62), 30, 16, 0, 0.0, 6.0)
	lift.hit.launch = Vector2(0.7, -5.2)


## S, D, S: the blade comes apart, grabs whoever is far away, and is a sword
## again when they arrive.
static func _add_whip(moves: Dictionary[String, Move]) -> void:
	var lash := _move(moves, "whip_lash", "Demon whip")
	lash.startup = [_whip(0, 0, 5), _whip(0, 1, 4), _whip(0, 2, 2)]
	lash.active = [_whip(0, 3, 2), _whip(0, 4, 4)]
	lash.recovery = [_whip(0, 4, 5), _whip(0, 3, 5), _whip(0, 2, 6)]
	lash.hit = _hit(Rect2(0, -36, 124, 32), 12, 10, 48, 0.0, 3.0)
	lash.hit.pull_to = 28.0
	lash.chains = {"a": "whip_yank", "b": "scythe_lift", "down_a": "sweep", "down_b": "low_kick"}

	var yank := _move(moves, "whip_yank", "Yank and cut")
	yank.startup = [_whip(1, 0, 9), _whip(1, 1, 4), _whip(1, 2, 3)]
	yank.active = [_whip(1, 3, 2), _whip(1, 4, 4)]
	yank.recovery = [_whip(1, 4, 7), _whip(1, 5, 15)]
	yank.leap = Vector2(1.6, 0)
	yank.hit = _hit(Rect2(-4, -50, 58, 50), 32, 18, 34, 3.0, 7.0)
	yank.cuts = true


## In place of the shove, the uppercut and the spinning sweep at the end of a chain.
static func _add_finishers(moves: Dictionary[String, Move]) -> void:
	var slam := _finisher(moves, "uppercut", "greatsword_slam", "Greatsword slam")
	slam.startup = [_blade(6, 0, 5), _blade(6, 1, 4), _blade(6, 2, 2)]
	slam.active = [_blade(6, 3, 5)]
	slam.recovery = [_blade(6, 4, 7), _blade(6, 5, 7), _blade(6, 6, 6)]
	slam.leap = Vector2(2.4, 0)
	slam.hit = _hit(Rect2(-6, -66, 74, 66), 34, 26, 0, 0.0, 12.0)
	slam.cuts = true
	slam.hit.launch = Vector2(2.2, -5.0)

	var spin := _finisher(moves, "spin_sweep", "spinning_scythe", "Spinning scythe")
	spin.startup = [_blade(7, 0, 8)]
	for eighth in 8:
		spin.active.append(_blade(7, eighth + 1, 3))
	spin.recovery = [_blade(7, 1, 4), _blade(7, 9, 9)]
	spin.hit = _hit(Rect2(-64, -40, 128, 40), 30, 13, 0, 0.0, 8.0)
	spin.hit.both_sides = true
	spin.hit.back_ticks = Vector2i(10, 18)
	spin.hit.launch = Vector2(3.4, -4.8)

	var leash := _finisher(moves, "shove", "devils_leash", "Devil's leash")
	leash.startup = [_whip(2, 0, 5), _whip(2, 1, 5)]
	leash.active = [_whip(2, 2, 6)]
	leash.recovery = [_whip(2, 3, 4), _whip(2, 4, 5), _whip(2, 5, 7), _whip(2, 6, 5)]
	leash.hit = _hit(Rect2(-4, -48, 128, 48), 30, 24, 0, 0.0, 9.0)
	leash.hit.launch = Vector2(0.0, -6.2)
	leash.hit.pull_to = -64.0


static func _finisher(moves: Dictionary[String, Move], special: String, id: String, title: String) -> Move:
	var move := _move(moves, id, title)
	move.is_special = true
	move.finishes = special
	moves[special].sword_finisher = id
	return move


static func _move(moves: Dictionary[String, Move], id: String, title: String) -> Move:
	var move := Move.new()
	move.id = id
	move.title = title
	moves[id] = move
	return move


static func _hit(box: Rect2, damage: int, hitstop: int, stun: int, push: float, shake: float) -> Hit:
	var hit := Hit.new()
	hit.box = box
	hit.damage = damage
	hit.hitstop = hitstop
	hit.stun = stun
	hit.push = push
	hit.shake = shake
	return hit


static func _blade(row: int, column: int, ticks := 1) -> Cel:
	return _cel(BLADE, BLADE_SIZE, row, column, ticks)


static func _whip(row: int, column: int, ticks := 1) -> Cel:
	return _cel(WHIP, WHIP_SIZE, row, column, ticks)


static func _cel(sheet: Texture2D, size: int, row: int, column: int, ticks: int) -> Cel:
	var cel := Cel.new(sheet, row, column, ticks)
	cel.size = size
	cel.middle = size / 2
	cel.below = FLOOR
	return cel
