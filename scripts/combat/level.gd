class_name Level
extends RefCounted
## What makes one street different from another: how long it is, its waves, and
## what the hero learns on the way.

## Where the three waves of a block start.
const WAVE_CENTERS: Array[float] = [400.0, 740.0, 1110.0]

const GYM_LENGTH := 1600.0
## Losing to the rival starts him here, at the last wave.
const GYM_RETRY := 810.0
## The rival comes once the hero is this far from the end, inside the ring.
const RING_ENTRY := 250.0

var title := ""
## Inside the gym there are no blocks, doors or hydrant. It is as long as its picture.
var is_gym := false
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
## Winning it goes on to the Old Gym instead of the start screen.
var leads_on := false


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
	level.leads_on = true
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


## Level 2: the gym he used to train in, and his old rival in the ring.
static func old_gym() -> Level:
	var level := Level.new()
	level.title = "LEVEL 2"
	level.is_gym = true
	level.blocks = 0
	level.waves = [
		# Every wave mixes in the zombies and Spitters of level 1.
		Wave.create(260.0, [12, 90, -200, 300, 420], [3], [1, 4]),
		Wave.create(540.0, [12, -60, 150, -300, 420, 520], [2], [1, 4]),
		Wave.create(800.0, [12, 80, -160, 320, -420, 520, 620], [2, 5], [1, 3, 6]),
		Wave.create(1060.0, [12, -40, 120, -240, 360, -460, 560, 660], [2, 6], [1, 4, 7]),
	]
	level.retry_wave = 4
	# His old boxing comes back to him here. The last wave is for trying it out.
	level.skills.specials = Skills.SPECIALS.duplicate()
	level.lessons = {1: "slip", 2: "body_hook", 3: "haymaker"}
	return level


static func _first_waves() -> Array[Wave]:
	return [
		Wave.create(WAVE_CENTERS[0], [12, 90, -240]),
		Wave.create(WAVE_CENTERS[1], [12, -36, 180, -360, 480], [2]),
		Wave.create(WAVE_CENTERS[2], [12, -30, 90, -240, 360, -540, 660], [2, 5]),
	]


func length() -> float:
	return GYM_LENGTH if is_gym else blocks * StreetRun.BLOCK


func last_block() -> float:
	return GYM_RETRY if is_gym else length() - StreetRun.BLOCK


## The Chief comes once every wave is cleared and the hero gets here.
func chief_at() -> float:
	return length() - (RING_ENTRY if is_gym else 60.0)


func hydrant_at() -> float:
	return length() - 170.0
