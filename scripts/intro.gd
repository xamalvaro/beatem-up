class_name Intro
extends Node2D
## The story before level 1: the boxer, the fire, the academy, and the night
## everything went wrong. Only pictures and words, so nothing here affects a fight.

signal finished

const RING: Texture2D = preload("res://assets/story/ring.png")
const ACADEMY: Texture2D = preload("res://assets/story/academy.png")
const BOXERS: Texture2D = preload("res://assets/story/boxers.png")
const DOCTOR: Texture2D = preload("res://assets/story/doctor.png")
const BOXER_CELL := 40.0
const MARGIN := Vector2(16, 16)
const GROUND := 142.0
const VIEW := Vector2(320, 180)
## Where the ground is on the screen, above the words.
const FEET_AT := 132.0
const FADE := 0.07
## A line can be tapped away after this long.
const READ_TICKS := 24

enum Place { RING, ACADEMY, CITY, STATION }
## Each beat: its name, where it is, its ticks, who speaks, and the words.
const BEATS: Array[Array] = [
	["vitamins", Place.RING, 230, "THE DOC", "Here, champ. Take your vitamins. Big night."],
	["boxing", Place.RING, 232, "ROOKIE", "Before all this, I was a boxer. Just an amateur, but a good one."],
	["knockout", Place.RING, 150, "", ""],
	["ring_burns", Place.RING, 190, "ROOKIE", "Then my best night went up in flames."],
	["rescue", Place.RING, 190, "CHIEF", "Nice punch, kid. Now move!"],
	["lineup", Place.ACADEMY, 250, "ROOKIE", "He got me out alive. So I hung up my gloves and joined his academy."],
	["welcome", Place.ACADEMY, 220, "CHIEF", "Welcome to Fire Dept 7, rookie. You start tomorrow."],
	["quiet_city", Place.CITY, 170, "ROOKIE", "I went to bed a firefighter."],
	["city_falls", Place.CITY, 250, "ROOKIE", "I woke up to this."],
	["orders", Place.STATION, 230, "CHIEF", "Clear the street, rookie. I'll bring the engine around."],
	["chief_leaves", Place.STATION, 96, "", ""],
	["complaint", Place.STATION, 300, "ROOKIE", "Why does the world have to become a dumpster fire when I finally became a firefighter?"],
	["ready", Place.STATION, 80, "", ""],
]
## What the boxers do while he talks: tick, hero's drawing, and the other one's.
const SPARRING: Array[Array] = [
	[0, 0, 0], [26, 0, 1], [30, 0, 2], [38, 0, 0], [58, 1, 0], [61, 2, 9], [70, 0, 9], [78, 1, 0], [81, 2, 9], [90, 0, 0],
	[118, 0, 3], [123, 0, 5], [134, 0, 0], [150, 3, 0], [154, 4, 9], [156, 5, 9], [166, 0, 9], [178, 0, 0], [200, 1, 0], [203, 2, 9], [212, 0, 0]]
const UPPERCUT: Array[Array] = [[0, 0, 0], [12, 6, 0], [24, 7, 0], [27, 8, 10], [32, 8, 11], [46, 0, 11], [56, 0, 12], [66, 0, 13], [84, 14, 13]]
## Where the Doc watches from, behind the ropes.
const DOC_AT := Vector2(92, 126)
const HERO_X := 146.0
const RIVAL_X := 170.0
const DOC_SHADE := Color(0.62, 0.6, 0.78)
const NIGHT_LIGHT := Color(0.52, 0.56, 0.95)
const DOOM_LIGHT := Color(1.0, 0.72, 0.66)

var skip := SkipHold.new()
var _index := -1
var _beat := ""
var _beat_tick := 0
var _tick := 0
var _dark := 1.0
var _shake := 0.0
var _flash := 0.0
var _speech := SpeechBox.new()
var _street := StreetBackdrop.new()
var _stage := Node2D.new()
var _is_over := false


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_street)
	_stage.draw.connect(_draw_stage)
	add_child(_stage)
	add_child(_speech)
	_speech.open()
	_next_beat()


func _input(event: InputEvent) -> void:
	KeyIcons.notice(event)


func _physics_process(_delta: float) -> void:
	step(InputFrame.from_devices())


static func total_ticks() -> int:
	var total := 0
	for beat: Array in BEATS:
		total += beat[2]
	return total


func step(frame: InputFrame) -> void:
	if _is_over:
		return
	_tick += 1
	_beat_tick += 1
	var beat := BEATS[_index]
	var tapped: bool = beat[4] != "" and _beat_tick > READ_TICKS and SkipHold.is_tap(frame)
	if skip.tick(frame):
		_finish()
		return
	if tapped or _beat_tick >= beat[2]:
		if _index == BEATS.size() - 1:
			_finish()
			return
		_next_beat()
	var is_leaving: bool = _index + 1 < BEATS.size() and BEATS[_index + 1][1] != BEATS[_index][1] and BEATS[_index][2] - _beat_tick < 1.0 / FADE
	_dark = move_toward(_dark, 1.0 if is_leaving else 0.0, FADE)
	_shake *= 0.84
	_flash = move_toward(_flash, 0.0, 0.08)
	_run_beat()
	_look()
	_speech.tick(skip.share())
	_stage.queue_redraw()


func _finish() -> void:
	_is_over = true
	finished.emit()


func _next_beat() -> void:
	var before: int = BEATS[_index][1] if _index >= 0 else -1
	_index += 1
	_beat_tick = 0
	_beat = BEATS[_index][0]
	if BEATS[_index][1] != before:
		_dark = 1.0
	_speech.say(BEATS[_index][3], BEATS[_index][4])


func _run_beat() -> void:
	match _beat:
		"boxing":
			if _beat_tick in [61, 81, 154, 203]:
				_shake = 1.5
		"knockout":
			if _beat_tick == 27:
				_shake = 6.0
				_flash = 0.8
			elif _beat_tick == 56:
				_shake = 3.0
		"ring_burns":
			if _beat_tick in [1, 40]:
				_shake = 4.0
		"city_falls":
			if _beat_tick in [20, 62, 92, 140, 190]:
				_shake = 4.0
				_flash = 0.35


## How far the beat is, from 0 to 1.
func _progress() -> float:
	return clampf(float(_beat_tick) / BEATS[_index][2], 0.0, 1.0)


func _place() -> Place:
	return BEATS[_index][1]


## The camera: what stands in the middle of the screen, and how close it is.
func _look() -> void:
	var middle := 160.0
	var zoom := 1.0
	match _beat:
		"vitamins":
			middle = 134.0
			zoom = lerpf(1.9, 2.1, _progress())
		"boxing":
			middle = 158.0
			zoom = lerpf(1.45, 1.7, _progress())
		"knockout":
			middle = lerpf(158.0, 168.0, smoothstep(0.1, 0.4, _progress()))
			zoom = 1.75
		"ring_burns":
			zoom = lerpf(1.75, 1.35, smoothstep(0.0, 0.3, _progress()))
			middle = 164.0
		"rescue":
			zoom = 1.35
			middle = 164.0
		"lineup":
			zoom = lerpf(1.05, 1.2, _progress())
			middle = 172.0
		"welcome":
			zoom = 1.5
			middle = 172.0
		"orders":
			zoom = 1.35
			middle = 122.0
		"chief_leaves":
			zoom = 1.35
			middle = lerpf(122.0, 128.0, _progress())
		"complaint":
			zoom = lerpf(1.35, 1.9, smoothstep(0.0, 0.5, _progress()))
			middle = lerpf(128.0, 150.0, smoothstep(0.0, 0.5, _progress()))
		"ready":
			zoom = lerpf(1.9, 1.0, smoothstep(0.0, 0.8, _progress()))
			middle = lerpf(150.0, 160.0, _progress())
	scale = Vector2(zoom, zoom)
	# Close to the picture's edge the camera stops.
	var half := VIEW.x / 2.0 / zoom
	middle = clampf(middle, half, maxf(VIEW.x - half, half))
	var feet := FEET_AT if _place() != Place.CITY else GROUND
	if _beat == "ready":
		feet = lerpf(FEET_AT, GROUND, _progress())
	position = Vector2(VIEW.x / 2.0 - middle * zoom, feet - GROUND * zoom)
	position += Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	_street.visible = _place() == Place.STATION
	if _street.visible:
		_street.tick(0.0)


func _draw_stage() -> void:
	match _place():
		Place.RING:
			_draw_ring()
		Place.ACADEMY:
			_draw_academy()
		Place.CITY:
			_draw_city()
		Place.STATION:
			_draw_station()
	_cover(Color(1.0, 0.96, 0.86, _flash))
	_cover(Color(0, 0, 0, _dark))


func _cover(color: Color) -> void:
	if color.a > 0.0:
		_stage.draw_rect(Rect2(-60, -60, 440, 300), color)


func _draw_boxer(row: int, drawing: int, feet: Vector2, facing: int) -> void:
	StoryArt.shadow(_stage, feet, 9.0)
	StoryArt.region(_stage, BOXERS, feet, Rect2(drawing * BOXER_CELL, row * 32, BOXER_CELL, 32), Vector2(BOXER_CELL / 2.0, 32), facing < 0)


func _drawing_at(plan: Array[Array]) -> Array:
	var now: Array = plan[0]
	for one in plan:
		if _beat_tick >= one[0]:
			now = one
	return now


func _draw_ring() -> void:
	_stage.draw_texture(RING, -MARGIN)
	match _beat:
		"vitamins":
			_draw_vitamins()
		"boxing":
			_draw_doctor(0, DOC_AT, 1, DOC_SHADE)
			_draw_camera_flashes(90)
			var now := _drawing_at(SPARRING)
			var bounce := absf(sin(_tick * 0.12)) * 1.5
			_draw_boxer(1, now[2], Vector2(RIVAL_X + (2.0 if now[2] == 9 else 0.0), GROUND - bounce * 0.6), -1)
			_draw_boxer(0, now[1], Vector2(HERO_X + (3.0 if now[1] in [2, 4, 5] else 0.0), GROUND - bounce), 1)
			_draw_hit_star(Vector2(RIVAL_X - 5.0, GROUND - 23.0), [61, 81, 154, 203])
		"knockout":
			_draw_doctor(0, DOC_AT, 1, DOC_SHADE)
			_draw_camera_flashes(12 if _beat_tick > 30 else 90)
			var now := _drawing_at(UPPERCUT)
			var flight := clampf((_beat_tick - 27) / 29.0, 0.0, 1.0)
			_draw_boxer(1, now[2], Vector2(RIVAL_X + flight * 34.0, GROUND - sin(flight * PI) * 26.0), -1)
			var hop := absf(sin((_beat_tick - 84) * 0.16)) * 7.0 if _beat_tick > 84 else 0.0
			_draw_boxer(0, now[1], Vector2(HERO_X + 6.0, GROUND - hop), 1)
			_draw_hit_star(Vector2(RIVAL_X - 2.0, GROUND - 28.0), [27])
			if _beat_tick > 62:
				_write_big("K.O.!", 62)
		_:
			_draw_burning_ring()


## The Doc hands it over, and he drinks it like before every fight.
func _draw_vitamins() -> void:
	var at := Vector2(HERO_X - 22.0, GROUND)
	var is_drinking := _beat_tick > 95 and _beat_tick < 165
	_draw_doctor(1 if _beat_tick > 24 and _beat_tick <= 95 else 0, at, 1)
	var bounce := 0.0 if is_drinking else absf(sin(_tick * 0.12)) * 1.5
	_draw_boxer(0, 0, Vector2(HERO_X, GROUND - bounce), -1)
	if is_drinking:
		StoryArt.glow(_stage, Rect2(HERO_X - 17, GROUND - 40, 26, 26), Color(0.5, 1.0, 0.45, 0.35))
		# It stands on his raised glove and tips towards his mouth.
		for step: Vector2 in [Vector2(-9, -33), Vector2(-8, -31), Vector2(-7, -29)]:
			_stage.draw_rect(Rect2(Vector2(HERO_X, GROUND) + step, Vector2(5, 4)), Color(0.05, 0.03, 0.1))
		for step: Vector2 in [Vector2(-8, -32), Vector2(-7, -30), Vector2(-6, -28)]:
			_stage.draw_rect(Rect2(Vector2(HERO_X, GROUND) + step, Vector2(3, 2)), Color(0.44, 0.86, 0.38))
	elif _beat_tick > 24 and _beat_tick <= 95:
		StoryArt.glow(_stage, Rect2(at + Vector2(-5, -38), Vector2(28, 28)), Color(0.5, 1.0, 0.45, 0.35))


func _draw_doctor(drawing: int, feet: Vector2, facing: int, color := Color.WHITE) -> void:
	StoryArt.cel(_stage, Cel.new(DOCTOR, 0, drawing), feet, facing, color)


func _draw_burning_ring() -> void:
	var is_rescue := _beat == "rescue"
	var heat := 1.0 if is_rescue else smoothstep(0.0, 0.5, _progress())
	_stage.draw_rect(Rect2(-60, -60, 440, 300), Color(1.0, 0.32, 0.06, 0.2 * heat + 0.04 * sin(_tick * 0.2) * heat))
	for i in 16:
		var tall := (26.0 + i * 17 % 23) * clampf(heat * 1.6 - float(i * 7 % 16) / 16.0, 0.0, 1.0)
		if tall > 2.0:
			StoryArt.flame(_stage, Rect2(-4 + i * 21, 122 - tall, 24, tall), _tick + i * 11)
	# The Doc is in no hurry. He walks out as if he knew.
	if not is_rescue:
		_draw_doctor(2 + _beat_tick / 9 % 8, DOC_AT - Vector2(maxf(_beat_tick - 30.0, 0.0) * 0.42, 0), -1, DOC_SHADE)
	_draw_smoke(heat)
	_draw_boxer(1, 13, Vector2(RIVAL_X + 34.0, GROUND), -1)
	if not is_rescue:
		_draw_boxer(0, 9 if _beat_tick < 70 else 0, Vector2(HERO_X + 6.0, GROUND), 1 if _beat_tick < 90 else -1)
		return
	var walk := minf(_beat_tick / 70.0, 1.0)
	var leaving := maxf(_beat_tick - 130.0, 0.0)
	# He comes in from the left, and they run back out that way.
	var chief := Vector2(lerpf(30.0, 112.0, walk) - leaving * 1.5, GROUND)
	StoryArt.cel(_stage, StoryArt.human_chief(_beat_tick, walk < 1.0 or leaving > 0.0), chief, -1 if leaving > 0.0 else 1)
	if leaving > 0.0:
		_draw_boxer(0, 0, Vector2(HERO_X + 6.0 - leaving * 1.8, GROUND - absf(sin(leaving * 0.3)) * 3.0), -1)
	else:
		_draw_boxer(0, 0, Vector2(HERO_X + 6.0, GROUND), -1)


func _draw_smoke(amount: float) -> void:
	for i in 22:
		var age := float((_tick + i * 37) % 200) / 200.0
		var side := 10.0 + age * 26.0
		var at := Vector2(i * 53 % 340 - 10 + sin(age * 4.0 + i) * 8.0, 116.0 - age * 120.0)
		_stage.draw_rect(Rect2((at - Vector2(side, side) / 2.0).round(), Vector2(side, side).round()), Color(0.1, 0.07, 0.11, 0.3 * amount * sin(age * PI)))


func _draw_camera_flashes(every: int) -> void:
	for i in 6:
		var beat := (_tick + i * 29) / 4
		if beat % maxi(every / 4, 3) == i % 3:
			var at := Vector2((beat * 71 + i * 97) % 320, 66 + (beat * 13 + i * 7) % 24)
			_stage.draw_rect(Rect2(at - Vector2(3, 0), Vector2(7, 1)), Color(1, 1, 1, 0.8))
			_stage.draw_rect(Rect2(at - Vector2(0, 3), Vector2(1, 7)), Color(1, 1, 1, 0.8))


func _draw_hit_star(at: Vector2, when: Array[int]) -> void:
	for start in when:
		var age := _beat_tick - start
		if age >= 0 and age < 8:
			for i in 6:
				var way := Vector2.from_angle(i * TAU / 6.0 + 0.3)
				_stage.draw_line(at + way * (2.0 + age), at + way * (5.0 + age * 1.6), Color(1.0, 0.95, 0.7, 1.0 - age / 8.0), 1.0)


func _write_big(text: String, since: int) -> void:
	var grow := 1.0 + maxf(6.0 - (_beat_tick - since), 0.0) * 0.2
	var size := 26
	# Undo the camera, so the letters stay in the middle of the screen.
	_stage.draw_set_transform((Vector2(160, 62) - position) / scale, -0.06, Vector2(grow, grow) / scale)
	var at := Vector2(-KeyIcons.bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0, 0)
	_stage.draw_string_outline(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.05, 0.02, 0.08))
	_stage.draw_string(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("ffd65a"))
	_stage.draw_set_transform(Vector2.ZERO)


func _draw_academy() -> void:
	_stage.draw_texture(ACADEMY, -MARGIN)
	for i in 3:
		var recruit := Cel.new(StoryArt.RECRUITS, 0, i)
		StoryArt.cel(_stage, recruit, Vector2(206.0 + i * 24.0, GROUND), -1)
	var hero := Vector2(182.0, GROUND)
	if _beat == "lineup":
		# The Chief inspects the line, and stops in front of the hero.
		var walk := minf(_beat_tick / 190.0, 1.0)
		StoryArt.cel(_stage, StoryArt.human_chief(_beat_tick, walk < 1.0), Vector2(lerpf(40.0, 142.0, walk), GROUND), 1)
		StoryArt.cel(_stage, HeroMoves.idle[0], hero, -1)
		return
	StoryArt.cel(_stage, StoryArt.human_chief(_beat_tick, false), Vector2(142.0, GROUND), 1)
	if _beat_tick > 110:
		hero.y -= absf(sin((_beat_tick - 110) * 0.14)) * 8.0
		StoryArt.cel(_stage, HeroMoves.fall[0], hero, -1)
	else:
		StoryArt.cel(_stage, Cel.at(HeroMoves.idle, _beat_tick, true), hero, -1)


func _draw_city() -> void:
	var fallen := 0.0 if _beat == "quiet_city" else smoothstep(0.0, 0.75, _progress())
	var drift := -60.0 - _tick % 10000 * 0.04
	var sky := NIGHT_LIGHT.lerp(DOOM_LIGHT, fallen)
	_stage.draw_texture(StreetBackdrop.SKYLINE, Vector2(fposmod(drift, 640.0) - 640.0, -20), sky)
	_stage.draw_texture(StreetBackdrop.SKYLINE, Vector2(fposmod(drift, 640.0), -20), sky)
	if fallen == 0.0:
		_draw_z(Vector2(238, 60))
		return
	_stage.draw_rect(Rect2(-20, -20, 360, 220), Color(1.0, 0.16, 0.05, 0.16 * fallen + 0.03 * sin(_tick * 0.3)))
	for i in 15:
		var wait := float(i * 7 % 15) / 15.0
		var tall := (22.0 + i * 13 % 26) * clampf((fallen - wait * 0.75) * 4.0, 0.0, 1.0)
		if tall > 2.0:
			var x := i * 23.0 - 6.0
			StoryArt.glow(_stage, Rect2(x - 22, 142 - tall * 1.7, 68, tall * 2.6), Color(1.0, 0.42, 0.1, 0.32))
			StoryArt.flame(_stage, Rect2(x, 142 - tall, 24, tall), _tick + i * 9)
	_draw_smoke(fallen * 0.9)
	_stage.draw_rect(Rect2(-20, 141, 360, 80), Color("0d0818"))
	# The dead, walking past in front of the fires.
	for i in 11:
		var x := fposmod(i * 37.0 + i * 29 % 17 + _tick * 0.3, 407.0) - 40.0
		var rise := 30.0 * (1.0 - smoothstep(0.1 + i * 0.03, 0.3 + i * 0.04, _progress()))
		StoryArt.cel(_stage, Cel.at(Zombie._walk, _tick + i * 17, true), Vector2(x, 147.0 + i % 3 * 3 + rise), 1, Color(0.05, 0.03, 0.09), false)


func _draw_z(at: Vector2) -> void:
	for i in 3:
		var age := float((_tick + i * 40) % 120) / 120.0
		_stage.draw_string(KeyIcons.bold, at + Vector2(age * 14.0, -age * 26.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 8 + int(age * 7.0), Color(0.8, 0.86, 1.0, sin(age * PI)))


func _draw_station() -> void:
	StoryArt.dumpster(_stage, Vector2(206, GROUND - 6), _tick)
	var hero := Vector2(128.0, GROUND)
	match _beat:
		"orders":
			StoryArt.cel(_stage, StoryArt.human_chief(_beat_tick, false), Vector2(92.0, GROUND), 1)
			StoryArt.cel(_stage, Cel.at(HeroMoves.idle, _beat_tick, true), hero, -1)
		"chief_leaves":
			# Into the fire station, and out of this story as a man.
			var gone := smoothstep(0.72, 1.0, _progress())
			StoryArt.cel(_stage, StoryArt.human_chief(_beat_tick, true), Vector2(lerpf(92.0, 34.0, _progress()), GROUND - 10.0 * _progress()), -1, Color(1, 1, 1, 1.0 - gone), gone < 0.5)
			StoryArt.cel(_stage, Cel.at(HeroMoves.idle, _beat_tick, true), hero, -1)
		"complaint":
			var walk := clampf((_beat_tick - 16) / 24.0, 0.0, 1.0)
			hero.x = lerpf(128.0, 160.0, walk)
			var drawing := Cel.at(HeroMoves.idle, _beat_tick, true)
			if walk > 0.0 and walk < 1.0:
				drawing = Cel.at(HeroMoves.run, _beat_tick, true)
			elif _beat_tick > 200:
				drawing = HeroMoves.arms_crossed
			StoryArt.cel(_stage, drawing, hero, 1)
		"ready":
			hero.x = 160.0
			StoryArt.cel(_stage, HeroMoves.guard, hero, 1)
