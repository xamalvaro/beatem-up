class_name GatePuzzle
extends RefCounted
## The gate in front of the rival's ring hangs on two hooks, one with the
## hero's name and one with Daniel's. The Doc's torn training chart shows which
## plates each of them lifted. He finds the halves in the gym, then hangs up
## the same plates.

signal lifted(plate: Plate)
signal dropped(plate: Plate)
signal loaded(hook: Hook)
## The wrong plates: they fall off, and zombies hear it.
signal slipped(hook: Hook)
signal searched(spot: Spot)
signal found_half(hook: Hook)
signal solved
signal zombies_called(count: int)

## A plate on the floor, in his arms or on a hook.
class Plate:
	var weight: int
	## Where it goes back to after a mistake.
	var home: float
	var x: float
	func _init(p_weight: int, p_x: float) -> void:
		weight = p_weight
		home = p_x
		x = p_x

## One side of the counterweight, and the half of the chart that belongs to it.
class Hook:
	var who: String
	var x: float
	var answer: Array[Plate] = []
	var plates: Array[Plate] = []
	var has_chart := false
	func _init(p_who: String, p_x: float) -> void:
		who = p_who
		x = p_x
	func is_right() -> bool:
		return plates.size() == HOLDS and plates.all(func(plate: Plate) -> bool: return plate in answer)

## Something in the gym he can look behind.
class Spot:
	var x: float
	## How high the key is drawn.
	var height: float
	var clue: String
	var half: Hook
	var hides_zombie := false
	var is_searched := false
	func _init(place: Array) -> void:
		x = place[0]
		height = place[1]
		clue = place[2]

const WEIGHTS: Array[int] = [5, 10, 15, 20, 25, 35]
## Close to the hooks, so he never carries one far.
const PLACES: Array[float] = [1016.0, 1072.0, 1124.0, 1142.0, 1196.0, 1238.0]
## Where he can look: the place, how high the key is drawn, and what the Doc
## writes about it on the other half. One half is in each end of the gym.
const FAR_SPOTS: Array[Array] = [
	[181.0, 46, "where they tie their shoes"],
	[228.0, 66, "with the clothes nobody came back for"],
	[273.0, 84, "behind the first fight of the night"],
	[378.0, 70, "behind the man who stares back at you"],
	[469.0, 70, "below the smallest bags"],
	[525.0, 66, "in the bag I had to tape"]]
const NEAR_SPOTS: Array[Array] = [
	[794.0, 46, "where they lie down to get strong"],
	[852.0, 84, "behind the gold"],
	[916.0, 50, "with the dumbbells next to my hall"],
	[956.0, 52, "where I throw away what failed"],
	[991.0, 78, "behind us, when we were still friends"],
	[1047.0, 66, "with my medicine"]]
const ROOKIE_AT := 1170.0
const DANIEL_AT := 1217.0
const WALL := 1254.0
## Plates on a hook.
const HOLDS := 2
const PLATE_REACH := 9.0
const HOOK_REACH := 12.0
const SPOT_REACH := 13.0
const SEARCH_TICKS := 45
## He walks this much slower with a plate in his arms.
const CARRY_SPEED := 0.72
const RISE_TICKS := 70
## After looking this long, a half he still misses glints.
const HINT_TICKS := 60 * 90

var hooks: Array[Hook] = [Hook.new("ROOKIE", ROOKIE_AT), Hook.new("DANIEL", DANIEL_AT)]
var spots: Array[Spot] = []
## On the floor.
var plates: Array[Plate] = []
var carried: Plate
var slips := 0
var is_solved := false
## Goes up once it is solved.
var open_ticks := 0
## How long he has been looking into the spot in front of him.
var progress := 0
## Nothing can be searched or carried before the last wave is beaten.
var is_on := false
var _hero: Hero
var _looked_for := 0


func _init(hero: Hero, luck: RandomNumberGenerator) -> void:
	_hero = hero
	var weights := _shuffled(WEIGHTS, luck)
	for i in PLACES.size():
		plates.append(Plate.new(weights[i], PLACES[i]))
	var order := _shuffled(plates, luck)
	for i in hooks.size():
		hooks[i].answer.assign(order.slice(i * HOLDS, (i + 1) * HOLDS))
	var whose := _shuffled(hooks, luck)
	for places: Array[Array] in [FAR_SPOTS, NEAR_SPOTS]:
		var here: Array[Spot] = []
		for place in places:
			here.append(Spot.new(place))
		spots.append_array(here)
		var hiding := _shuffled(here, luck)
		hiding[0].half = whose.pop_back()
		hiding[1].hides_zombie = true


static func _shuffled(things: Array, luck: RandomNumberGenerator) -> Array:
	var order := things.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j := luck.randi() % (i + 1)
		var swap: Variant = order[i]
		order[i] = order[j]
		order[j] = swap
	return order


## Call before the arena moves, while nothing locks him in. Returns the input
## the fight gets: a press for a plate is not one for a weapon too, and he
## kneels while he searches.
func step(frame: InputFrame) -> InputFrame:
	if is_solved:
		open_ticks += 1
		return frame
	if not _can_use_hands():
		drop()
	if not is_on:
		return frame
	_looked_for += 1
	var spot := spot_in_reach()
	if spot and frame.direction == Vector2i.ZERO and "pickup" in frame.held:
		return _search(spot, frame)
	progress = 0
	if "pickup" not in frame.pressed or not can_act():
		return frame
	_act()
	return _without_pickup(frame)


func _search(spot: Spot, frame: InputFrame) -> InputFrame:
	progress += 1
	var kneeling := _without_pickup(frame)
	kneeling.is_kneeling = true
	if progress < SEARCH_TICKS:
		return kneeling
	progress = 0
	spot.is_searched = true
	searched.emit(spot)
	if spot.half:
		spot.half.has_chart = true
		_looked_for = 0
		found_half.emit(spot.half)
	if spot.hides_zombie:
		zombies_called.emit(1)
	return kneeling


static func _without_pickup(frame: InputFrame) -> InputFrame:
	var pressed := frame.pressed.duplicate()
	pressed.erase("pickup")
	return InputFrame.create(frame.direction, pressed, frame.held)


## The gate is out of the way: he has beaten it before, or a test skips it.
func open_now() -> void:
	drop()
	is_solved = true
	open_ticks = RISE_TICKS


func is_open() -> bool:
	return open_ticks >= RISE_TICKS


## Something here answers to a tap of pick up.
func can_act() -> bool:
	if not is_on or is_solved or not _can_use_hands():
		return false
	if carried:
		return true
	var hook := hook_in_reach()
	return plate_in_reach() != null or hook != null and not hook.plates.is_empty()


## A hook that is right stays as it is.
func hook_in_reach() -> Hook:
	for hook in hooks:
		if absf(_hero.position.x - hook.x) <= HOOK_REACH and not hook.is_right():
			return hook
	return null


func plate_in_reach() -> Plate:
	var best: Plate = null
	for plate in plates:
		var gap := absf(plate.x - _hero.position.x)
		if carried == null and gap <= PLATE_REACH and (best == null or gap < absf(best.x - _hero.position.x)):
			best = plate
	return best


func spot_in_reach() -> Spot:
	if not is_on or is_solved or carried or not _can_use_hands() or plate_in_reach():
		return null
	for spot in spots:
		if not spot.is_searched and absf(_hero.position.x - spot.x) <= SPOT_REACH:
			return spot
	return null


## What the half he has says about the other one, or "" without one.
func clue() -> String:
	if hooks.all(func(hook: Hook) -> bool: return not hook.has_chart):
		return ""
	for spot in spots:
		if spot.half and not spot.half.has_chart:
			return spot.clue
	return ""


## Where a missing half is, once he has looked for a while.
func hint() -> Spot:
	if is_solved or _looked_for < HINT_TICKS:
		return null
	for spot in spots:
		if spot.half and not spot.is_searched:
			return spot
	return null


## Anything that needs his hands, or a blow, makes him let go.
func drop() -> void:
	progress = 0
	if carried == null:
		return
	var plate := carried
	carried = null
	_hero.put_down(false)
	plate.x = clampf(_hero.position.x + 8.0 * _hero.facing, Arena.EDGE, WALL)
	plates.append(plate)
	dropped.emit(plate)


func _can_use_hands() -> bool:
	return _hero.is_at_rest() and _hero.on_ground() and _hero.prey == null


func _act() -> void:
	var hook := hook_in_reach()
	if carried and hook:
		_load(hook)
	elif carried:
		drop()
	elif plate_in_reach():
		var near := plate_in_reach()
		plates.erase(near)
		_lift(near, false)
	else:
		_lift(hook.plates.pop_back(), true)


func _lift(plate: Plate, hangs: bool) -> void:
	carried = plate
	_hero.carry(plate.weight, CARRY_SPEED, hangs)
	lifted.emit(plate)


func _load(hook: Hook) -> void:
	hook.plates.append(carried)
	carried = null
	_hero.put_down(true)
	loaded.emit(hook)
	if hooks.all(func(one: Hook) -> bool: return one.is_right()):
		is_solved = true
		solved.emit()
	elif hook.plates.size() == HOLDS and not hook.is_right():
		_slip(hook)


func _slip(hook: Hook) -> void:
	slips += 1
	for plate in hook.plates:
		plate.x = plate.home
	plates.append_array(hook.plates)
	hook.plates.clear()
	slipped.emit(hook)
	zombies_called.emit(2)
