class_name ChiefEntrance
extends StreetScene
## How the Chief arrives: his own fire engine crashes into the street, he chops
## his way out of it, and the two of them talk. ChiefEntranceView draws it.

const LINES: Dictionary[String, Array] = {
	"ask": ["ROOKIE", "Ayo Chief, what happened to fighting the fires?"],
	"gargle": ["THE CHIEF", "Grwhhh... I love jack."],
	"joke": ["ROOKIE", "Well, at least his taste in shitty food hasn't changed."],
}
const BEATS: Array[Array] = [
	["siren", 84], ["crash", 40], ["smoke", 62], ["first_chop", 40], ["second_chop", 34], ["door", 34],
	["step_out", 46], ["walk", 66], ["ask", 200], ["gargle", 170], ["joke", 210], ["roar", 78]]
## From the left edge of the screen.
const DOOR_AT := 82.0
const CHIEF_AT := 142.0
const HERO_AT := 262.0

var left := 0.0


func _init(hero: Hero, view_left: float) -> void:
	super(hero)
	beats = BEATS
	lines = LINES
	left = view_left


static func total_ticks() -> int:
	return _length_of(BEATS)


## Where the Chief is once he is out, from the left of the screen.
func chief_x() -> float:
	match beat:
		"step_out":
			return DOOR_AT
		"walk":
			return lerpf(DOOR_AT, CHIEF_AT, progress())
	return CHIEF_AT


## He walks to his place, then watches.
func _move_hero() -> void:
	if _walk_hero_to(left + HERO_AT):
		return
	_hero.facing = -1
	match beat:
		"crash":
			_hero.show_standing(HeroMoves.flinch)
		"gargle", "joke":
			_hero.show_standing(HeroMoves.arms_crossed)
		"roar":
			_hero.show_standing(HeroMoves.guard)
		_:
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))


func _finish() -> void:
	_hero.position.x = left + HERO_AT
	_hero.facing = -1
	super()
