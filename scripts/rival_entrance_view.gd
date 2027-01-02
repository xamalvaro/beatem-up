class_name RivalEntranceView
extends Node2D
## Draws Daniel until the fight with him starts, and the dark he stands in.
## Only for looks: the RivalEntrance decides what happens when.

const CLOSE_UP := 0.4
const CLOSE_AT := Vector2(162, 10)
const NIGHT := Color(0.02, 0.02, 0.07)
const LAMP := Color(1.0, 0.9, 0.7)
## He says the last word this long after he starts talking.
const AMAZING_AT := 48
const EYES := Color(0.59, 1.0, 0.35)

## For the street to pick up.
var shake := 0.0
var closeness := 0.0
var _run: StreetRun
var _speech: SpeechBox
var _dark := 0.0


func _init(run: StreetRun, speech: SpeechBox) -> void:
	_run = run
	_speech = speech
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	run.rival_entrance_started.connect(func(entrance: RivalEntrance) -> void:
		_dark = 0.0
		entrance.beat_started.connect(_on_beat)
		_speech.open())


func close_to() -> Vector2:
	return Vector2(_run.level.length() - StreetRun.VIEW, 0) + CLOSE_AT


func tick() -> void:
	shake = 0.0
	var scene := _run.rival_entrance
	var talks := scene != null and RivalEntrance.LINES.has(scene.beat)
	closeness = move_toward(closeness, CLOSE_UP if talks else 0.0, 0.012)
	if scene:
		_dark = move_toward(_dark, 0.72 if scene.beat in ["", "dark"] else 0.0, 0.03)
		match scene.beat:
			"vitamins":
				if scene.beat_tick == AMAZING_AT:
					shake = 8.0
			"we_will_see":
				shake = 2.5 if scene.beat_tick < 40 else 0.0
			"bell":
				if scene.beat_tick in [12, 32]:
					shake = 5.0
	queue_redraw()


func _on_beat(beat: String) -> void:
	if RivalEntrance.LINES.has(beat):
		_speech.say(RivalEntrance.LINES[beat][0], RivalEntrance.LINES[beat][1])
	else:
		_speech.hush()


func _draw() -> void:
	var scene := _run.rival_entrance
	if scene == null:
		return
	var at := Vector2(scene.left + RivalEntrance.DANIEL_AT, 0)
	draw_rect(Rect2(scene.left - 40, -180, 400, 260), Color(NIGHT, _dark))
	StoryArt.glow(self, Rect2(at + Vector2(-60, -70), Vector2(120, 90)), Color(LAMP, 0.3 * (1.0 - _dark)))
	_draw_daniel(scene, at)


func _draw_daniel(scene: RivalEntrance, at: Vector2) -> void:
	var now := scene.beat_tick
	var drawing: Cel = Cel.at(Rival._bounce, now, true)
	var facing := -1
	match scene.beat:
		"", "dark":
			facing = 1
			drawing = Cel.at(Rival._hunched, now, true)
		"turn":
			facing = 1 if now < 22 else -1
			drawing = Cel.at(Rival._hunched, now, true)
		"daniel", "weak":
			drawing = Cel.at(Rival._hunched, now, true)
		"vitamins":
			drawing = Cel.at(Rival._hunched, now * 3, true) if now < AMAZING_AT else Cel.at(Rival._flex, now - AMAZING_AT)
			at.x += 1.0 if now < AMAZING_AT and now / 3 % 3 == 0 else 0.0
		"we_will_see":
			drawing = Cel.at(Rival._flex, now)
			at.x += 1.0 if now / 2 % 2 == 0 and now < 40 else 0.0
		"bell":
			drawing = Cel.at(Rival._taunt, now) if now < 40 else Cel.at(Rival._bounce, now, true)
	StoryArt.cel(self, drawing, at, facing, Color.WHITE.lerp(Color(0.1, 0.1, 0.18), _dark / 0.72))
