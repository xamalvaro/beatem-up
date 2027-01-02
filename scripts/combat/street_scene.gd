class_name StreetScene
extends RefCounted
## A scene in the middle of a level: beats that follow each other, lines that
## can be tapped away, and the hero moved along. Each scene fills in the rest,
## and a view of its own draws it.

signal beat_started(beat: String)

## A line can be tapped away after this long.
const READ_TICKS := 75
## A tap only counts after this long without another press, so buttons still
## being mashed from the last fight don't rush through the scene.
const CALM_TICKS := 30
const HERO_SPEED := 1.75

var beat := ""
var beat_tick := 0
var skip := SkipHold.new()
## Each beat and its ticks.
var beats: Array[Array] = []
## Who says what, by beat.
var lines: Dictionary[String, Array] = {}
var _index := -1
var _calm := 0
var _hero: Hero


func _init(hero: Hero) -> void:
	_hero = hero
	hero.start_scene()


func progress() -> float:
	return clampf(float(beat_tick) / beats[_index][1], 0.0, 1.0) if _index >= 0 else 0.0


## Returns true once it is over, or the player held the button to skip it.
func step(frame: InputFrame) -> bool:
	beat_tick += 1
	var is_tap := SkipHold.is_tap(frame)
	var tapped := lines.has(beat) and beat_tick > READ_TICKS and is_tap and _calm >= CALM_TICKS
	_calm = 0 if is_tap else _calm + 1
	if _index < 0 or tapped or beat_tick >= beats[_index][1]:
		if _index == beats.size() - 1:
			_finish()
			return true
		_index += 1
		beat_tick = 0
		beat = beats[_index][0]
		beat_started.emit(beat)
	if skip.tick(frame):
		_finish()
		return true
	_move_hero()
	return false


## Walks him toward `x`. Returns true while he is still on his way.
func _walk_hero_to(x: float) -> bool:
	var gap := x - _hero.position.x
	_hero.position.x += clampf(gap, -HERO_SPEED, HERO_SPEED)
	if absf(gap) <= HERO_SPEED:
		return false
	_hero.facing = 1 if gap > 0.0 else -1
	_hero.show_standing(Cel.at(HeroMoves.run, beat_tick, true))
	return true


func _move_hero() -> void:
	pass


func _finish() -> void:
	_hero.end_scene()


static func _length_of(all_beats: Array[Array]) -> int:
	var total := 0
	for one: Array in all_beats:
		total += one[1]
	return total


## Ticks until this beat is over.
func ticks_left() -> int:
	return beats[_index][1] - beat_tick if _index >= 0 else 0
