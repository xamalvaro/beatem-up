class_name RivalEntrance
extends StreetScene
## Daniel waits in the dark of the ring. The hero knows him, and they talk.
## RivalEntranceView draws it.

const LINES: Dictionary[String, Array] = {
	"daniel": ["ROOKIE", "Daniel?!? What happened to you?"],
	"vitamins": ["DANIEL", "Hrrrgh... the vitamins... they made me feel... AMAZING!"],
	"weak": ["ROOKIE", "Even with all those vitamins, you're still the weak Daniel I always beat in the ring."],
	"we_will_see": ["DANIEL", "GRRRAAAH! WELL, WE'LL SEE ABOUT THAT!"],
}
const BEATS: Array[Array] = [
	["dark", 90], ["turn", 64], ["daniel", 190], ["vitamins", 230], ["weak", 240], ["we_will_see", 180], ["bell", 66]]
## From the left edge of the screen.
const HERO_AT := 104.0
const DANIEL_AT := 214.0

var left := 0.0


func _init(hero: Hero, view_left: float) -> void:
	super(hero)
	beats = BEATS
	lines = LINES
	left = view_left


func _move_hero() -> void:
	if _walk_hero_to(left + HERO_AT):
		return
	_hero.facing = 1
	match beat:
		"daniel":
			_hero.show_standing(HeroMoves.flinch if beat_tick < 26 else Cel.at(HeroMoves.idle, beat_tick, true))
		"weak":
			_hero.show_standing(HeroMoves.arms_crossed)
		"we_will_see", "bell":
			_hero.show_standing(HeroMoves.guard)
		_:
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))


func _finish() -> void:
	_hero.position.x = left + HERO_AT
	_hero.facing = 1
	super()
