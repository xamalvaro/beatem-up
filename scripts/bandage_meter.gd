class_name BandageMeter
extends Node2D
## Fills up over his head while he bandages himself.

const SIZE := Vector2(20, 3)
const BACK := Color(0.03, 0.02, 0.07, 0.8)
const FILL := Color("8fe08a")

var _hero: Hero


func _init(hero: Hero) -> void:
	_hero = hero


func tick() -> void:
	visible = _hero.state == Hero.State.BANDAGE
	position = _hero.position + Vector2(-SIZE.x / 2.0, -40)
	queue_redraw()


func _draw() -> void:
	draw_texture_rect_region(WeaponPictures.BANDAGE, Rect2(2, -17, 16, 16), Rect2(8, 4, 20, 20))
	draw_rect(Rect2(Vector2.ZERO, SIZE).grow(1.0), BACK)
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE.x * _hero.bandaged_share(), SIZE.y)), FILL)
