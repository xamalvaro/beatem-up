class_name CoachEffects
extends Node2D
## What a full KO Meter and a knockout look like. Only for looks.

const SPARK_LIFE := 26
const WORD_LIFE := 62
const TWINKLE_LIFE := 30
## How high a zombie has to fly for the twinkle.
const OUT_OF_SIGHT := -134.0
const DARK := Color(0.34, 0.32, 0.46)
const GOLD := Color("ffc43a")
const HOT := Color("fff4b0")
const GREEN := Color("46c460")
const INK := Color(0.05, 0.03, 0.1)
const RED := Color("e0484e")

## For the street to pick up.
var shake := 0.0
var closeness := 0.0
var close_to := Vector2.ZERO
var darkness := 0.0

var _arena: Arena
var _tick := 0
var _sparks: Array[Dictionary] = []
var _word_at := Vector2.ZERO
var _word_age := WORD_LIFE
var _twinkles: Array[Dictionary] = []
var _gone_up: Array[Zombie] = []


func _init(arena: Arena) -> void:
	_arena = arena
	z_index = 2
	arena.hit_landed.connect(_on_hit_landed)


func light() -> Color:
	return Color.WHITE.lerp(DARK, darkness)


func tick() -> void:
	_tick += 1
	shake = 0.0
	var hero := _arena.hero
	var is_knocking := hero.has_coach and hero.state == Hero.State.ATTACK and hero.move.finishes != ""
	darkness = move_toward(darkness, 1.0 if is_knocking else 0.0, 0.14 if is_knocking else 0.05)
	if hero.hitstop == 0:
		closeness *= 0.86
		_word_age += 1
	if hero.is_ko_full() and _tick % 3 == 0:
		_spark(hero.position + Vector2(hero.facing * randf_range(-4, 11), randf_range(-29, -16)), Vector2(0, -0.5))
	if is_knocking and hero.hitstop == 0 and hero.move_tick < hero.move.startup_ticks():
		_spark(hero.position + Vector2(randf_range(-16, 16), -1), Vector2(0, -1.4))
	for zombie in _arena.zombies:
		if zombie.position.y < OUT_OF_SIGHT and zombie not in _gone_up and not zombie.is_alive():
			_gone_up.append(zombie)
			_twinkles.append({"at": Vector2(zombie.position.x, OUT_OF_SIGHT + 2.0), "age": 0})
	_gone_up = _gone_up.filter(func(zombie: Variant) -> bool: return is_instance_valid(zombie) and zombie in _arena.zombies)
	for spark in _sparks:
		spark["age"] += 1
		spark["at"] += spark["speed"]
	_sparks = _sparks.filter(func(spark: Dictionary) -> bool: return spark["age"] < SPARK_LIFE)
	for twinkle in _twinkles:
		twinkle["age"] += 1
	_twinkles = _twinkles.filter(func(twinkle: Dictionary) -> bool: return twinkle["age"] < TWINKLE_LIFE)
	queue_redraw()


func _spark(at: Vector2, speed: Vector2) -> void:
	_sparks.append({"at": at, "speed": speed + Vector2(randf_range(-0.3, 0.3), 0), "age": randi_range(0, 8)})


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	if not hit.is_knockout:
		return
	_word_at = Vector2(at.x, clampf(at.y - 40.0, -80.0, -74.0))
	_word_age = 0
	closeness = 0.22
	close_to = at
	for i in 26:
		_spark(at, Vector2.from_angle(i * TAU / 26.0) * randf_range(1.0, 3.6))


func _draw() -> void:
	for spark in _sparks:
		var age: int = spark["age"]
		var size := 2.0 if age < 12 else 1.0
		draw_rect(Rect2((spark["at"] as Vector2).round(), Vector2(size, size)), HOT if age < 7 else GOLD if age < 16 else GREEN)
	for twinkle in _twinkles:
		_draw_twinkle(twinkle["at"], sin(float(twinkle["age"]) / TWINKLE_LIFE * PI))
	if _word_age < WORD_LIFE:
		_draw_word()


func _draw_twinkle(at: Vector2, size: float) -> void:
	for way: Vector2 in [Vector2(9, 0), Vector2(0, 9)]:
		draw_line(at - way * size, at + way * size, HOT, 1.0)
	draw_circle(at, 2.0 * size, Color.WHITE)


## A jagged star with the two letters in it.
func _draw_word() -> void:
	var left := 1.0 - maxf(_word_age - WORD_LIFE + 14, 0) / 14.0
	var size := 1.25 - minf(_word_age, 5) * 0.05
	_draw_star(_word_at, 29.0 * size, Color(INK, left))
	_draw_star(_word_at, 26.5 * size, Color(RED, left))
	_draw_star(_word_at, 20.0 * size, Color(GOLD, left))
	var letters := int(20 * size)
	var wide := KeyIcons.bold.get_string_size("KO!", HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x
	var at := _word_at + Vector2(-wide / 2.0, letters * 0.36)
	draw_string_outline(KeyIcons.bold, at, "KO!", HORIZONTAL_ALIGNMENT_LEFT, -1, letters, 6, Color(INK, left))
	draw_string(KeyIcons.bold, at, "KO!", HORIZONTAL_ALIGNMENT_LEFT, -1, letters, Color(1, 1, 1, left))


func _draw_star(at: Vector2, reach: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 22:
		var far: float = reach * ([1.0, 0.86, 0.95][i / 2 % 3] if i % 2 == 0 else 0.66)
		points.append(at + Vector2(cos(i * TAU / 22.0) * 1.25, sin(i * TAU / 22.0) * 0.82) * far)
	draw_colored_polygon(points, color)
