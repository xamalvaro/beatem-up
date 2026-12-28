class_name SwordScene
extends RefCounted
## The trade with the pizza trader, up to Dante with Sparda's Sword. There are
## two of them. This moves the hero from beat to beat, and SwordSceneView draws
## everyone else. tools/draw_trader.py draws the pictures.

enum Kind { AMULET, DELIVERY }

signal beat_started(beat: String)

const SHEET: Texture2D = preload("res://assets/trader/hero.png")
const CELL := 128
const FLOOR := 20
## Where everyone stands, from the left of the room.
const HERO_AT := 172.0
const TRADER_AT := 200.0
## How far before his own place and past the trader he can still trade.
const REACH := 20.0
const WALK_TICKS := 14
## Each beat is: its name, its ticks, and the hero's drawings as column and
## ticks. The last one stays until the beat is over.
const BEATS: Dictionary[Kind, Array] = {
	Kind.AMULET: [
		["deal", 50, [[0, 1]]],
		["bite", 46, [[1, 20], [2, 1]]],
		["freeze", 66, [[3, 1]]],
		["laugh", 88, [[4, 1]]],
		["pull", 44, [[4, 1]]],
		["throw", 26, [[4, 1]]],
		["grab", 44, [[4, 14], [5, 1]]],
		["raise", 34, [[6, 1]]],
		["lightning", 58, [[7, 1]]],
		["burn", 76, [[8, 18], [9, 18], [10, 18], [11, 1]]],
		["pose", 110, [[12, 44], [13, 34], [14, 1]]],
	],
	Kind.DELIVERY: [
		["deal", 50, [[0, 1]]],
		["bite", 46, [[1, 20], [2, 1]]],
		["nothing", 72, [[21, 1]]],
		["arrive", 58, [[21, 1]]],
		["present", 40, [[21, 14], [15, 1]]],
		["open", 58, [[15, 1]]],
		["stab", 34, [[16, 10], [17, 1]]],
		["fall", 50, [[18, 14], [19, 1]]],
		["dead", 130, [[19, 1]]],
		["crack", 70, [[19, 1]]],
		["shatter", 60, [[20, 1]]],
		["bill", 110, [[20, 24], [14, 1]]],
	],
}
## The beats where he looks at the door.
const LOOKS_LEFT: Array[String] = ["arrive", "present", "open", "stab", "fall", "dead", "crack"]
## When the sword is his.
const GETS_SWORD: Dictionary[Kind, String] = {Kind.AMULET: "lightning", Kind.DELIVERY: "shatter"}

var kind: Kind
## Left edge of the room.
var left := 0.0
var beat := ""
## Ticks since the beat began.
var beat_tick := 0
## What he gave away, for the picture of it.
var traded_weapons: Array[CarriedWeapon] = []
var traded_armor: Array[String] = []
var _hero: Hero
var _from := 0.0
var _index := -1
var _age := 0


func _init(p_kind: Kind, hero: Hero, room_left: float) -> void:
	kind = p_kind
	left = room_left
	_hero = hero
	_from = hero.position.x
	hero.start_scene()


static func length_of(which: Kind) -> int:
	var total := 0
	for one: Array in BEATS[which]:
		total += one[1]
	return total


## How far the beat is, from 0 to 1.
func progress() -> float:
	return float(beat_tick) / BEATS[kind][_index][1]


## True while the screen says he is dead. He isn't.
func fakes_the_end() -> bool:
	return beat in ["dead", "crack"]


## Returns true once it is over.
func tick() -> bool:
	_age += 1
	beat_tick += 1
	if _index < 0 or beat_tick >= BEATS[kind][_index][1]:
		if _index == BEATS[kind].size() - 1:
			_hero.end_scene()
			return true
		_next_beat()
	if _age == WALK_TICKS:
		traded_weapons = _hero.weapons()
		traded_armor = _hero.armor.duplicate()
		_hero.give_everything_away()
	_hero.position.x = lerpf(_from, left + HERO_AT, minf(float(_age) / WALK_TICKS, 1.0))
	_hero.facing = -1 if beat in LOOKS_LEFT else 1
	_hero.show_scene(_drawing())
	return false


func _next_beat() -> void:
	_index += 1
	beat_tick = 0
	beat = BEATS[kind][_index][0]
	if beat == GETS_SWORD[kind]:
		_hero.take_sparda()
		# Whatever happened before, Dante starts fresh.
		_hero.heal(Hero.MAX_HEALTH)
	beat_started.emit(beat)


func _drawing() -> Cel:
	var left_over := beat_tick
	var drawings: Array = BEATS[kind][_index][2]
	var column: int = drawings[-1][0]
	for one: Array in drawings:
		if left_over < one[1]:
			column = one[0]
			break
		left_over -= one[1]
	var cel := Cel.new(SHEET, 0, column)
	cel.size = CELL
	cel.middle = CELL / 2
	cel.below = FLOOR
	return cel
