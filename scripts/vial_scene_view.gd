class_name VialSceneView
extends Node2D
## Draws the vial on the street, in the hero's hand, and close enough to read.

const VIAL: Texture2D = preload("res://assets/story/vial.png")
const SHINE := Color(0.5, 1.0, 0.45)
const CLOSE_UP := 0.5
## The big picture of it, on the screen.
const CARD_AT := Vector2(160, 74)
const CARD_FADE := 0.06

## For the street to pick up.
var closeness := 0.0
var _run: StreetRun
var _speech: SpeechBox
var _card := CanvasLayer.new()
var _picture := Node2D.new()
var _shown := 0.0
var _tick := 0


func _init(run: StreetRun, speech: SpeechBox) -> void:
	_run = run
	_speech = speech
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	z_index = 2
	_card.layer = 2
	_picture.draw.connect(_draw_picture)
	_card.add_child(_picture)
	add_child(_card)
	run.ending_started.connect(func(ending: VialScene) -> void:
		ending.beat_started.connect(_on_beat.bind(ending))
		_speech.open())
	run.ended.connect(func(_won: bool) -> void: _speech.close())


func tick() -> void:
	_tick += 1
	var ending := _run.ending
	closeness = move_toward(closeness, CLOSE_UP if ending and ending.beat != "leave" else 0.0, 0.012)
	_shown = move_toward(_shown, 1.0 if ending and ending.beat in ["read", "wonder"] else 0.0, CARD_FADE)
	queue_redraw()
	_picture.queue_redraw()


func close_to() -> Vector2:
	return Vector2(_run.ending.vial_x if _run.ending else _run.arena.hero.position.x, 0)


func _on_beat(beat: String, ending: VialScene) -> void:
	if ending.lines.has(beat):
		_speech.say(ending.lines[beat][0], ending.lines[beat][1])
	else:
		_speech.hush()


func _draw() -> void:
	var ending := _run.ending
	if ending == null or ending.beat == "leave":
		return
	var at := Vector2(ending.vial_x, -1)
	if ending.is_picked_up():
		var hero := _run.arena.hero
		at = hero.position + Vector2(7 * hero.facing, -12 if ending.is_held_up() else -4)
	StoryArt.glow(self, Rect2(at - Vector2(20, 22), Vector2(40, 38)), Color(SHINE, 0.45 + 0.15 * sin(_tick * 0.12)))
	if ending.is_picked_up():
		_draw_vial(Rect2(at - Vector2(1, 6), Vector2(3, 7)))
	else:
		_draw_vial(Rect2(at - Vector2(3, 2), Vector2(7, 3)))
	_draw_twinkle(at + Vector2(0, -4))


func _draw_vial(place: Rect2) -> void:
	draw_rect(place.grow(1), Color(0.05, 0.03, 0.1))
	draw_rect(place, Color(0.44, 0.86, 0.38))
	draw_rect(Rect2(place.position, Vector2(1, 1) if place.size.y > place.size.x else Vector2(2, 3)), Color(0.9, 0.92, 0.98))


func _draw_twinkle(at: Vector2) -> void:
	var age := _tick % 50
	if age < 14:
		var reach := 5.0 * sin(age / 14.0 * PI)
		draw_rect(Rect2(at - Vector2(reach, 0), Vector2(reach * 2.0 + 1.0, 1)), Color(0.92, 1.0, 0.88))
		draw_rect(Rect2(at - Vector2(0, reach), Vector2(1, reach * 2.0 + 1.0)), Color(0.92, 1.0, 0.88))


func _draw_picture() -> void:
	if _shown <= 0.0:
		return
	_picture.draw_rect(Rect2(0, 0, 320, 180), Color(0.03, 0.02, 0.08, 0.66 * _shown))
	var grow := lerpf(0.7, 1.0, ease(_shown, 0.4))
	StoryArt.glow(_picture, Rect2(CARD_AT - Vector2(96, 90), Vector2(192, 180)), Color(SHINE, 0.5 * _shown))
	_picture.draw_set_transform(CARD_AT, sin(_tick * 0.03) * 0.05, Vector2(grow, grow))
	_picture.draw_texture(VIAL, -VIAL.get_size() / 2.0, Color(1, 1, 1, _shown))
	_picture.draw_set_transform(Vector2.ZERO)
