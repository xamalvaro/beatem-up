class_name MoveList
extends RefCounted
## What the move list shows. The tests play every entry, so it can't be wrong.

## Keys: S punch, D kick, J jump, E pick up, T throw, A parry, F aim, Q next weapon,
## I bag, and arrows for a hero who faces right: r, dr, d, dl, l, u.
## "+" is at the same time, ">" is one after the other, "/" is either one.
## "hold" means keep the next one down for a while, then let go.
## An entry with `chain` only works after two hits.
const TWO_HITS: Array[String] = ["S", ">", "S"]
const MOVES: Array[Dictionary] = [
	{"move": "jab", "keys": ["S"]},
	{"move": "front_kick", "keys": ["D"]},
	{"move": "sweep", "keys": ["d", "+", "S"], "note": "trips"},
	{"move": "low_kick", "keys": ["d", "+", "D"]},
	{"move": "drop_kick", "keys": ["J", ">", "S", "/", "D"], "note": "kills one, then he is down"},
	{"move": "shove", "keys": ["d", "dr", "r", "+", "S"], "note": "knocks over a line"},
	{"move": "flying_kick", "keys": ["d", "dr", "r", "+", "D"], "note": "kills one, then he is down"},
	{"move": "spin_sweep", "keys": ["d", "dl", "l", "+", "D"], "note": "hits both sides"},
	{"move": "uppercut", "keys": ["r", "d", "dr", "+", "S"], "note": "launches, then jump"},
]
const PARRY: Dictionary = {"title": "Parry", "keys": ["A"], "notes": [
	"Tap just before a hit, from any side.",
	"It stuns, and acid flies back.",
	"Miss: he is open and waits a second."]}
const SPECIAL_KILL: Dictionary = {"title": "Special kill", "keys": ["E"], "notes": [
	"A combo makes a weak zombie glow.",
	"Press it up close, between moves.",
	"It earns a bandage for your bag."]}
const FINISHERS: Array[Dictionary] = [
	{"move": "battering_ram", "keys": ["d", "dr", "r", "+", "S"], "chain": true, "note": "one zombie flies through the line"},
	{"move": "rocket_kick", "keys": ["d", "dr", "r", "+", "D"], "chain": true, "note": "kills all in line, then he is down"},
	{"move": "whirlwind", "keys": ["d", "dl", "l", "+", "D"], "chain": true, "note": "throws everyone around you"},
	{"move": "sky_breaker", "keys": ["r", "d", "dr", "+", "S"], "chain": true, "note": "launches, then jump and kick"},
]
## Learned in the Old Gym. They only work with bare hands.
const BOXING: Array[Dictionary] = [
	{"move": "slip", "keys": ["d", "+", "A", ">", "S"], "note": "ducks behind him, then hits"},
	{"move": "body_hook", "keys": ["d", ">", "d", "+", "S"], "note": "keep tapping S for more"},
	{"move": "haymaker", "keys": ["hold", "S"], "note": "hold longer, hit harder"},
]
const BOXING_FINISHERS: Array[Dictionary] = [
	{"move": "ghost_counter", "keys": ["d", "+", "A"], "chain": true, "note": "walks through the crowd"},
	{"move": "liver_shot", "keys": ["d", ">", "d", "+", "S"], "chain": true, "note": "fast punches, one heavy end"},
	{"move": "knockout", "keys": ["hold", "S"], "chain": true, "note": "kills one, knocks over more"},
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
## Shown only while he has the sword, so it stays a surprise.
const SPARDA_COMBOS: Array[Dictionary] = [
	{"title": "Sword", "moves": ["sword_cut", "sword_rise", "sword_drop"], "keys": ["S", ">", "S", ">", "S"], "note": "wide cuts, the last one splits"},
	{"title": "Scythe", "moves": ["scythe_hook", "scythe_back", "scythe_lift"], "keys": ["D", ">", "D", ">", "D"], "note": "hits both sides, then launches"},
	{"title": "Demon whip", "moves": ["sword_cut", "whip_lash", "whip_yank"], "keys": ["S", ">", "D", ">", "S"], "note": "pulls in whoever is far away"},
]
const SPARDA_FINISHERS: Array[Dictionary] = [
	{"title": "Greatsword slam", "moves": ["greatsword_slam"], "keys": ["r", "d", "dr", "+", "S"], "note": "cracks the street"},
	{"title": "Spinning scythe", "moves": ["spinning_scythe"], "keys": ["d", "dl", "l", "+", "D"], "note": "throws everyone around him"},
	{"title": "Devil's leash", "moves": ["devils_leash"], "keys": ["d", "dr", "r", "+", "S"], "note": "throws a whole line behind him"},
]
## Shown only while he wears the coach's gloves.
const COACH_COMBOS: Array[Dictionary] = [
	{"title": "Jab, cross, rip", "moves": ["coach_jab", "coach_cross", "coach_rip"], "keys": ["S", ">", "S", ">", "S"], "note": "fast, the last one launches"},
	{"title": "Hook, hook, hammer", "moves": ["coach_hook", "coach_turn", "coach_hammer"], "keys": ["D", ">", "D", ">", "D"], "note": "heavy, gets under a guard"},
	{"title": "Gut shot, scoop", "moves": ["coach_gut", "coach_scoop"], "keys": ["d", "+", "S", ">", "d", "+", "D"], "note": "low, then off their feet"},
]
const COACH_KNOCKOUTS: Array[Dictionary] = [
	{"title": "KO Uppercut", "moves": ["ko_uppercut"], "keys": ["r", "d", "dr", "+", "S"], "note": "up and out of sight"},
	{"title": "KO Charge", "moves": ["ko_charge"], "keys": ["d", "dr", "r", "+", "S"], "note": "straight through the whole line"},
	{"title": "KO Haymaker", "moves": ["ko_haymaker"], "keys": ["d", "dr", "r", "+", "D"], "note": "slow, but nothing stops it"},
]
const GUN_CARDS: Array[Dictionary] = [
	{"title": "Pick up a gun", "keys": ["E"], "note": "one big weapon, two small", "shows": "pickup"},
	{"title": "Aim", "keys": ["F"], "note": "hold it, he stands still", "shows": "aim"},
	{"title": "Shoot", "keys": ["F", "+", "S"], "note": "hold F, press S", "shows": "shoot"},
	{"title": "Turn the gun", "keys": ["F", "+", "u", "/", "d"], "note": "for zombies in the air", "shows": "turn"},
	{"title": "Empty? Hit with it", "keys": ["F", "+", "S"], "note": "bullets load by themselves", "shows": "club"},
	{"title": "Next weapon", "keys": ["Q"], "note": "between moves", "shows": "swap"},
]
const GUN_NOTES: Array[Array] = [
	["Handgun", "A shot keeps your combo going:", ["S", ">", "S", ">", "F", "+", "S"], "then a finisher"],
	["Rifle", "Slow, but one bullet knocks down the whole line.", ["I"], "opens the bag: bandages, armor and weapons"],
]
