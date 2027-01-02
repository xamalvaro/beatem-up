class_name ChiefEntrance
extends RefCounted
## How the Chief arrives: his own fire engine crashes into the street, he chops
## his way out of it, and the two of them talk. This keeps the time and moves
## the hero. ChiefEntranceView draws the rest.

signal beat_started(beat: String)

## Who says what. Taps skip ahead to the next line.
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
const HERO_SPEED := 1.75
## A line can be tapped away after this long. Long enough that buttons still
## being mashed from the last fight don't rush through the scene.
const READ_TICKS := 75

var beat := ""
var beat_tick := 0
var left := 0.0
var skip := SkipHold.new()
var _index := -1
var _hero: Hero


func _init(hero: Hero, view_left: float) -> void:
	_hero = hero
	left = view_left
	hero.start_scene()


static func total_ticks() -> int:
	var total := 0
	for one: Array in BEATS:
		total += one[1]
	return total


func progress() -> float:
	return clampf(float(beat_tick) / BEATS[_index][1], 0.0, 1.0) if _index >= 0 else 0.0


## Where the Chief is once he is out, from the left of the screen.
func chief_x() -> float:
	match beat:
		"step_out":
			return DOOR_AT
		"walk":
			return lerpf(DOOR_AT, CHIEF_AT, progress())
	return CHIEF_AT


## Returns true once it is over, or the player held the button to skip it.
func step(frame: InputFrame) -> bool:
	beat_tick += 1
	var tapped := LINES.has(beat) and beat_tick > READ_TICKS and SkipHold.is_tap(frame)
	if _index < 0 or tapped or beat_tick >= BEATS[_index][1]:
		if _index == BEATS.size() - 1:
			_finish()
			return true
		_index += 1
		beat_tick = 0
		beat = BEATS[_index][0]
		beat_started.emit(beat)
	if skip.tick(frame):
		_finish()
		return true
	_move_hero()
	return false


## He walks to his place, then watches.
func _move_hero() -> void:
	var gap := left + HERO_AT - _hero.position.x
	_hero.position.x += clampf(gap, -HERO_SPEED, HERO_SPEED)
	_hero.facing = -1
	if absf(gap) > HERO_SPEED:
		_hero.facing = 1 if gap > 0.0 else -1
		_hero.show_standing(Cel.at(HeroMoves.run, beat_tick, true))
		return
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
	_hero.end_scene()
