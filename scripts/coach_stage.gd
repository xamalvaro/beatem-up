class_name CoachStage
extends Node2D
## Where the coach's two scenes go: a dark ring with the dead in the seats, and
## the waterfront at sunrise. It covers the whole screen. Only for looks.

const RING: Texture2D = preload("res://assets/story/ring.png")
const SKY: Texture2D = preload("res://assets/coach/dawn_sky.png")
const CITY: Texture2D = preload("res://assets/coach/dawn_city.png")
const PATH: Texture2D = preload("res://assets/coach/dawn_path.png")
const STANDING: Texture2D = preload("res://assets/coach/coach_standing.png")
const CYCLING: Texture2D = preload("res://assets/coach/coach_cycling.png")
const RUNNER: Texture2D = preload("res://assets/coach/runner.png")
const HOODIE: Texture2D = preload("res://assets/coach/hoodie.png")
enum Coach { POINTS, FINGER_UP, LEANS, CHEERS, SMILES, NODS }
const CELL := 64.0
## The pictures start this far outside the view, and the ground is this far down.
const CORNER := Vector2(-16, -158)
const MIDDLE := 160.0
const CITY_WIDE := 640.0
const PATH_WIDE := 160.0
const SPEED := 2.6
const RUNNER_AT := 140.0
const COACH_AT := 214.0
const STEP_TICKS := 5
const PEDAL_TICKS := 5
## Above the mat: each rope's height and its color.
const ROPES: Dictionary[float, Color] = {-54.0: Color("c42d3a"), -42.0: Color("d9cfef"), -30.0: Color("4262c9")}
const MAT := -21.0
const INK := Color(0.05, 0.03, 0.1)
const GOLD := Color("ffc43a")
const HOT := Color("fff4b0")
const RED := Color("e0484e")
const DEAD_LIGHT := Color(0.62, 0.8, 0.86)
const GLOOM := Color(0.02, 0.0, 0.08, 0.62)
const SEATS := 15

var shake := 0.0

var _scene: CoachScene
var _tick := 0
var _gone := 0.0
var _flash := 0.0


func _init() -> void:
	z_index = 5
	visible = false


func play(scene: CoachScene) -> void:
	_scene = scene
	_gone = 0.0
	scene.beat_started.connect(_on_beat)


func _on_beat(beat: String) -> void:
	match beat:
		"up", "hoodie":
			_flash = 1.0
			shake = 8.0
		"count", "jog":
			_tick = 0


## `left` is the left edge of the view.
func tick(left: float, is_playing: bool) -> void:
	visible = is_playing and _scene.is_away()
	position.x = left
	shake *= 0.84
	_flash = move_toward(_flash, 0.0, 0.05)
	if not visible:
		return
	_tick += 1
	_gone += SPEED * (1.35 if _scene.beat == "sprint" else 0.0 if _stands_still() else 1.0)
	if _scene.beat == "count" and _scene.beat_tick % CoachScene.NUMBER_TICKS == 1:
		shake = 2.0
	queue_redraw()


func _stands_still() -> bool:
	return _scene.beat in ["hoodie", "sunrise"]


## Where the tail of the bubble goes, in the view.
func mouth_of(who: String) -> Vector2:
	return Vector2(COACH_AT, -46) if who == "COACH" else Vector2(RUNNER_AT, -36)


func _draw() -> void:
	if _scene == null:
		return
	if _scene.beat in CoachScene.IN_THE_RING:
		_draw_ring()
	else:
		_draw_dawn()
	if _flash > 0.0:
		_cover(Color(1, 1, 0.94, _flash))
	# Dark at both ends of the trip.
	var beat := _scene.beat
	var tick_ := _scene.beat_tick
	var dark := 1.0 - tick_ / 20.0 if beat in ["count", "jog"] else 1.0 - (_scene.ticks_left() / 20.0) if beat in ["up", "sunrise"] else 0.0
	if dark > 0.0:
		_cover(Color(0, 0, 0, dark))


func _cover(color: Color) -> void:
	draw_rect(Rect2(-40, -190, 400, 280), color)


func _sprite(sheet: Texture2D, row: int, column: int, feet: Vector2, flipped := false, color := Color.WHITE) -> void:
	draw_set_transform(feet, 0.0, Vector2(-1 if flipped else 1, 1))
	draw_texture_rect_region(sheet, Rect2(-CELL / 2, -CELL, CELL, CELL), Rect2(column * CELL, row * CELL, CELL, CELL), color)
	draw_set_transform(Vector2.ZERO)


func _cel(cel: Cel, feet: Vector2, flipped := false, color := Color.WHITE, stretch := 1.0) -> void:
	draw_set_transform(feet, 0.0, Vector2(-stretch if flipped else stretch, stretch))
	var size := Vector2(cel.size, cel.size)
	draw_texture_rect_region(cel.sheet, Rect2(Vector2(-cel.middle, cel.below - cel.size), size), Rect2(Vector2(cel.column, cel.row) * cel.size, size), color)
	draw_set_transform(Vector2.ZERO)


func _shadow(x: float, wide := 11.0) -> void:
	draw_rect(Rect2(x - wide, -1, wide * 2, 2), Color(0, 0, 0, 0.35))


func _draw_ring() -> void:
	draw_texture(RING, CORNER)
	_cover(GLOOM)
	_draw_dead_crowd()
	for rope in ROPES:
		draw_rect(Rect2(24, rope - 1, 276, 4), INK)
		draw_rect(Rect2(24, rope, 276, 2), ROPES[rope])
	# The posts stay in front of the ropes.
	for x: float in [30.0, 306.0]:
		draw_texture_rect_region(RING, Rect2(x - 15, -64, 16, 48), Rect2(x + 1, 94, 16, 48))
	_draw_light(MIDDLE)
	if _scene.beat == "count":
		_draw_count()
	else:
		_draw_nine()


## Two rows of them, swaying. They lean in as the count goes on.
func _draw_dead_crowd() -> void:
	var cheers := _scene.beat == "count"
	for i in SEATS * 2:
		var is_back := i < SEATS
		var x := 34.0 + (i % SEATS) * 18.5 + (0.0 if is_back else 9.0)
		var bob := absf(sin(_tick * 0.07 + i * 1.9)) * (3.0 if cheers else 0.6)
		var cels := Zombie._idle if (i * 7) % 3 != 0 else Zombie._walk
		var feet := Vector2(x, (-36.0 if is_back else -23.0) - bob)
		_cel(Cel.at(cels, _tick + i * 23, true), feet, i % 2 == 0, DEAD_LIGHT.darkened(0.45 if is_back else 0.0))
		if (_tick + i * 41) % 130 > 6:
			draw_rect(Rect2((feet + Vector2(-1, -25)).round(), Vector2(1, 1)), Color(0.7, 1.0, 0.4))
			draw_rect(Rect2((feet + Vector2(2, -25)).round(), Vector2(1, 1)), Color(0.7, 1.0, 0.4))
	# Their legs are below the mat.
	draw_texture_rect_region(RING, Rect2(-16, MAT - 1, 352, 76), Rect2(0, 136, 352, 76), Color(0.5, 0.46, 0.6))


func _draw_light(x: float) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x - 8, -160), Vector2(x + 8, -160), Vector2(x + 54, 3), Vector2(x - 54, 3)]), Color(1.0, 0.97, 0.84, 0.2))
	draw_set_transform(Vector2(x, 1), 0.0, Vector2(1.0, 0.13))
	draw_circle(Vector2.ZERO, 56.0, Color(1.0, 0.97, 0.84, 0.42))
	draw_set_transform(Vector2.ZERO)


func _draw_count() -> void:
	var now := _scene.number()
	var since := _scene.beat_tick % CoachScene.NUMBER_TICKS
	var stirs := now >= 5 and since < 8 or now >= 7
	_shadow(MIDDLE - 14, 15.0)
	_cel(HeroMoves.knocked_out[-1], Vector2(MIDDLE - 14 + (float(_tick / 3 % 2) if stirs else 0.0), 0))
	_shadow(MIDDLE + 20)
	_sprite(STANDING, 0, Coach.FINGER_UP if since > 20 else Coach.LEANS if since < 8 else Coach.POINTS, Vector2(MIDDLE + 20, 0))
	_draw_number(str(now), since, GOLD if now < 7 else RED)


func _draw_number(text: String, since: int, color: Color) -> void:
	var size := 46 + maxi(8 - since, 0) * 5
	var wide := KeyIcons.bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := Vector2(MIDDLE - wide / 2.0, -66 + (size - 46) * 0.4)
	draw_string_outline(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 10, INK)
	draw_string(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## He is up, and a different fighter.
func _draw_nine() -> void:
	var tick_ := _scene.beat_tick
	_draw_rays(Vector2(MIDDLE - 14, -18), minf(tick_ / 10.0, 1.0))
	_shadow(MIDDLE - 14)
	var cel := CoachMoves.cheers
	if tick_ < 26:
		cel = CoachMoves.crouch
	elif tick_ < 52:
		cel = CoachMoves.taps_gloves
	_cel(cel, Vector2(MIDDLE - 14, 0))
	_shadow(MIDDLE + 20)
	_sprite(STANDING, 0, Coach.SMILES if tick_ < 40 else Coach.CHEERS, Vector2(MIDDLE + 20, 0))
	_draw_number("9!", tick_, HOT)


func _draw_rays(at: Vector2, strength: float) -> void:
	for i in 12:
		var turn := i * TAU / 12.0 + _tick * 0.008
		draw_colored_polygon(PackedVector2Array([at, at + Vector2.from_angle(turn - 0.09) * 190.0, at + Vector2.from_angle(turn + 0.09) * 190.0]), Color(GOLD, 0.2 * strength))


func _draw_dawn() -> void:
	draw_texture(SKY, CORNER)
	_draw_again(CITY, CITY_WIDE, _gone * 0.12)
	_draw_again(PATH, PATH_WIDE, _gone)
	_draw_chasers()
	var beat := _scene.beat
	var tick_ := _scene.beat_tick
	var coach := COACH_AT + (sin(_tick * 0.03) * 5.0 if not _stands_still() else 0.0)
	_shadow(coach, 17.0)
	var shouts := beat in ["faster", "good"]
	var pedal := 0 if _stands_still() else _tick / PEDAL_TICKS % 4
	_sprite(CYCLING, 0, pedal + (4 if shouts and _tick / 16 % 2 == 0 or beat == "sunrise" else 0), Vector2(coach, 0), not _stands_still())
	_shadow(RUNNER_AT)
	if not _stands_still():
		var pace := STEP_TICKS - (1 if beat == "sprint" else 0)
		_sprite(RUNNER, 0, _tick / pace % 8, Vector2(RUNNER_AT, 0))
		if _tick % 9 < 4:
			draw_rect(Rect2(RUNNER_AT - 12 - _tick % 9, -2, 3, 1), Color(1, 0.9, 0.8, 0.6))
	elif beat == "hoodie":
		_sprite(RUNNER, 2, 2, Vector2(RUNNER_AT, 0))
		_draw_hoodie(tick_)
	else:
		_draw_rays(Vector2(222, -74), 0.8)
		_cel(_shadow_boxing(tick_), Vector2(RUNNER_AT, 0))


func _draw_again(picture: Texture2D, wide: float, gone: float) -> void:
	var x := -fposmod(gone, wide) + CORNER.x
	while x < 340.0:
		draw_texture(picture, Vector2(x, CORNER.y))
		x += wide


func _draw_hoodie(tick_: int) -> void:
	var at := Vector2(RUNNER_AT - 6 - tick_ * 1.5, -44 - tick_ * 1.7 + tick_ * tick_ * 0.018)
	draw_set_transform(at, -tick_ * 0.09)
	draw_texture(HOODIE, Vector2(-12, -10))
	draw_set_transform(Vector2.ZERO)


static func _shadow_boxing(tick_: int) -> Cel:
	var cels: Array[Cel] = []
	for id: String in ["coach_jab", "coach_cross", "coach_rip"]:
		var move := HeroMoves.named(id)
		cels += move.startup + move.active + move.recovery
	cels.append_array([CoachMoves.taps_gloves, CoachMoves.cheers])
	return Cel.at(cels, tick_)


## They come from behind, nearly catch him, and give up.
func _draw_chasers() -> void:
	var beat := _scene.beat
	if beat not in ["chased", "good", "sprint"]:
		return
	for i in 5:
		var near := RUNNER_AT - 30.0 - i * 21.0
		var x := near
		if beat == "chased":
			x = lerpf(near - 150.0, near, smoothstep(0.0, 0.7, _scene.progress()))
		elif beat == "sprint":
			x = near - pow(_scene.beat_tick, 1.45) * (0.16 + 0.03 * i)
		if x < -30.0:
			continue
		var falls := beat == "sprint" and i == 0 and _scene.beat_tick > 14
		_shadow(x)
		if falls:
			_cel(Cel.at(Zombie._collapsed, 99), Vector2(x - (_scene.beat_tick - 14) * 2.4, 0))
		else:
			_cel(Cel.at(Zombie._walk, _tick * 3 + i * 17, true), Vector2(x, -absf(sin(_tick * 0.25 + i)) * 2.0))
