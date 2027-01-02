class_name FinisherEffects
extends Node2D
## Streaks and rings that make each finisher look different. Only for looks.

const TRAIL_LENGTH := 14
const RING_TICKS := 16

var _arena: Arena
var _move := ""
var _age := 0
var _trail: Array[Vector2] = []
var _ring_at := Vector2.ZERO
var _ring_age := RING_TICKS


func _init(arena: Arena) -> void:
	_arena = arena
	arena.hero.move_started.connect(_on_move_started)
	arena.hit_landed.connect(_on_hit_landed)


func tick() -> void:
	if _arena.hero.hitstop == 0:
		_age += 1
	_ring_age += 1
	_trail.push_front(_arena.hero.position)
	if _trail.size() > TRAIL_LENGTH:
		_trail.pop_back()
	queue_redraw()


func _on_move_started(move: Move) -> void:
	_move = move.id if move.finishes != "" else ""
	_age = 0
	_trail.clear()


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	var move := _arena.hero.move
	# In a burst of punches only the last one gets the rays.
	if _move != "" and hit == (move.last_hit if move.last_hit else move.hit):
		_ring_at = at
		_ring_age = 0


func _draw() -> void:
	if _ring_age < RING_TICKS:
		_draw_ring(float(_ring_age) / RING_TICKS)
	for zombie in _arena.zombies:
		if zombie.is_bowling and absf(zombie.velocity.x) > 1.0:
			_draw_speed_lines(zombie)
	if _arena.hero.state != Hero.State.ATTACK:
		return
	match _move:
		"rocket_kick":
			_draw_fire_trail()
		"whirlwind":
			_draw_whirl()
		"sky_breaker":
			_draw_rising_light()


func _draw_ring(progress: float) -> void:
	for i in 12:
		var ray := Vector2.from_angle(i * TAU / 12.0)
		var from := _ring_at + ray * (6.0 + 26.0 * progress)
		draw_line(from, _ring_at + ray * (12.0 + 36.0 * sqrt(progress)), Color(1.0, 0.95, 0.7, 1.0 - progress), 2.0)


func _draw_speed_lines(zombie: Zombie) -> void:
	var back := -signf(zombie.velocity.x)
	for i in 5:
		var y := -5.0 - i * 5.0
		var length := 30.0 + (i * 13 + _age * 7) % 22
		draw_line(zombie.position + Vector2(back * (10 + i * 3), y), zombie.position + Vector2(back * length, y), Color(0.9, 0.92, 1.0, 0.7), 1.0)


func _draw_fire_trail() -> void:
	for i in range(1, _trail.size()):
		var heat := 1.0 - float(i) / TRAIL_LENGTH
		var at := _trail[i] + Vector2(-5.0, -20.0 + sin(i * 2.0 + _age) * 3.0)
		draw_rect(Rect2(at, Vector2(9, 7) * heat), Color(1.0, 0.35 + 0.5 * heat, 0.1, heat * 0.8))


func _draw_whirl() -> void:
	var progress := (_age - 8) / 32.0
	if progress <= 0.0 or progress >= 1.0:
		return
	for ring in 3:
		var points := PackedVector2Array()
		for i in 15:
			var angle := progress * TAU * 1.6 + ring * TAU / 3.0 + i * 0.1
			points.append(_arena.hero.position + Vector2(cos(angle) * (30.0 + 16.0 * progress), -9.0 - ring * 6.0 + sin(angle) * 7.0))
		draw_polyline(points, Color(0.55, 0.85, 1.0, 0.9 - progress * 0.6), 2.0)


func _draw_rising_light() -> void:
	var progress := (_age - 5) / 21.0
	if progress < 0.0 or progress >= 1.0:
		return
	for i in 5:
		var x := _arena.hero.facing * (6.0 + i * 4.0)
		var top := -30.0 - 95.0 * sqrt(progress) + absf(i - 2.0) * 9.0
		draw_line(_arena.hero.position + Vector2(x, -6.0 - 60.0 * progress), _arena.hero.position + Vector2(x, top), Color(1.0, 0.9, 0.35, 0.9 * (1.0 - progress)), 2.0)
