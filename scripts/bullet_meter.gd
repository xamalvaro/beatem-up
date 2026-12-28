class_name BulletMeter
extends Node2D
## One bullet for each shot left in his gun. Hidden without a gun.

const SHEET: Texture2D = preload("res://assets/guns/bullet_icons.png")
const STEP := 7.0
const USED := Color(0.25, 0.25, 0.45, 0.8)

var gun: Gun
## Bullets in his bag.
var spare := 0


func show_gun(p_gun: Gun) -> void:
	gun = p_gun
	queue_redraw()


func show_spare(bullets: int) -> void:
	if bullets != spare:
		spare = bullets
		queue_redraw()


func _draw() -> void:
	if gun == null:
		return
	for i in gun.capacity:
		var tint := Color.WHITE if i < gun.bullets else USED
		draw_texture_rect_region(SHEET, Rect2(i * STEP, 0, 16, 16), Rect2(gun.picture * 16, 0, 16, 16), tint)
	if spare > 0:
		draw_string(KeyIcons.bold, Vector2(gun.capacity * STEP + 6, 11), "+%d" % spare, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
