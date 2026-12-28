class_name Wave
extends RefCounted
## One fight on the street: where the screen locks, and who walks in when.

class Arrival:
	var tick: int
	var from_right: bool
	var spits: bool

	func _init(p_tick: int, p_from_right: bool, p_spits: bool) -> void:
		tick = p_tick
		from_right = p_from_right
		spits = p_spits

## The screen locks with this spot in the middle once the hero reaches it.
var center := 0.0
var arrivals: Array[Arrival] = []


## `plan` has one entry per zombie: the tick it arrives, negative from the left.
## `spitters` are the places in the plan taken by a Spitter.
static func create(p_center: float, plan: Array[int], spitters: Array[int] = []) -> Wave:
	var wave := Wave.new()
	wave.center = p_center
	for i in plan.size():
		wave.arrivals.append(Arrival.new(absi(plan[i]), plan[i] > 0, i in spitters))
	return wave
