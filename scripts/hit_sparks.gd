class_name HitSparks
extends Node2D
## Short star bursts where hits land, and the pieces of a broken axe.

const LIFE := 8
const CHIP_LIFE := 40
const CHIP_COLORS: Array[Color] = [Color("d63030"), Color("c9d2e6"), Color("9a6a3a")]

var _bursts: Array[Dictionary] = []
var _chips: Array[Dictionary] = []


func _init() -> void:
	z_index = 2


func burst(at: Vector2, heavy: bool) -> void:
	_bursts.append({"at": at, "age": 0, "reach": 11.0 if heavy else 7.0})


func shatter(at: Vector2) -> void:
	burst(at, true)
	for i in 12:
		var speed := Vector2(randf_range(-1.6, 1.6), randf_range(-3.0, -0.8))
		_chips.append({"at": at, "speed": speed, "age": 0, "color": CHIP_COLORS[i % CHIP_COLORS.size()]})


func tick() -> void:
	for chip in _chips:
		chip["age"] += 1
		chip["speed"].y += Fighter.GRAVITY / 2.0
		chip["at"] += chip["speed"]
	_chips = _chips.filter(func(chip: Dictionary) -> bool: return chip["age"] < CHIP_LIFE and chip["at"].y < 0.0)
	for spark in _bursts:
		spark["age"] += 1
	_bursts = _bursts.filter(func(spark: Dictionary) -> bool: return spark["age"] < LIFE)
	queue_redraw()


func _draw() -> void:
	for chip in _chips:
		draw_rect(Rect2((chip["at"] as Vector2).round(), Vector2(2, 2)), chip["color"])
	for spark in _bursts:
		var progress: float = float(spark["age"]) / LIFE
		var outer: float = spark["reach"] * sqrt(progress + 0.15)
		var inner := outer * progress
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8.0) * (1.0 if i % 2 == 0 else 0.6)
			draw_line(spark["at"] + ray * inner, spark["at"] + ray * outer, Color(1.0, 0.94, 0.7), 1.5)
