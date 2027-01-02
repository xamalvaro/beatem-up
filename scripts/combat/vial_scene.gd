class_name VialScene
extends StreetScene
## The end of level 1: where the Chief fell lies a vial of the same "vitamins"
## the hero took as a boxer. VialSceneView draws it.

const LINES: Dictionary[String, Array] = {
	"read": ["ROOKIE", "Doc's vitamins? I took these before every fight."],
	"wonder": ["ROOKIE", "So this is what got the Chief. Then how come I'm still me?"],
	"vow": ["ROOKIE", "Hold that thought, Doc. I'm coming in for a checkup."],
}
const BEATS: Array[Array] = [
	["glint", 90], ["walk", 70], ["pick_up", 44], ["hold_up", 40], ["read", 220], ["wonder", 250], ["vow", 220], ["leave", 50]]
## How far from the vial he stops.
const REACH := 9.0
## He needs this much room, so it never lies at the edge of the screen.
const SIDE := 70.0

var vial_x := 0.0
var _from := 1


func _init(hero: Hero, fell_at: float, view_left: float) -> void:
	super(hero)
	beats = BEATS
	lines = LINES
	vial_x = clampf(fell_at, view_left + SIDE, view_left + StreetRun.VIEW - SIDE)
	_from = 1 if vial_x >= hero.position.x else -1


static func total_ticks() -> int:
	return _length_of(BEATS)


func is_picked_up() -> bool:
	return beat not in ["", "glint", "walk"] and not (beat == "pick_up" and beat_tick < 20)


func is_held_up() -> bool:
	return is_picked_up() and beat not in ["pick_up", "leave"]


func _move_hero() -> void:
	match beat:
		"glint":
			_hero.facing = _from
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))
			return
		"walk":
			if _walk_hero_to(vial_x - REACH * _from):
				return
	_hero.position.x = vial_x - REACH * _from
	_hero.facing = _from
	match beat:
		"pick_up":
			_hero.show_standing(Cel.at(HeroMoves.crouch, beat_tick))
		"wonder":
			_hero.show_standing(HeroMoves.arms_crossed if beat_tick > 110 else HeroMoves.idle[0])
		"leave":
			_hero.show_standing(HeroMoves.guard)
		_:
			_hero.show_standing(Cel.at(HeroMoves.idle, beat_tick, true))


func _finish() -> void:
	_hero.position.x = vial_x - REACH * _from
	super()
