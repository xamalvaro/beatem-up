class_name CoachView
extends Node2D
## The old coach on his bench, and the light, the bell and the words of his
## scene. Only for looks: the CoachScene decides what happens when.

const SHEET: Texture2D = preload("res://assets/coach/coach.png")
const CELL := 64.0
enum Pose { HOLDS_BAR, BITES, CHEWS, TALKS, POINTS, OFFERS, WAVES, CHEERS, RESTS }
## Chewing, over and over: a drawing and its ticks.
const SNACK: Array[Array] = [[Pose.HOLDS_BAR, 70], [Pose.BITES, 16], [Pose.CHEWS, 14], [Pose.HOLDS_BAR, 12], [Pose.CHEWS, 14], [Pose.HOLDS_BAR, 12]]
const TALK_TICKS := 9
const HEAD := Vector2(-2, -37)
const CLOSE_UP := 0.3
const DARK := Color(0.3, 0.3, 0.42)
const SPOT := Color(1.0, 0.97, 0.8)
const INK := Color(0.05, 0.03, 0.1)
const GOLD := Color("ffc43a")
const DINGS := 3
const DING_EVERY := 18
const CONFETTI: Array[Color] = [Color("46c460"), Color("ffc43a"), Color("f4f1e4"), Color("e0484e")]

## For the street to pick up.
var shake := 0.0
var light := Color.WHITE
var closeness := 0.0

var _run: StreetRun
var _front := Node2D.new()
var _scene: CoachScene
var _tick := 0
var _flash := 0.0
var _bits: Array[Dictionary] = []
## Where he sits. He stays there after the scene.
var _x := 0.0


func _init(run: StreetRun) -> void:
	_run = run
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_front.z_index = 4
	_front.draw.connect(_draw_front)
	add_child(_front)


func play(scene: CoachScene) -> void:
	_scene = scene
	scene.beat_started.connect(_on_beat)


func tick() -> void:
	_tick += 1
	shake = 0.0
	_flash = move_toward(_flash, 0.0, 0.05)
	var visit := _run.visit
	visible = visit != null and visit.room.has_coach
	if visible:
		_x = visit.coach_x()
	elif closeness == 0.0:
		return
	var beat := _beat()
	if beat == "bell":
		if _scene.beat_tick % DING_EVERY == 1 and _scene.beat_tick < DINGS * DING_EVERY:
			shake = 2.0
		if _scene.beat_tick == CoachScene.CHANGES_AT:
			_flash = 1.0
			shake = 8.0
			_throw_confetti()
	closeness = move_toward(closeness, 0.0 if beat in ["", "bye"] else CLOSE_UP, 0.014)
	light = light.lerp(DARK if beat in ["look", "bell", "box", "cheer"] else Color.WHITE, 0.12)
	for bit in _bits:
		bit["age"] += 1
		bit["speed"] = (bit["speed"] as Vector2) * 0.96 + Vector2(0, 0.06)
		bit["at"] += bit["speed"]
	_bits = _bits.filter(func(bit: Dictionary) -> bool: return bit["age"] < 90 and bit["at"].y < 2.0)
	queue_redraw()
	_front.queue_redraw()


func close_to() -> Vector2:
	return Vector2(_x - CoachScene.ROOM / 2.0, -26)


func _beat() -> String:
	return _scene.beat if _run.visit != null and _run.visit.coaching != null and _scene else ""


func _on_beat(beat: String) -> void:
	if beat == "cheer":
		_throw_confetti()


func _throw_confetti() -> void:
	for i in 34:
		var way := Vector2.from_angle(randf_range(-PI, 0.0)) * randf_range(0.8, 3.6)
		_bits.append({"at": Vector2(_x - CoachScene.ROOM, -22), "speed": way, "age": randi_range(0, 20), "color": CONFETTI[i % CONFETTI.size()]})


func _draw() -> void:
	var beat := _beat()
	if beat in ["look", "bell", "box", "cheer"]:
		_draw_spotlight(_x - CoachScene.ROOM)
	var at := Rect2(_x - CELL / 2.0, -CELL, CELL, CELL)
	draw_texture_rect_region(SHEET, at, Rect2(_pose(beat) * CELL, 0, CELL, CELL))


func _pose(beat: String) -> Pose:
	var talks := _tick / TALK_TICKS % 2 == 0
	match beat:
		"short":
			return Pose.TALKS if talks else Pose.POINTS
		"plumber":
			return Pose.CHEWS if talks else Pose.HOLDS_BAR
		"deal":
			return Pose.OFFERS
		"toss":
			return Pose.WAVES
		"look", "bell", "box":
			return Pose.RESTS
		"cheer":
			return Pose.CHEERS
		"bye":
			return Pose.CHEERS if _scene.beat_tick < 60 and talks else Pose.WAVES if talks else Pose.POINTS
	var left: int = _tick % SNACK.reduce(func(sum: int, one: Array) -> int: return sum + one[1], 0)
	for one in SNACK:
		left -= one[1]
		if left < 0:
			return one[0]
	return Pose.HOLDS_BAR


func _draw_spotlight(x: float) -> void:
	var glow := Color(SPOT, 0.16)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 6, -150), Vector2(x + 6, -150), Vector2(x + 26, 2), Vector2(x - 26, 2)]), glow)
	draw_set_transform(Vector2(x, 1), 0.0, Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, 27.0, Color(SPOT, 0.3))
	draw_set_transform(Vector2.ZERO)


func _draw_front() -> void:
	for bit in _bits:
		_front.draw_rect(Rect2((bit["at"] as Vector2).round(), Vector2(2, 1 if bit["age"] / 5 % 2 == 0 else 2)), bit["color"])
	var beat := _beat()
	if beat == "":
		return
	var hero := Vector2(_x - CoachScene.ROOM, 0)
	if beat in ["toss", "look", "bell"] and not _run.arena.hero.has_coach:
		_draw_gloves(hero)
	if beat == "bell":
		_draw_dings(hero)
	if _flash > 0.0:
		_front.draw_rect(Rect2(_run.view_left() - 20, -170, 360, 220), Color(1, 1, 0.94, _flash))
	TextBubble.draw_skip(_front, _scene.skip.share(), _run.view_left())
	if _scene.lines.has(beat):
		var is_coach: bool = _scene.lines[beat][0] == "COACH"
		var tip := Vector2(_x, 0) + HEAD if is_coach else hero + Vector2(0, TextBubble.OVER_HIS_HEAD)
		TextBubble.draw_line_of(_front, _scene, tip, _run.view_left())


## From the coach's hand, over in a bow, into the hero's.
func _draw_gloves(hero: Vector2) -> void:
	var gone := _scene.progress() if _scene.beat == "toss" else 1.0
	var at := Vector2(_x - 11, -26).lerp(hero + Vector2(9, -22), gone) - Vector2(0, sin(gone * PI) * 20.0)
	_front.draw_set_transform(at, gone * TAU if gone < 1.0 else 0.0)
	_front.draw_texture(CoachMoves.GLOVES, Vector2(-8, -6))
	_front.draw_set_transform(Vector2.ZERO)


func _draw_dings(hero: Vector2) -> void:
	var tick := _scene.beat_tick
	for i in DINGS:
		var age := tick - i * DING_EVERY
		if age < 0 or age > 30:
			continue
		var at := hero + Vector2([-34, 32, -2][i], [-52, -60, -74][i])
		var size := 10 + mini(age, 4)
		_front.draw_string_outline(KeyIcons.bold, at - Vector2(14, 0), "DING!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, INK)
		_front.draw_string(KeyIcons.bold, at - Vector2(14, 0), "DING!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, GOLD)
