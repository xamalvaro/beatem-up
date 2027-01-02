class_name GateView
extends Node2D
## The gate to the ring, the two hooks that hold it with a name over each, and
## the plates on the floor. Everything here is behind the fighters.

const GATE: Texture2D = preload("res://assets/gym/gate.png")
const GATE_X := 1254.0
const TOP := -106.0
const HEIGHT := 128.0
## The ropes of the ring start here, so it stops short of the ceiling.
const RISES := 92.0
const SIGN := Vector2(40, 13)
const SIGN_Y := -98.0
const HOOK_Y := -74.0
const ROD := 34.0
const PLATE_GAP := 16.0
## A hook sinks as the plates go on.
const SINKS := 5.0
const SHAKE_TICKS := 24
const GOLD := Color(1.0, 0.84, 0.35)
const RED := Color(1.0, 0.36, 0.34)
const GREEN := Color(0.5, 1.0, 0.55)
const INK := Color(0.05, 0.03, 0.1)
const STEEL := Color(0.52, 0.54, 0.66)

## For the camera.
var shake := 0.0
var _gate: GatePuzzle
var _tick := 0
var _sunk: Array[float] = [0.0, 0.0]
var _wrong: GatePuzzle.Hook
var _wrong_for := 0


func _init(gate: GatePuzzle) -> void:
	_gate = gate
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	gate.slipped.connect(_on_slipped)


func _on_slipped(hook: GatePuzzle.Hook) -> void:
	_wrong = hook
	_wrong_for = SHAKE_TICKS * 3


func tick() -> void:
	_tick += 1
	_wrong_for = maxi(_wrong_for - 1, 0)
	for i in _gate.hooks.size():
		_sunk[i] = lerpf(_sunk[i], SINKS * _gate.hooks[i].plates.size() / GatePuzzle.HOLDS, 0.15)
	var is_rising := _gate.is_solved and not _gate.is_open()
	shake = 1.2 if is_rising else 2.5 if _wrong_for > SHAKE_TICKS * 2 else 0.0
	queue_redraw()


func _draw() -> void:
	# The bars slide up behind the lintel.
	var hidden := roundf(RISES * smoothstep(0.0, 1.0, float(_gate.open_ticks) / GatePuzzle.RISE_TICKS))
	draw_texture_rect_region(GATE, Rect2(GATE_X, TOP, 30, HEIGHT - hidden), Rect2(0, hidden, 30, HEIGHT - hidden))
	for side in 2:
		draw_texture_rect_region(GATE, Rect2(GATE_X - 5 + side * 33, TOP, 7, HEIGHT), Rect2(34, 0, 7, HEIGHT))
	draw_rect(Rect2(GATE_X - 7, TOP - 6, 44, 9), INK)
	draw_rect(Rect2(GATE_X - 6, TOP - 5, 42, 6), STEEL.darkened(0.35))
	draw_rect(Rect2(GatePuzzle.ROOKIE_AT, TOP - 2, GATE_X - 7 - GatePuzzle.ROOKIE_AT, 2), INK)
	draw_rect(Rect2(GatePuzzle.ROOKIE_AT, TOP - 2, GATE_X - 7 - GatePuzzle.ROOKIE_AT, 1), STEEL)
	for i in _gate.hooks.size():
		_draw_hook(_gate.hooks[i], HOOK_Y + _sunk[i])
	_draw_hint()
	for plate in _gate.plates:
		PlateView.draw_plate(self, plate.weight, Vector2(plate.x, 1))


func _draw_hook(hook: GatePuzzle.Hook, down: float) -> void:
	var x := hook.x
	for y in range(int(TOP), int(down), 3):
		draw_rect(Rect2(x - float(y % 2), y, 2, 2), STEEL if y % 2 else STEEL.darkened(0.4))
	draw_rect(Rect2(x - 2, down, 4, ROD + 1), INK)
	draw_rect(Rect2(x - 1, down, 2, ROD), STEEL)
	draw_rect(Rect2(x - 7, down + ROD - 1, 14, 3), INK)
	draw_rect(Rect2(x - 6, down + ROD - 1, 12, 1), STEEL)
	for i in GatePuzzle.HOLDS:
		var at := Vector2(x, down + ROD - 1 - i * PLATE_GAP)
		if i < hook.plates.size():
			PlateView.draw_plate(self, hook.plates[i].weight, at)
		elif hook.has_chart:
			PlateView.draw_plate(self, _missing_from(hook)[i - hook.plates.size()].weight, at, 1.0, Color(1, 1, 1, 0.4 + 0.1 * sin(_tick / 14.0)))
		else:
			draw_arc(at + Vector2(0, -7), 6.0, 0, TAU, 16, Color(GOLD, 0.35 + 0.15 * sin(_tick / 14.0)), 1.0)
	var color := GREEN if hook.is_right() or _gate.is_solved else RED if _wrong == hook and _wrong_for > 0 else GOLD
	var sign_box := Rect2(Vector2(x - SIGN.x / 2.0, SIGN_Y), SIGN)
	draw_rect(sign_box.grow(1), INK)
	draw_rect(sign_box, Color("2a2438"))
	draw_rect(sign_box, color.darkened(0.3), false, 1.0)
	draw_string(KeyIcons.bold, sign_box.position + Vector2(0, 9.5), hook.who, HORIZONTAL_ALIGNMENT_CENTER, SIGN.x, 8, color)


## What the chart asks for and doesn't hang there yet.
func _missing_from(hook: GatePuzzle.Hook) -> Array[GatePuzzle.Plate]:
	var missing: Array[GatePuzzle.Plate] = hook.answer.filter(func(plate: GatePuzzle.Plate) -> bool: return plate not in hook.plates)
	return missing


## Nothing shows where to look, until he has looked for a long time.
func _draw_hint() -> void:
	var spot := _gate.hint()
	if spot:
		var at := Vector2(spot.x, -spot.height + 24.0)
		draw_circle(at, 9.0 + sin(_tick / 10.0), Color(GOLD, 0.35))
		draw_arc(at, 9.0 + sin(_tick / 10.0), 0, TAU, 20, Color(GOLD, 0.8), 1.0)
