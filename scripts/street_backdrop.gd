class_name StreetBackdrop
extends Node2D
## The night street behind the fight, block after block. tools/draw_street.py paints the pictures;
## this scrolls them and moves the fire, smoke, steam and signs.

const STREET: Texture2D = preload("res://assets/street/street.png")
const SKYLINE: Texture2D = preload("res://assets/street/skyline.png")
const FLAMES: Texture2D = preload("res://assets/street/flames.png")
## The pictures start this far outside the street, to cover screen shake.
const MARGIN := 16
## The far city moves this much of the camera's distance, so it looks far away.
const SKYLINE_FOLLOW := 0.75
const SKYLINE_WIDTH := 640

const FLAME_SIZE := Vector2(16, 24)
const FLAME_FRAMES := 8
const FLAME_TICKS := 5
const FIRES: Array[Rect2] = [
	Rect2(1039, -6, 14, 17), Rect2(1111, -6, 14, 17), Rect2(1147, -6, 14, 17),
	Rect2(1075, 28, 14, 17), Rect2(1147, 28, 14, 17), Rect2(1132, 72, 11, 24), Rect2(1143, 72, 11, 24),
	Rect2(1088, 84, 11, 32), Rect2(1099, 84, 11, 32), Rect2(895, 90, 11, 15)]
const VENTS: Array[int] = [260, 620, 910]
## Signs with a loose wire. They go dark for a moment now and then.
const FAULTY_SIGNS: Array[Rect2] = [Rect2(155, 41, 44, 16), Rect2(819, 31, 41, 21)]
const BEACON := Rect2(76, 52, 6, 4)

## How many blocks the street has.
var blocks := 1

var _tick := 0
var _view_left := 0.0
var _skyline := Node2D.new()


func _init() -> void:
	_skyline.show_behind_parent = true
	_skyline.draw.connect(_draw_skyline)
	add_child(_skyline)


## Call every tick with the left edge of what the camera shows.
func tick(view_left: float) -> void:
	_tick += 1
	_view_left = view_left
	_skyline.position.x = view_left * SKYLINE_FOLLOW - MARGIN
	queue_redraw()


## Call after the camera jumps, so the skyline doesn't slide there.
func jump_to(view_left: float) -> void:
	tick(view_left)
	_skyline.reset_physics_interpolation()


func _draw_skyline() -> void:
	for i in 3:
		_skyline.draw_texture(SKYLINE, Vector2(i * SKYLINE_WIDTH, -MARGIN))


func _draw() -> void:
	# Only the blocks he can see.
	var first := clampi(floori((_view_left - MARGIN) / StreetRun.BLOCK), 0, blocks - 1)
	for block in range(first, mini(first + 2, blocks)):
		draw_set_transform(Vector2(block * StreetRun.BLOCK, 0))
		_draw_block()


func _draw_block() -> void:
	for i in 9:
		_draw_puff(Vector2(1096 + i % 3 * 26, 0), i * 37, 330, 60.0, 5.0, Color(0.13, 0.09, 0.14, 0.5))
	draw_texture(STREET, Vector2(-MARGIN, -MARGIN))
	for i in FIRES.size():
		var frame := (_tick / FLAME_TICKS + i * 3) % FLAME_FRAMES
		draw_texture_rect_region(FLAMES, FIRES[i], Rect2(Vector2(frame * FLAME_SIZE.x, 0), FLAME_SIZE))
	for i in 12:
		_draw_ember(i)
	for i in VENTS.size() * 5:
		_draw_puff(Vector2(VENTS[i % VENTS.size()], 158), i * 31, 150, 46.0, 3.0, Color(0.75, 0.78, 0.95, 0.13))
	for i in FAULTY_SIGNS.size():
		var beat := (_tick + i * 170) % 340
		if beat < 5 or (beat > 11 and beat < 15) or (beat > 60 and beat < 63):
			draw_rect(FAULTY_SIGNS[i], Color(0.05, 0.03, 0.1, 0.72))
	if _tick / 24 % 2 == 0:
		draw_rect(BEACON, Color(0.25, 0.05, 0.08))


## Smoke or steam: a soft square that rises, drifts, grows and fades.
func _draw_puff(from: Vector2, delay: int, life: int, rise: float, size: float, color: Color) -> void:
	var age := float((_tick + delay) % life) / life
	var at := from + Vector2(sin(age * 5.0 + delay) * 4.0 + age * 10.0, -age * rise)
	var side := roundf(size * (1.0 + age * 2.0))
	color.a *= sin(age * PI)
	draw_rect(Rect2((at - Vector2(side, side) / 2.0).round(), Vector2(side, side)), color)


func _draw_ember(index: int) -> void:
	var age := float((_tick + index * 41) % 190) / 190.0
	var at := Vector2(1046 + index * 53 % 120, 96) + Vector2(sin(age * 9.0 + index) * 6.0 + age * 14.0, -age * 110.0)
	draw_rect(Rect2(at.round(), Vector2.ONE), Color(1.0, 0.65, 0.25, 1.0 - age))
