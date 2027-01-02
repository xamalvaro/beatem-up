class_name GymBackdrop
extends StreetBackdrop
## The Old Gym behind the fight, painted by tools/draw_gym.py. Dust floats in
## the light, and one lamp has a loose wire.

const GYM: Texture2D = preload("res://assets/gym/gym.png")
const FAULTY_LAMP := Rect2(638, 47, 26, 6)
const SPECKS := 16


func _draw_skyline() -> void:
	pass


func _draw() -> void:
	draw_texture(GYM, Vector2(-MARGIN, -MARGIN))
	var beat := _tick % 310
	if beat < 5 or beat > 12 and beat < 16 or beat > 70 and beat < 73:
		draw_rect(FAULTY_LAMP, Color(0.05, 0.03, 0.1, 0.75))
	for i in SPECKS:
		var age := float((_tick + i * 67) % 420) / 420.0
		var x := floorf(_view_left / 320.0) * 320.0 + fposmod(i * 97.0, 640.0)
		var at := Vector2(x + sin(age * 6.0 + i) * 7.0, 54.0 + i * 13 % 50 + age * 24.0)
		draw_rect(Rect2(at.round(), Vector2.ONE), Color(1.0, 0.92, 0.75, 0.4 * sin(age * PI)))
