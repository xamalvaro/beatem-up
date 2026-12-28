class_name BrokenScreen
extends CanvasLayer
## Takes a picture of the screen, cracks it, and lets it fall apart like glass.

const VIEW := Vector2(320, 180)
const HIT_AT := Vector2(176, 72)
const SPOKES := 13
const RINGS: Array[float] = [0.0, 20.0, 48.0, 90.0, 150.0, 420.0]
const CRACK_TICKS := 26
const FALL_TICKS := 56
const GRAVITY := 0.16
const BELL_AT := Vector2(20, 40)
const BELL_COLOR := Color(1.0, 0.84, 0.35)
const LINE := Color(0.92, 0.94, 1.0)
const EDGE := Color(0.05, 0.05, 0.08)


class Shard:
	var points: PackedVector2Array
	var uvs: PackedVector2Array
	var middle := Vector2.ZERO
	var speed := Vector2.ZERO
	var spin := 0.0


var _canvas := Node2D.new()
var _picture: Texture2D
var _shards: Array[Shard] = []
var _age := 0
var _is_falling := false


func _init() -> void:
	layer = 5
	_canvas.draw.connect(_draw_glass)
	add_child(_canvas)
	visible = false


## Call it while the screen still shows what should break.
func crack() -> void:
	if not is_inside_tree():
		return
	var view := get_viewport()
	var image := view.get_texture().get_image()
	if image == null:
		return
	_picture = ImageTexture.create_from_image(image)
	_cut(view.get_final_transform(), image.get_size())
	_age = 0
	_is_falling = false
	visible = true


func shatter() -> void:
	_age = 0
	_is_falling = true


func clear() -> void:
	visible = false
	_shards.clear()
	_picture = null


func tick() -> void:
	if not visible:
		return
	_age += 1
	if _is_falling and _age >= FALL_TICKS:
		clear()
	_canvas.queue_redraw()


## Rings of pieces around the spot that was hit, a little crooked.
func _cut(to_picture: Transform2D, size: Vector2) -> void:
	_shards.clear()
	var corners: Array[PackedVector2Array] = []
	for ring in RINGS:
		var points := PackedVector2Array()
		for i in SPOKES:
			var angle := (i + randf_range(-0.28, 0.28)) * TAU / SPOKES
			points.append(HIT_AT + Vector2.from_angle(angle) * ring * randf_range(0.8, 1.15))
		corners.append(points)
	for ring in RINGS.size() - 1:
		for i in SPOKES:
			var next := (i + 1) % SPOKES
			var shard := Shard.new()
			shard.points = PackedVector2Array([corners[ring][i], corners[ring + 1][i], corners[ring + 1][next]])
			if ring > 0:
				shard.points.append(corners[ring][next])
			for point in shard.points:
				shard.middle += point / shard.points.size()
				shard.uvs.append(to_picture * point / size)
			var away := (shard.middle - HIT_AT).normalized()
			shard.speed = away * randf_range(1.2, 3.4) + Vector2(0, randf_range(-1.6, 0.2))
			shard.spin = randf_range(-0.07, 0.07)
			_shards.append(shard)


func _draw_glass() -> void:
	if _picture == null:
		return
	var reach := INF if _is_falling else 460.0 * _age / CRACK_TICKS
	for shard in _shards:
		var points := shard.points
		if _is_falling:
			var turn := Transform2D(shard.spin * _age, shard.middle + shard.speed * _age + Vector2(0, GRAVITY * _age * _age / 2.0))
			points = turn * (Transform2D(0.0, -shard.middle) * points)
		_canvas.draw_colored_polygon(points, Color.WHITE, shard.uvs, _picture)
	if not _is_falling:
		_canvas.draw_string_outline(KeyIcons.bold, BELL_AT, "DING DONG", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, EDGE)
		_canvas.draw_string(KeyIcons.bold, BELL_AT, "DING DONG", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, BELL_COLOR)
	for shard in _shards:
		if _is_falling or shard.middle.distance_to(HIT_AT) > reach:
			continue
		var outline := shard.points + PackedVector2Array([shard.points[0]])
		_canvas.draw_polyline(outline, EDGE, 2.0)
		_canvas.draw_polyline(outline, LINE, 0.75)
