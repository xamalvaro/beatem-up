class_name PhoneCall
extends StreetScene
## The end of the Old Gym: the phone on the wall rings, and the Doc is on the
## line. PhoneCallView draws it, in text bubbles.

const LINES: Dictionary[String, Array] = {
	"best": ["THE DOC", "Good evening, Rookie. Daniel was my best test so far. And you broke him."],
	"tests": ["THE DOC", "Every fighter in that gym was a test. You're the only one who never changed."],
	"hospital": ["THE DOC", "Come see me at the Hospital. I'd love to know why."],
	"book": ["ROOKIE", "Book me in, Doc. And this time, I'm bringing the gloves."],
}
const BEATS: Array[Array] = [
	["quiet", 50], ["ring", 110], ["pick_up", 24], ["best", 270], ["tests", 280], ["hospital", 220], ["click", 40], ["book", 220], ["leave", 30]]
## From the left edge of the screen.
const PHONE_AT := 198.0

var phone_x := 0.0


func _init(hero: Hero, view_left: float) -> void:
	super(hero)
	beats = BEATS
	lines = LINES
	phone_x = view_left + PHONE_AT


static func total_ticks() -> int:
	return _length_of(BEATS)


func _move_hero() -> void:
	if beat != "quiet":
		_hero.facing = 1 if phone_x >= _hero.position.x else -1
	match beat:
		"tests", "hospital":
			_hero.show_standing(HeroMoves.arms_crossed)
		"book", "leave":
			_hero.show_standing(HeroMoves.guard)
		_:
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))
