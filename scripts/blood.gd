class_name Blood
extends Node2D
## Drops that fly out of a wound and leave stains on the sidewalk.
## Only for looks: nothing here changes the fight.

const GRAVITY := 0.22
const STAIN_TICKS := 300
const MAX_STAINS := 60
const COLORS: Array[Color] = [Color(0.62, 0.05, 0.08), Color(0.45, 0.03, 0.07), Color(0.78, 0.1, 0.1)]

class Drop:
	var at: Vector2
	var velocity: Vector2
	var color: Color
	var size: float

class Stain:
	var at: Vector2
	var color: Color
	var width: float
	var left := STAIN_TICKS

var _drops: Array[Drop] = []
var _stains: Array[Stain] = []


## `toward` is the side most of the blood flies to, 1 or -1.
func spray(at: Vector2, toward: int, amount: int, speed: float) -> void:
	for i in amount:
		var drop := Drop.new()
		drop.at = at
		drop.velocity = Vector2(randf_range(-0.3, 1.0) * speed * toward, randf_range(-1.0, 0.1) * speed)
		drop.color = COLORS.pick_random()
		drop.size = 2.0 if randf() < 0.4 else 1.0
		_drops.append(drop)


func tick() -> void:
	for i in range(_drops.size() - 1, -1, -1):
		var drop := _drops[i]
		drop.velocity.y += GRAVITY
		drop.at += drop.velocity
		if drop.at.y >= 0.0:
			_leave_stain(drop)
			_drops.remove_at(i)
	for stain in _stains:
		stain.left -= 1
	while not _stains.is_empty() and _stains[0].left <= 0:
		_stains.pop_front()
	queue_redraw()


func _leave_stain(drop: Drop) -> void:
	var stain := Stain.new()
	stain.at = Vector2(roundf(drop.at.x), randi_range(-1, 3))
	stain.color = drop.color
	stain.width = drop.size + randi_range(1, 3)
	_stains.append(stain)
	if _stains.size() > MAX_STAINS:
		_stains.pop_front()


func _draw() -> void:
	for stain in _stains:
		draw_rect(Rect2(stain.at, Vector2(stain.width, 1)), Color(stain.color, clampf(stain.left / 60.0, 0.0, 0.85)))
	for drop in _drops:
		draw_rect(Rect2(drop.at.round(), Vector2(drop.size, drop.size)), drop.color)
