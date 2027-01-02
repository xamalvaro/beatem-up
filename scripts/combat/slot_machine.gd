class_name SlotMachine
extends RefCounted
## One visit to the slot machine in a room: he pays, three reels roll, and three
## of a kind wins. Luck picks the prize first, and the reels only show it.

signal spun
signal stopped(prize: Prize)

enum Prize { BULLETS, HANDGUN, AXE, RIFLE, JACKET, AMBUSH, RAY, NOTHING }

const COST := 500
## Chances in a hundred, in the order of Prize. What is left wins nothing.
const CHANCES: Array[int] = [24, 12, 10, 5, 5, 8, 2]
const TITLES: Array[String] = ["Bullets", "Handgun", "Axe", "Rifle", "Jacket", "Ambush", "Hydro ray", "Nothing"]
const REELS := 3
## When each reel stops.
const STOPS: Array[int] = [62, 92, 122]
const FIRST_ROLL := 12
const LONGER_ROLL := 8
## The win is shown this long before it drops.
const WIN_TICKS := 75
const JACKPOT_TICKS := 110

var prize := Prize.NOTHING
var spin_tick := -1
## The symbols each reel rolls past. It starts on the second and ends on the second to last.
var strips: Array[Array] = [[0, 6, 2], [3, 6, 1], [4, 6, 0]]
var _pot: ComboPot
var _luck: RandomNumberGenerator
var _shown_for := 0


func _init(pot: ComboPot, luck: RandomNumberGenerator) -> void:
	_pot = pot
	_luck = luck


## Returns true while he stays at the machine. A prize ends the visit.
func tick(frame: InputFrame) -> bool:
	if is_rolling():
		spin_tick += 1
		if spin_tick > STOPS[-1]:
			spin_tick = -1
			_shown_for = 0
			stopped.emit(prize)
		return true
	if has_won():
		_shown_for += 1
		return _shown_for < (JACKPOT_TICKS if prize == Prize.RAY else WIN_TICKS)
	if "attack_a" in frame.pressed:
		_spin()
	return not ("attack_b" in frame.pressed or "jump" in frame.pressed)


func is_rolling() -> bool:
	return spin_tick >= 0


func has_won() -> bool:
	return not is_rolling() and prize != Prize.NOTHING


func can_pay() -> bool:
	return _pot.points >= COST


func points() -> int:
	return _pot.points


static func roll(luck: RandomNumberGenerator) -> Prize:
	var left := luck.randi_range(1, 100)
	for i in CHANCES.size():
		left -= CHANCES[i]
		if left <= 0:
			return i as Prize
	return Prize.NOTHING


static func chance_of(one: Prize) -> int:
	if one != Prize.NOTHING:
		return CHANCES[one]
	return CHANCES.reduce(func(left: int, chance: int) -> int: return left - chance, 100)


## How far a reel has turned, in symbols.
func position_of(reel: int) -> float:
	var end := float(strips[reel].size() - 2)
	if not is_rolling():
		return end
	var gone := minf(float(spin_tick) / STOPS[reel], 1.0)
	return 1.0 + (end - 1.0) * (1.0 - pow(1.0 - gone, 2.2))


func _spin() -> void:
	if not _pot.spend(COST):
		return
	prize = roll(_luck)
	var faces: Array[int] = [prize, prize, prize]
	while prize == Prize.NOTHING and faces.count(faces[0]) == REELS:
		faces = [_any_face(), _any_face(), _any_face()]
	for reel in REELS:
		# It starts from what it shows now.
		var strip: Array = strips[reel].slice(-3)
		while strip.size() < FIRST_ROLL + LONGER_ROLL * reel:
			strip.append(_any_face())
		strip.append_array([faces[reel], _any_face()])
		strips[reel] = strip
	spin_tick = 0
	spun.emit()


func _any_face() -> int:
	return _luck.randi_range(0, CHANCES.size() - 1)
