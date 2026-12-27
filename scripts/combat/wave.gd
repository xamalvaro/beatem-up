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


## `plan` has one entry per zombie: the second it arrives, negative from the left.
static func create(p_center: float, plan: Array[float]) -> Wave:
	var wave := Wave.new()
	wave.center = p_center
	for second in plan:
		wave.arrivals.append(Arrival.new(roundi(absf(second) * 60.0), second > 0.0))
	return wave
