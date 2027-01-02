class_name MoveLoop
extends RefCounted
## Plays a move over and over at half speed, with a rest in between, for the move list.

const REST_TICKS := 24
const SLOWDOWN := 2
## Falling can take any time in a fight. Here it is cut short.
const LONGEST_CEL := 14
## How long the haymaker charges here.
const CHARGE_TICKS := 42


static func cel_at(move: Move, tick: int, with_axe: bool) -> Cel:
	var cels := _cels_of(move)
	if move.falls_down:
		cels += HeroMoves.get_up
	return play(cels, tick, HeroMoves.axe_ready if with_axe else HeroMoves.idle[0])


static func _cels_of(move: Move) -> Array[Cel]:
	var cels: Array[Cel] = []
	if HeroMoves.HAYMAKER in [move.id, move.finishes]:
		for i in CHARGE_TICKS:
			cels.append(HeroMoves.winding_up(mini(i * 3 / CHARGE_TICKS, 2), i))
	if move.id == HeroMoves.HAYMAKER:
		move = HeroMoves.named("haymaker_3")
	cels += move.startup + move.active + move.recovery + move.landing
	if move.counter != "":
		cels += _cels_of(HeroMoves.named(move.counter))
	return cels


static func play(cels: Array[Cel], tick: int, rest: Cel) -> Cel:
	var total := REST_TICKS
	for cel in cels:
		total += mini(cel.ticks, LONGEST_CEL)
	var left := tick / SLOWDOWN % total - REST_TICKS
	if left < 0:
		return rest
	for cel in cels:
		left -= mini(cel.ticks, LONGEST_CEL)
		if left < 0:
			return cel
	return cels[-1]
