class_name ChiefEntranceView
extends Node2D
## Draws the Chief's fire engine, behind the fighters, and him until the fight
## starts. Afterward the wreck stays there, burning. Only for looks: the
## ChiefEntrance decides what happens when.

const ENGINE: Texture2D = preload("res://assets/story/fire_engine.png")
const SIZE := Vector2(176, 76)
const DOOR_SIZE := Vector2(24, 40)
## Where it stops, from the left of the screen, and how far up the street.
const PARKED_AT := -32.0
const WHEELS_AT := -5.0
const COMES_FROM := -240.0
const DOOR_PLACE := Vector2(101, 23)
const LAND_TICKS := 16
const SIREN: Array[Color] = [Color(1.0, 0.1, 0.1), Color(0.2, 0.35, 1.0)]
const SPARK := Color(1.0, 0.82, 0.4)

## How much closer the camera is while they talk, and the spot it moves toward.
const CLOSE_UP := 0.4
const CLOSE_AT := Vector2(204, 10)

## For the street to pick up.
var shake := 0.0
var closeness := 0.0
var _run: StreetRun
var _speech: SpeechBox
var _front := Node2D.new()
var _tick := 0
var _sparks: Array[Dictionary] = []


func _init(run: StreetRun, speech: SpeechBox) -> void:
	_run = run
	_speech = speech
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_front.z_index = 3
	_front.draw.connect(_draw_front)
	add_child(_front)
	run.entrance_started.connect(func(entrance: ChiefEntrance) -> void:
		entrance.beat_started.connect(_on_beat)
		_speech.open())


func tick() -> void:
	_tick += 1
	shake = 0.0
	var entrance := _run.entrance
	if entrance:
		_run_beat(entrance)
	closeness = move_toward(closeness, CLOSE_UP if entrance and ChiefEntrance.LINES.has(entrance.beat) else 0.0, 0.012)
	for spark in _sparks:
		spark.age += 1
		spark.speed.y += 0.16
		spark.at += spark.speed
	_sparks = _sparks.filter(func(spark: Dictionary) -> bool: return spark.age < 26 and spark.at.y < 2.0)
	_speech.tick(entrance.skip.share() if entrance else 0.0)
	queue_redraw()
	_front.queue_redraw()


func _on_beat(beat: String) -> void:
	if ChiefEntrance.LINES.has(beat):
		_speech.say(ChiefEntrance.LINES[beat][0], ChiefEntrance.LINES[beat][1])
	else:
		_speech.hush()


func close_to() -> Vector2:
	return Vector2(_left(), 0) + CLOSE_AT


func _left() -> float:
	return _run.level.length() - StreetRun.VIEW


func _run_beat(entrance: ChiefEntrance) -> void:
	var now := entrance.beat_tick
	var door := Vector2(_left() + PARKED_AT + 112.0, -44.0)
	match entrance.beat:
		"siren":
			shake = 0.5 * entrance.progress()
		"crash":
			shake = 2.0
			if now == 22:
				shake = 11.0
				_burst(Vector2(_left() + PARKED_AT + 168.0, -14.0), 34)
			elif now < 22 and now % 2 == 0:
				_burst(Vector2(_engine_x() + 146.0, -4.0), 3)
		"first_chop", "second_chop":
			if now == 14:
				shake = 6.0
				_burst(door, 14)
		"door":
			if now == 2:
				shake = 9.0
				_burst(door, 24)
			elif now == 26:
				shake = 4.0
		"step_out":
			if now == LAND_TICKS:
				shake = 10.0
				_burst(Vector2(_left() + ChiefEntrance.DOOR_AT, -1.0), 20)
		"walk":
			if now % 22 == 11:
				shake = 3.0
		"roar":
			if now == 46:
				shake = 12.0
				_burst(Vector2(_left() + ChiefEntrance.CHIEF_AT + 34.0, -2.0), 30)


func _burst(at: Vector2, count: int) -> void:
	for i in count:
		_sparks.append({"at": at, "speed": Vector2(randf_range(-2.6, 2.6), randf_range(-3.4, -0.4)), "age": 0})


func _engine_x() -> float:
	var parked := _left() + PARKED_AT
	var entrance := _run.entrance
	if entrance == null or entrance.beat not in ["siren", "crash", ""]:
		return parked
	if entrance.beat != "crash":
		return parked + COMES_FROM
	return lerpf(parked + COMES_FROM, parked, ease(minf(entrance.beat_tick / 22.0, 1.0), 0.6))


func _draw() -> void:
	if not (_run.level.has_entrance and _run.has_met_chief):
		return
	var entrance := _run.entrance
	var beat := entrance.beat if entrance else ""
	var now := entrance.beat_tick if entrance else 0
	if beat == "siren":
		_draw_headlights()
	var state := 2
	if beat in ["siren", "crash", "smoke"] or beat == "first_chop" and now < 14:
		state = 0
	elif beat in ["first_chop", "second_chop"]:
		state = 1
	var at := Vector2(_engine_x(), WHEELS_AT - SIZE.y)
	# The nose dives while it brakes, and comes back up.
	if beat == "crash" and now >= 16:
		at.y += 2.0 if now < 28 else 0.0
	elif beat in ["first_chop", "second_chop"] and now in range(14, 18):
		at.x += 1.0
	draw_rect(Rect2(at + Vector2(2, SIZE.y - 3), Vector2(170, 5)), StoryArt.SHADOW)
	draw_texture_rect_region(ENGINE, Rect2(at, SIZE), Rect2(Vector2(state * SIZE.x, 0), SIZE))
	_draw_beacon(at, 1.0 if entrance else 0.5)
	if beat not in ["siren", "crash"]:
		var heat := entrance.progress() if beat == "smoke" else 1.0
		for i in 4:
			StoryArt.flame(self, Rect2(at + Vector2(136 + i * 8, 17 - (17 + i * 5 % 9) * heat), Vector2(12, (17 + i * 5 % 9) * heat)), _tick + i * 11)
		for i in 3:
			StoryArt.flame(self, Rect2(at + Vector2(14 + i * 24, 13 - (11 + i * 4) * heat), Vector2(11, (11 + i * 4) * heat)), _tick + i * 17)
		for i in 10:
			_draw_puff(at + Vector2(132 + i % 3 * 12, 4), i * 19)
	if entrance:
		_draw_chief(entrance)


func _draw_beacon(at: Vector2, strength: float) -> void:
	var side := _tick / 9 % 2
	var lamp := at + Vector2(117 + side * 9, 12)
	for reach: float in [30.0, 18.0, 9.0]:
		StoryArt.glow(self, Rect2(lamp - Vector2(reach, reach * 0.7) * 1.4, Vector2(reach * 2.0, reach * 1.4) * 1.4), Color(SIREN[side], 0.3 * strength))


func _draw_headlights() -> void:
	var share := _run.entrance.progress()
	var from := Vector2(_left() - 30.0, -24.0)
	var reach := 120.0 + 220.0 * share
	draw_colored_polygon(PackedVector2Array([from, from + Vector2(reach, -26), from + Vector2(reach, 26)]), Color(1.0, 0.95, 0.75, 0.2 * share))


func _draw_puff(from: Vector2, delay: int) -> void:
	var age := float((_tick + delay) % 150) / 150.0
	var side := 6.0 + age * 16.0
	var at := from + Vector2(sin(age * 5.0 + delay) * 4.0 - age * 10.0, -age * 62.0)
	draw_rect(Rect2((at - Vector2(side, side) / 2.0).round(), Vector2(side, side).round()), Color(0.1, 0.08, 0.13, 0.42 * sin(age * PI)))


func _draw_chief(entrance: ChiefEntrance) -> void:
	var now := entrance.beat_tick
	var at := Vector2(entrance.left + entrance.chief_x(), 0.0)
	var drawing: Cel = Cel.at(Chief._standing, now, true)
	var color := Color.WHITE
	match entrance.beat:
		"step_out":
			# A dark shape with burning eyes drops out of the door.
			var drop := minf(float(now) / LAND_TICKS, 1.0)
			at.y = -14.0 * (1.0 - drop * drop)
			color = Color(0.16, 0.1, 0.2)
			drawing = Cel.at(Chief._skidding, now)
			if now >= LAND_TICKS:
				drawing = Cel.at(Chief._standing, 0)
		"walk":
			color = Color(0.16, 0.1, 0.2).lerp(Color.WHITE, entrance.progress())
			drawing = Cel.at(Chief._stride, now, true)
		"ask", "joke":
			pass
		"gargle":
			at.x += 1.0 if now / 3 % 8 == 0 else 0.0
			drawing = Cel.at(Chief._flinching, now % 40)
		"roar":
			var swing: Array[Cel] = []
			swing.assign(Chief._windups[Zombie.State.CHOP] + Chief._strikes[Zombie.State.CHOP] + Chief._followthroughs[Zombie.State.CHOP])
			drawing = Cel.at(swing, now)
		_:
			return
	StoryArt.cel(self, drawing, at, 1, color)
	if color.r < 0.9:
		draw_rect(Rect2(at + Vector2(2, -47), Vector2(7, 5)), Color(1.0, 0.7, 0.2, 0.25 * (1.0 - color.r)))
		draw_rect(Rect2(at + Vector2(4, -46), Vector2(3, 2)), Color(1.0, 0.84, 0.25, 1.0 - color.r))


func _draw_front() -> void:
	var entrance := _run.entrance
	for spark in _sparks:
		var at: Vector2 = spark.at
		_front.draw_rect(Rect2(at.round(), Vector2(2, 1)), Color(SPARK, 1.0 - spark.age / 26.0))
	if entrance == null:
		return
	if entrance.beat == "siren":
		var flash := _tick / 9 % 2
		_front.draw_rect(Rect2(entrance.left - 20.0, -170, 360, 220), Color(SIREN[flash], 0.1 * entrance.progress()))
	if entrance.beat in ["door", "step_out"]:
		_draw_flying_door(entrance)


## It spins toward the hero, over his head, and out of the picture.
func _draw_flying_door(entrance: ChiefEntrance) -> void:
	var now := entrance.beat_tick + (34 if entrance.beat == "step_out" else 0)
	var start := Vector2(_left() + PARKED_AT, WHEELS_AT - SIZE.y) + DOOR_PLACE + DOOR_SIZE / 2.0
	var at := start + Vector2(now * 5.6, -now * 2.3 + now * now * 0.045)
	var grow := 1.0 + now * 0.03
	_front.draw_set_transform(at, now * 0.24, Vector2(grow, grow))
	_front.draw_texture_rect_region(ENGINE, Rect2(-DOOR_SIZE / 2.0, DOOR_SIZE), Rect2(Vector2(SIZE.x * 3.0, 0), DOOR_SIZE))
	_front.draw_set_transform(Vector2.ZERO)
