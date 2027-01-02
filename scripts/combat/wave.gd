class_name Wave
extends RefCounted
## One fight on the street: where the screen locks, and who walks in when.

class Arrival:
	var tick: int
	var from_right: bool
	var spits: bool
	var boxes := false

	func _init(p_tick: int, p_from_right: bool, p_spits: bool) -> void:
		tick = p_tick
		from_right = p_from_right
		spits = p_spits

const CROWD_PACE := 80

## The screen locks with this spot in the middle once the hero reaches it.
var center := 0.0
var arrivals: Array[Arrival] = []
## More zombies than this wait off screen until there is room.
var max_alive := 4


## `plan` has one entry per zombie: the tick it arrives, negative from the left.
## `spitters` are the places in the plan taken by a Spitter,
## and `boxers` those taken by a Boxer.
static func create(p_center: float, plan: Array[int], spitters: Array[int] = [], boxers: Array[int] = []) -> Wave:
	var wave := Wave.new()
	wave.center = p_center
	for i in plan.size():
		wave.arrivals.append(Arrival.new(absi(plan[i]), plan[i] > 0, i in spitters))
		wave.arrivals[-1].boxes = i in boxers
	return wave


## Later waves: `count` zombies from both sides, with the Spitters spread out
## between them.
static func crowd(p_center: float, count: int, spitter_count: int, p_max_alive: int) -> Wave:
	var plan: Array[int] = []
	var spitters: Array[int] = []
	for i in count:
		var tick := 12 + i * CROWD_PACE
		plan.append(tick if i % 3 != 1 else -tick)
	for i in spitter_count:
		spitters.append((i + 1) * count / (spitter_count + 1))
	var wave := create(p_center, plan, spitters)
	wave.max_alive = p_max_alive
	return wave
