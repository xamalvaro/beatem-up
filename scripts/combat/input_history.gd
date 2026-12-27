class_name InputHistory
extends RefCounted
## Remembers recent stick directions and button presses, and turns them into
## commands such as "quarter circle forward + A".
##
## Directions use fighting game "numpad" digits, seen as if facing right:
##   7 8 9
##   4 5 6     236 = quarter circle forward, 214 = quarter circle back,
##   1 2 3     623 = forward, down, down-forward

const MEMORY := 90
## Longest pause allowed between two steps of a motion.
const STEP_GAP := 11
## How long after finishing a motion the button still counts.
const PRESS_AFTER := 8
## How long before finishing a motion the button already counts.
const PRESS_BEFORE := 4
const MAX_QUEUED := 3

class Press:
	var button: String
	var tick: int

	func _init(p_button: String, p_tick: int) -> void:
		button = p_button
		tick = p_tick

class MotionMatch:
	var facing: int

	func _init(p_facing: int) -> void:
		facing = p_facing

var now := 0
var _directions: Array[Vector2i] = []
var _facings: Array[int] = []
var _queue: Array[Press] = []


func record(frame: InputFrame, facing: int) -> void:
	now += 1
	_directions.append(frame.direction)
	_facings.append(facing)
	if _directions.size() > MEMORY:
		_directions.pop_front()
		_facings.pop_front()
	for button in frame.pressed:
		if _queue.size() >= MAX_QUEUED:
			_queue.pop_back()
		_queue.append(Press.new(button, now))


## Presses still fresh enough to act on, oldest first.
func waiting_presses(max_age: int) -> Array[Press]:
	return _queue.filter(func(press: Press) -> bool: return now - press.tick <= max_age)


## Forgets this press and any older ones it overtook.
func consume(press: Press) -> void:
	if press not in _queue:
		return
	while not _queue.is_empty() and _queue.pop_front() != press:
		pass


## The waiting press of `button` made within `gap` ticks of `press`, or null.
func pressed_together(press: Press, button: String, gap: int) -> Press:
	for other in _queue:
		if other.button == button and absi(other.tick - press.tick) <= gap:
			return other
	return null


func forget_presses() -> void:
	_queue.clear()


func held_down_at(tick: int) -> bool:
	return _direction_at(tick).y > 0


## Did the player finish `motion` around the time of `press`? Returns the way
## the hero faced during the motion, because pressing back also turns the hero.
func match_motion(motion: String, press: Press) -> MotionMatch:
	for facing: int in [1, -1]:
		var down_tick := _find_motion(motion, press.tick, facing)
		if down_tick > 0 and _facing_at(down_tick) == facing:
			return MotionMatch.new(facing)
	return null


## Same, but lets a quarter circle point away from where the hero was looking.
func match_motion_either_way(motion: String, press: Press) -> MotionMatch:
	for facing: int in [1, -1]:
		if _find_motion(motion, press.tick, facing) > 0:
			return MotionMatch.new(facing)
	return null


## Walks backwards through the motion. Returns the tick of its "down" step, or 0.
func _find_motion(motion: String, press_tick: int, facing: int) -> int:
	var latest := mini(now, press_tick + PRESS_BEFORE)
	var earliest := press_tick - PRESS_AFTER
	# A motion that ends in a diagonal has to be on it when the button goes down.
	# Otherwise walking forward into a quarter circle would count as one.
	if motion.ends_with("3"):
		latest = press_tick
		if _digit_at(press_tick, facing) == "6":
			return 0
	var down_tick := 0
	for step in range(motion.length() - 1, -1, -1):
		var found := 0
		for tick in range(latest, earliest - 1, -1):
			if _digit_at(tick, facing) == motion[step]:
				found = tick
				break
		if found == 0:
			return 0
		if motion[step] == "2":
			down_tick = found
		latest = found - 1
		earliest = found - STEP_GAP
	return down_tick


func _digit_at(tick: int, facing: int) -> String:
	var direction := _direction_at(tick)
	return str(5 + direction.x * facing - 3 * direction.y)


func _direction_at(tick: int) -> Vector2i:
	var index := _index_of(tick)
	return _directions[index] if index >= 0 else Vector2i.ZERO


func _facing_at(tick: int) -> int:
	var index := _index_of(tick)
	return _facings[index] if index >= 0 else 0


func _index_of(tick: int) -> int:
	var index := _directions.size() - 1 - (now - tick)
	return index if index < _directions.size() else -1
