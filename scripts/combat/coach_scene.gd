class_name CoachScene
extends StreetScene
## The old coach on his bench. He gives up his gloves, and the hero is a boxer
## again. There are two of them: a glove knocks him out and he gets up at nine, or
## they go for a run at sunrise. CoachView draws everything but the hero in the room.

enum Kind { TEN_COUNT, MORNING_RUN }

## He never says whom he means.
const LINES: Dictionary[String, Array] = {
	"short": ["COACH", "You're a little short, kid. So was the best I ever trained."],
	"who": ["ROOKIE", "Anybody I'd know?"],
	"think": ["COACH", "Leave the hardware here. Now think fast!"],
	"what": ["ROOKIE", "Think wh-"],
	"nine": ["COACH", "Nine. He always got up at nine, too."],
	"lace": ["COACH", "Leave the hardware here and lace up. We're going for a run."],
	"faster": ["COACH", "Pick it up! My grandma's faster, and she's one of THEM!"],
	"chased": ["ROOKIE", "Coach? They're right behind me!"],
	"good": ["COACH", "Good! Don't let 'em catch you!"],
	"early": ["COACH", "He never skipped a morning run, either."],
	"bye": ["COACH", "Box smart and that meter fills up. Then put their lights out!"],
}
const BEATS: Dictionary[Kind, Array] = {
	Kind.TEN_COUNT: [
		["walk", 26], ["short", 230], ["who", 110], ["think", 170], ["what", 40], ["glove", 9], ["bonk", 56], ["blackout", 40],
		["count", 272], ["up", 110], ["wake", 30], ["nine", 200], ["bye", 230]],
	Kind.MORNING_RUN: [
		["walk", 26], ["short", 230], ["who", 110], ["lace", 210], ["toss", 34], ["leave", 30],
		["jog", 90], ["faster", 210], ["chased", 150], ["good", 130], ["sprint", 110], ["hoodie", 84], ["sunrise", 130], ["wake", 30],
		["early", 200], ["bye", 230]],
}
## The beats in the ring and by the water. Nobody sees the room then.
const AWAY: Array[String] = ["count", "up", "jog", "faster", "chased", "good", "sprint", "hoodie", "sunrise"]
const IN_THE_RING: Array[String] = ["count", "up"]
## The first beat after he changed.
const CHANGES_IN: Dictionary[Kind, String] = {Kind.TEN_COUNT: "up", Kind.MORNING_RUN: "hoodie"}
## How close he has to be to talk to him.
const REACH := 34.0
## He stands this far to the left of the bench.
const ROOM := 30.0
const NUMBER_TICKS := 34
const COUNTED := 8

var kind := Kind.TEN_COUNT
var coach_x := 0.0


func _init(p_kind: Kind, hero: Hero, p_coach_x: float) -> void:
	super(hero)
	kind = p_kind
	beats.assign(BEATS[kind])
	lines = LINES
	coach_x = p_coach_x
	beat_started.connect(_on_beat)


static func length_of(which: Kind) -> int:
	var all_beats: Array[Array] = []
	all_beats.assign(BEATS[which])
	return _length_of(all_beats)


func is_away() -> bool:
	return beat in AWAY


## The number he is at, from one to eight.
func number() -> int:
	return mini(beat_tick / NUMBER_TICKS + 1, COUNTED)


func _on_beat(now: String) -> void:
	if now == CHANGES_IN[kind]:
		_change()


func _move_hero() -> void:
	if beat == "walk" and _walk_hero_to(coach_x - ROOM):
		return
	_hero.position.x = coach_x - ROOM
	_hero.facing = 1
	match beat:
		"bonk", "blackout", "count":
			_hero.show_standing(Cel.at(HeroMoves.knocked_out, beat_tick if beat == "bonk" else 999))
		"toss":
			_hero.show_standing(HeroMoves.guard)
		"wake":
			_hero.show_standing(CoachMoves.looks_at_gloves)
		"nine", "early":
			_hero.show_standing(CoachMoves.looks_at_gloves if beat_tick < 60 else Cel.at(CoachMoves.idle, beat_tick, true))
		"bye":
			_hero.show_standing(Cel.at(CoachMoves.idle, beat_tick, true))
		_:
			if not _hero.has_coach:
				_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))


## The coach shares his chocolate, so whatever happened before, he starts fresh.
func _change() -> void:
	if _hero.has_coach:
		return
	_hero.take_coach_gloves()
	_hero.heal(Hero.MAX_HEALTH)


## Skipping the scene must not skip the gloves.
func _finish() -> void:
	_change()
	super()
