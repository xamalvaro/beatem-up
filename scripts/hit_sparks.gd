class_name HitSparks
extends Node2D
## Short star bursts where hits land.

const LIFE := 8

var _bursts: Array[Dictionary] = []


func _init() -> void:
	z_index = 2


func burst(at: Vector2, heavy: bool) -> void:
	_bursts.append({"at": at, "age": 0, "reach": 11.0 if heavy else 7.0})


func tick() -> void:
	for spark in _bursts:
		spark["age"] += 1
	_bursts = _bursts.filter(func(spark: Dictionary) -> bool: return spark["age"] < LIFE)
	queue_redraw()


func _draw() -> void:
	for spark in _bursts:
		var progress: float = float(spark["age"]) / LIFE
		var outer: float = spark["reach"] * sqrt(progress + 0.15)
		var inner := outer * progress
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8.0) * (1.0 if i % 2 == 0 else 0.6)
			draw_line(spark["at"] + ray * inner, spark["at"] + ray * outer, Color(1.0, 0.94, 0.7), 1.5)
