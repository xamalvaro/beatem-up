class_name Level
extends RefCounted
## What makes one street different from another: how long it is, its waves, and
## what the hero learns on the way.

## Where the three waves of a block start.
const WAVE_CENTERS: Array[float] = [400.0, 740.0, 1110.0]

var title := ""
var blocks := 1
var waves: Array[Wave] = []
## After losing to the Chief he tries again from this wave, which is in the
## last block.
var retry_wave := 1
## What he knows at the start.
var skills := Skills.everything()
## The special he learns when a wave is cleared, by the number of the wave.
var lessons: Dictionary[int, String] = {}
## The Chief arrives in a scene, instead of walking in.
var has_entrance := false
## After him, the hero finds the vial.
var has_ending := false


## Level 1 of the story: four waves, a new special after each, then the Chief.
## The easiest inputs come first.
static func first() -> Level:
	var level := Level.new()
	level.title = "LEVEL 1"
	level.blocks = 2
	level.waves = _first_waves()
	level.waves.append(Wave.crowd(StreetRun.BLOCK + WAVE_CENTERS[1], 8, 2, 4))
	level.retry_wave = 4
	level.skills = Skills.new()
	level.lessons = {1: "shove", 2: "spin_sweep", 3: "flying_kick", 4: "uppercut"}
	level.has_entrance = true
	level.has_ending = true
	return level


## Twelve waves with every combo from the start. It was the combat test, and is
## kept for a mode without an end.
static func long_night() -> Level:
	var level := Level.new()
	level.title = "THE LONG NIGHT"
	level.blocks = 4
	level.waves = _first_waves()
	level.retry_wave = 10
	for block in range(1, level.blocks):
		for center in WAVE_CENTERS:
			var number := level.waves.size() + 1
			level.waves.append(Wave.crowd(block * StreetRun.BLOCK + center, number + 4, number / 2, 4 + (number - 1) / 4))
	return level


static func _first_waves() -> Array[Wave]:
	return [
		Wave.create(WAVE_CENTERS[0], [12, 90, -240]),
		Wave.create(WAVE_CENTERS[1], [12, -36, 180, -360, 480], [2]),
		Wave.create(WAVE_CENTERS[2], [12, -30, 90, -240, 360, -540, 660], [2, 5]),
	]


func length() -> float:
	return blocks * StreetRun.BLOCK


func last_block() -> float:
	return length() - StreetRun.BLOCK


## The Chief comes once every wave is cleared and the hero gets here.
func chief_at() -> float:
	return length() - 60.0


func hydrant_at() -> float:
	return length() - 170.0
