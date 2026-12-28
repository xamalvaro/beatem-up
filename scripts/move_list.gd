class_name MoveList
extends RefCounted
## What the move list shows. The tests play every entry, so it can't be wrong.

## Keys: S punch, D kick, J jump, E pick up, T throw, A parry, and arrows for a hero who
## faces right: r, dr, d, dl, l. "+" is at the same time, ">" is one after the other, "/" is either one.
## An entry with `chain` only works after two hits.
const TWO_HITS: Array[String] = ["S", ">", "S"]
const MOVES: Array[Dictionary] = [
	{"move": "jab", "keys": ["S"]},
	{"move": "front_kick", "keys": ["D"]},
	{"move": "sweep", "keys": ["d", "+", "S"], "note": "trips"},
	{"move": "low_kick", "keys": ["d", "+", "D"]},
	{"move": "drop_kick", "keys": ["J", ">", "S", "/", "D"], "note": "kills one, then he is down"},
	{"move": "shove", "keys": ["d", "dr", "r", "+", "S"], "note": "knocks over a line"},
	{"move": "flying_kick", "keys": ["d", "dr", "r", "+", "D"], "note": "bounces off, then he is down"},
	{"move": "spin_sweep", "keys": ["d", "dl", "l", "+", "D"], "note": "hits both sides"},
	{"move": "uppercut", "keys": ["r", "d", "dr", "+", "S"], "note": "launches, then jump"},
]
const PARRY: Dictionary = {"title": "Parry", "keys": ["A"]}
const PARRY_NOTES: Array[String] = [
	"Tap just before a lunge, a grab or acid hits you. The zombie is stunned, and acid flies back.",
	"Miss, and he stumbles. The parry is gone for one second, until the bar over his head is full."]
const FINISHERS: Array[Dictionary] = [
	{"move": "battering_ram", "keys": ["d", "dr", "r", "+", "S"], "chain": true, "note": "one zombie flies through the line"},
	{"move": "rocket_kick", "keys": ["d", "dr", "r", "+", "D"], "chain": true, "note": "tears through all, then he is down"},
	{"move": "whirlwind", "keys": ["d", "dl", "l", "+", "D"], "chain": true, "note": "throws everyone around you"},
	{"move": "sky_breaker", "keys": ["r", "d", "dr", "+", "S"], "chain": true, "note": "launches, then jump and kick"},
]
const QUICK_ENDINGS: Array[Dictionary] = [
	{"move": "low_kick", "keys": ["S"], "chain": true},
	{"move": "front_kick", "keys": ["D"], "chain": true},
	{"move": "sweep", "keys": ["d", "+", "S"], "chain": true},
]
const AXE_MOVES: Array[Dictionary] = [
	{"move": "axe_chop", "keys": ["S"]},
	{"move": "axe_swing", "keys": ["D"]},
	{"move": "axe_heavy", "keys": ["S", "+", "D"]},
	{"move": "axe_throw", "keys": ["T"], "note": "kills one, axe is gone"},
	{"move": "falling_chop", "keys": ["J", ">", "d", "+", "D"], "note": "cuts one, then he is open"},
]
const AXE_FINISHERS: Array[Dictionary] = [
	{"move": "rising_axe", "keys": ["r", "d", "dr", "+", "S"], "chain": true, "note": "launches, then jump"},
	{"move": "axe_whirlwind", "keys": ["d", "dl", "l", "+", "D"], "chain": true, "note": "hits all around, then the axe flies off"},
]
