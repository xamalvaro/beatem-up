class_name CoachView
extends Node2D
## The old coach on his bench, the glove that flies and the words of his scenes.
## The ring and the run are on the CoachStage. Only for looks: the CoachScene
## decides what happens when.

const SHEET: Texture2D = preload("res://assets/coach/coach.png")
const CELL := 64.0
enum Pose { HOLDS_BAR, BITES, CHEWS, TALKS, POINTS, OFFERS, WAVES, CHEERS, RESTS }
## Chewing, over and over: a drawing and its ticks.
const SNACK: Array[Array] = [[Pose.HOLDS_BAR, 70], [Pose.BITES, 16], [Pose.CHEWS, 14], [Pose.HOLDS_BAR, 12], [Pose.CHEWS, 14], [Pose.HOLDS_BAR, 12]]
const TALK_TICKS := 9
const HEAD := Vector2(-2, -37)
const CLOSE_UP := 0.3
## Only while nobody speaks, or the bubbles would be cut off.
const CLOSE_BEATS: Array[String] = ["glove", "bonk", "blackout", "toss", "leave"]
const INK := Color(0.05, 0.03, 0.1)
const GOLD := Color("ffc43a")

## For the street to pick up.
var shake := 0.0
var closeness := 0.0

var _run: StreetRun
var _front := Node2D.new()
var _stage := CoachStage.new()
var _scene: CoachScene
var _tick := 0
var _flash := 0.0
## Where he sits. He stays there after the scene.
var _x := 0.0


func _init(run: StreetRun) -> void:
	_run = run
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_stage)
	_front.z_index = 6
	_front.draw.connect(_draw_front)
	add_child(_front)


func play(scene: CoachScene) -> void:
	_scene = scene
	_stage.play(scene)
	scene.beat_started.connect(_on_beat)


func tick() -> void:
	_tick += 1
	_flash = move_toward(_flash, 0.0, 0.07)
	var visit := _run.visit
	visible = visit != null and visit.room.has_coach
	var beat := _beat()
	shake = _stage.shake
	if visible:
		_x = visit.coach_x()
		_stage.tick(_run.view_left(), beat != "")
	if beat == "bonk" and _scene.beat_tick == 0:
		shake = 9.0
	# The stage is as wide as the screen, so the camera has to be back by then.
	if beat != "" and _scene.is_away():
		closeness = 0.0
	else:
		closeness = move_toward(closeness, CLOSE_UP if beat in CLOSE_BEATS else 0.0, 0.03)
	queue_redraw()
	_front.queue_redraw()


func close_to() -> Vector2:
	return Vector2(_x - CoachScene.ROOM / 2.0, -26)


func _beat() -> String:
	return _scene.beat if _run.visit != null and _run.visit.coaching != null and _scene else ""


func _on_beat(beat: String) -> void:
	if beat == "bonk":
		_flash = 1.0


func _draw() -> void:
	var pose := _pose(_beat())
	draw_texture_rect_region(SHEET, Rect2(_x - CELL / 2.0, -CELL, CELL, CELL), Rect2(pose * CELL, 0, CELL, CELL))


func _pose(beat: String) -> Pose:
	var talks := _tick / TALK_TICKS % 2 == 0
	match beat:
		"short":
			return Pose.TALKS if talks else Pose.POINTS
		"think", "lace":
			return Pose.OFFERS
		"what", "glove", "toss":
			return Pose.WAVES
		"bonk", "blackout":
			return Pose.RESTS
		"leave", "wake":
			return Pose.POINTS
		"nine", "early":
			return Pose.CHEWS if talks else Pose.HOLDS_BAR
		"bye":
			return Pose.CHEERS if talks else Pose.POINTS
	var left: int = _tick % SNACK.reduce(func(sum: int, one: Array) -> int: return sum + one[1], 0)
	for one in SNACK:
		left -= one[1]
		if left < 0:
			return one[0]
	return Pose.HOLDS_BAR


func _draw_front() -> void:
	var beat := _beat()
	var left := _run.view_left()
	if beat != "":
		var hero := Vector2(_x - CoachScene.ROOM, 0)
		_draw_gloves(beat, hero)
		_draw_bonk(beat, hero)
	if _flash > 0.0:
		_front.draw_rect(Rect2(left - 20, -170, 360, 220), Color(1, 1, 0.94, _flash))
	if beat == "":
		return
	var dark := _scene.progress() if beat in ["blackout", "leave"] else 1.0 - _scene.progress() if beat == "wake" else 0.0
	if dark > 0.0:
		_front.draw_rect(Rect2(left - 20, -170, 360, 220), Color(0, 0, 0, dark))
	TextBubble.draw_skip(_front, _scene.skip.share(), left)
	if _scene.lines.has(beat):
		var who: String = _scene.lines[beat][0]
		var tip := Vector2(_x, 0) + HEAD if who == "COACH" else Vector2(_x - CoachScene.ROOM, TextBubble.OVER_HIS_HEAD)
		if _scene.is_away():
			tip = _stage.mouth_of(who) + Vector2(left, 0)
		TextBubble.draw_line_of(_front, _scene, tip, left)


## In a bow into his hands, or straight at his head.
func _draw_gloves(beat: String, hero: Vector2) -> void:
	var from := Vector2(_x - 11, -28)
	var at := Vector2.ZERO
	var turn := 0.0
	match beat:
		"toss":
			at = from.lerp(hero + Vector2(9, -22), _scene.progress()) - Vector2(0, sin(_scene.progress() * PI) * 20.0)
			turn = _scene.progress() * TAU
		"leave":
			at = hero + Vector2(9, -22)
		"glove":
			at = from.lerp(hero + Vector2(4, -26), _scene.progress())
			turn = _scene.beat_tick * 0.9
		"bonk":
			# Off his face and up in the air.
			at = hero + Vector2(6 + _scene.beat_tick * 0.3, minf(-28.0 - _scene.beat_tick * 2.6 + _scene.beat_tick * _scene.beat_tick * 0.07, -5.0))
			turn = minf(_scene.beat_tick, 40) * 0.3
		_:
			return
	_front.draw_set_transform(at, turn)
	_front.draw_texture(CoachMoves.GLOVES, Vector2(-8, -6))
	_front.draw_set_transform(Vector2.ZERO)


func _draw_bonk(beat: String, hero: Vector2) -> void:
	if beat != "bonk" or _scene.beat_tick > 40:
		return
	var at := hero + Vector2(-16, -50)
	var size := 16 + maxi(6 - _scene.beat_tick, 0) * 2
	_front.draw_string_outline(KeyIcons.bold, at, "BONK!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, INK)
	_front.draw_string(KeyIcons.bold, at, "BONK!", HORIZONTAL_ALIGNMENT_LEFT, -1, size, GOLD)
