class_name Hose
extends Node2D
## The fire hose in the Chief's hands. It bends through a few points, from his
## fist to the nozzle, all given as if he faces right.

const CANVAS: Texture2D = preload("res://assets/chief/hose.png")
const NOZZLE: Texture2D = preload("res://assets/chief/nozzle.png")
const SPLASH: Texture2D = preload("res://assets/chief/splash.png")
## Short pieces of the canvas follow a bend better than the whole drawing.
const PIECE := 4.0
const SPLASH_SIZE := 24.0
const STEPS_PER_BEND := 8

static var _splash_ticks: Array[int] = [3, 4, 5, 7]

## Hidden while the end is still on the hydrant.
var has_nozzle := true
var _points := PackedVector2Array()
var _splash_at := Vector2.ZERO
var _splash_tick := -1


func _init() -> void:
	# In front of the hero, so it can wrap around him.
	z_index = 2


func bend(points: Array[Vector2]) -> void:
	_points = _smooth(points)
	queue_redraw()


func splash(at: Vector2) -> void:
	_splash_at = at
	_splash_tick = 0
	queue_redraw()


func tick() -> void:
	if _splash_tick >= 0:
		_splash_tick += 1
		queue_redraw()


## The shape between two others that have equally many points.
static func between(from: Array[Vector2], to: Array[Vector2], share: float) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for i in from.size():
		points.append(from[i].lerp(to[i], clampf(share, 0.0, 1.0)))
	return points


func _smooth(points: Array[Vector2]) -> PackedVector2Array:
	var smooth := PackedVector2Array()
	for i in points.size() - 1:
		var before := points[maxi(i - 1, 0)]
		var after := points[mini(i + 2, points.size() - 1)]
		for step in STEPS_PER_BEND:
			smooth.append(points[i].cubic_interpolate(points[i + 1], before, after, float(step) / STEPS_PER_BEND))
	smooth.append(points[-1])
	return smooth


func _draw() -> void:
	if _points.size() >= 2:
		_draw_canvas()
	_draw_splash()


func _draw_canvas() -> void:
	var from := _points[0]
	var way := Vector2.RIGHT
	var piece := 0
	for point in _points:
		while from.distance_to(point) >= PIECE:
			way = from.direction_to(point)
			draw_set_transform(from, way.angle())
			draw_texture_rect_region(CANVAS, Rect2(0, -2, PIECE + 1.0, 4), Rect2(piece % 2 * PIECE, 0, PIECE, 4))
			from += way * PIECE
			piece += 1
	draw_set_transform(from, way.angle())
	if has_nozzle:
		draw_texture(NOZZLE, Vector2(0, -3))
	draw_set_transform(Vector2.ZERO)


func _draw_splash() -> void:
	if _splash_tick < 0:
		return
	var left := _splash_tick
	for frame in _splash_ticks.size():
		if left < _splash_ticks[frame]:
			draw_texture_rect_region(SPLASH, Rect2(_splash_at - Vector2(SPLASH_SIZE / 2.0, SPLASH_SIZE), Vector2.ONE * SPLASH_SIZE), Rect2(frame * SPLASH_SIZE, 0, SPLASH_SIZE, SPLASH_SIZE))
			return
		left -= _splash_ticks[frame]
	_splash_tick = -1
