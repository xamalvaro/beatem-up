class_name CoachScene
extends StreetScene
## The old coach on his bench. He gives up his gloves, a bell rings, and the
## hero is a boxer again. CoachView draws the coach and everything around it.

## He never says whom he means.
const LINES: Dictionary[String, Array] = {
	"short": ["COACH", "You're a little short, kid. So was the best I ever trained."],
	"who": ["ROOKIE", "Yeah? Anybody I'd know?"],
	"plumber": ["COACH", "Before your time. Back then, even the referee was a plumber."],
	"deal": ["COACH", "Leave the hardware on the bench. All you need is these, and a bite of chocolate."],
	"bye": ["COACH", "Box smart and that meter fills up. Then put their lights out!"],
}
const BEATS: Array[Array] = [
	["walk", 26], ["short", 230], ["who", 150], ["plumber", 240], ["deal", 270], ["toss", 34], ["look", 44],
	["bell", 84], ["box", 78], ["cheer", 64], ["bye", 230]]
## How close he has to be to talk to him.
const REACH := 34.0
## He stands this far to the left of the bench.
const ROOM := 30.0
## When his clothes change, in the middle of the bell.
const CHANGES_AT := 54
const SHADOW_BOXING: Array[String] = ["coach_jab", "coach_cross", "coach_rip"]

var coach_x := 0.0
var _from := 0.0


func _init(hero: Hero, p_coach_x: float) -> void:
	super(hero)
	beats = BEATS
	lines = LINES
	coach_x = p_coach_x
	_from = hero.position.x


static func total_ticks() -> int:
	return _length_of(BEATS)


func _move_hero() -> void:
	if beat == "walk" and _walk_hero_to(coach_x - ROOM):
		return
	_hero.position.x = coach_x - ROOM
	_hero.facing = 1
	match beat:
		"toss", "look":
			_hero.show_standing(HeroMoves.guard)
		"bell":
			if beat_tick >= CHANGES_AT:
				_change()
			_hero.show_standing(CoachMoves.looks_at_gloves if _hero.has_coach else HeroMoves.guard)
		"box":
			_hero.show_standing(_shadow_boxing(beat_tick))
		"cheer":
			_hero.show_standing(CoachMoves.cheers if beat_tick > 12 else CoachMoves.taps_gloves)
		"bye":
			_hero.show_standing(Cel.at(CoachMoves.idle, beat_tick, true))
		_:
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))


static func _shadow_boxing(tick: int) -> Cel:
	var cels: Array[Cel] = []
	for id in SHADOW_BOXING:
		var move := HeroMoves.named(id)
		cels += move.startup + move.active + move.recovery
	return Cel.at(cels + CoachMoves.idle, tick)


## The chocolate heals him, whatever happened before.
func _change() -> void:
	if _hero.has_coach:
		return
	_hero.take_coach_gloves()
	_hero.heal(Hero.MAX_HEALTH)


## Skipping the scene must not skip the gloves.
func _finish() -> void:
	_change()
	super()
