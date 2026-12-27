class_name Wave
extends RefCounted
## One fight on the street: where the screen locks, and who walks in when.

class Arrival:
	var tick: int
	var from_right: bool

	func _init(p_tick: int, p_from_right: bool) -> void:
		tick = p_tick
		from_right = p_from_right

## The screen locks with this spot in the middle once the hero reaches it.
var center := 0.0
var arrivals: Array[Arrival] = []


## `plan` has one entry per zombie: the tick it arrives, negative from the left.
static func create(p_center: float, plan: Array[int]) -> Wave:
	var wave := Wave.new()
	wave.center = p_center
	for tick in plan:
		wave.arrivals.append(Arrival.new(absi(tick), tick > 0))
	return wave
