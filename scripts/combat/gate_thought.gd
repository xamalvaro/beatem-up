class_name GateThought
extends StreetScene
## After the last wave of the gym the gate is still closed. He remembers the
## hooks, and says what to look for: the Doc's notes. Not where they are.

const LINES: Dictionary[String, Array] = {
	"locked": ["ROOKIE", "Locked. And those are our old hooks, mine and Daniel's. What did we use to lift?"],
	"notes": ["ROOKIE", "The Doc wrote down everything about us. His notes must still be in this gym."],
}
const BEATS: Array[Array] = [["turn", 30], ["locked", 270], ["notes", 270]]


func _init(hero: Hero) -> void:
	super(hero)
	beats = BEATS
	lines = LINES


static func total_ticks() -> int:
	return _length_of(BEATS)


func _move_hero() -> void:
	_hero.facing = 1
	_hero.show_standing(HeroMoves.arms_crossed if beat == "notes" else Cel.at(HeroMoves.idle, beat_tick, true))
