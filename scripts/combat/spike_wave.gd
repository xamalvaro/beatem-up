class_name SpikeWave
extends Node2D
## Spikes that break out of the ground one after another, running toward the
## hero. They rise as high as he is, so jumping doesn't help.

const DAMAGE := 20
const SPEED := 3.2
const SPACING := 11.0
const HALF_WIDTH := 6.0
const RISE_TICKS := 5
const STAND_TICKS := 26
const SINK_TICKS := 14
const SHATTER_TICKS := 26
const HEIGHTS: Array[float] = [20.0, 29.0, 24.0, 34.0, 26.0]
const EDGE_COLOR := Color(0.05, 0.03, 0.07)
const ROCK := Color(0.42, 0.37, 0.47)
const ROCK_LIGHT := Color(0.66, 0.6, 0.68)
const GLOW := Color(0.59, 1.0, 0.35)

var direction := 1
## How far the spikes have come.
var front := 0.0
var is_shattered := false
var _start := 0.0
var _next := 0.0
var _has_passed := false
var _is_at_the_end := false
var _spikes: Array[Dictionary] = []
var _chips: Array[Dictionary] = []


func _init(x: float, p_direction: int) -> void:
	direction = p_direction
	_start = x
	front = x + Rival.FIST_AT * direction
	_next = front
	z_index = 2


func tick(hero_at: Vector2, left: float, right: float) -> void:
	for spike in _spikes:
		spike.age += 1
	_spikes = _spikes.filter(func(spike: Dictionary) -> bool: return spike.age < RISE_TICKS + STAND_TICKS + SINK_TICKS)
	for chip in _chips:
		chip.age += 1
		chip.speed.y += Fighter.GRAVITY / 2.0
		chip.at += chip.speed
	_chips = _chips.filter(func(chip: Dictionary) -> bool: return chip.age < SHATTER_TICKS)
	queue_redraw()
	if is_shattered or _is_at_the_end:
		return
	front += SPEED * direction
	while (front - _next) * direction >= 0.0:
		if _next < left or _next > right:
			_is_at_the_end = true
			return
		var tall := HEIGHTS[_spikes.size() % HEIGHTS.size()]
		if absf(_next - hero_at.x) < SPACING:
			tall = maxf(tall, 24.0 - hero_at.y)
		_spikes.append({"x": _next, "age": 0, "tall": tall})
		_next += SPACING * direction


## True once, when they get to him. Someone right against the fist counts too.
func reaches(x: float) -> bool:
	return not _has_passed and not is_shattered and (x - _start) * direction >= 0.0 and (front - x) * direction >= -HALF_WIDTH


func pass_him() -> void:
	_has_passed = true


func shatter() -> void:
	is_shattered = true
	for spike in _spikes:
		if spike.age > RISE_TICKS + STAND_TICKS:
			continue
		for i in 4:
			_chips.append({"at": Vector2(spike.x, -spike.tall * i / 4.0), "speed": Vector2(randf_range(-1.8, 1.8), randf_range(-3.0, -0.6)), "age": 0})
	_spikes.clear()


func is_running() -> bool:
	return not is_shattered and not _is_at_the_end


func is_gone() -> bool:
	return not is_running() and _spikes.is_empty() and _chips.is_empty()


func _draw() -> void:
	for spike in _spikes:
		_draw_spike(spike)
	for chip in _chips:
		draw_rect(Rect2((chip.at as Vector2).round(), Vector2(3, 3)), EDGE_COLOR)
		draw_rect(Rect2((chip.at as Vector2).round(), Vector2(2, 2)), ROCK_LIGHT)


func _draw_spike(spike: Dictionary) -> void:
	var up := minf(float(spike.age) / RISE_TICKS, 1.0)
	var sinking: int = spike.age - RISE_TICKS - STAND_TICKS
	if sinking > 0:
		up = 1.0 - float(sinking) / SINK_TICKS
	var tall := roundi(spike.tall * up)
	var x := roundf(spike.x)
	draw_rect(Rect2(x - 8, -2, 16, 3), EDGE_COLOR)
	# Two dots of height at a time, leaning the way they run.
	for row in range(0, tall, 2):
		var share := float(row) / maxf(tall, 1.0)
		var wide := maxf(roundf(6.0 * (1.0 - share)), 1.0)
		var lean := roundf(share * 4.0 * direction)
		draw_rect(Rect2(x + lean - wide - 1, -row - 2, wide * 2 + 2, 2), EDGE_COLOR)
		draw_rect(Rect2(x + lean - wide, -row - 2, wide * 2, 2), ROCK)
		draw_rect(Rect2(x + lean - wide, -row - 2, maxf(wide - 1, 1), 2), ROCK_LIGHT)
		if row > tall * 0.7:
			draw_rect(Rect2(x + lean - wide, -row - 2, wide * 2, 2), GLOW)
