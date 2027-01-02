class_name GloveMeter
extends Node2D
## The boxing gloves he wears, and one mark for each parry left in them.

const MARK := Vector2(4, 4)
const STEP := 5.0
const FEW_LEFT := 2
const RED := Color("e0484e")
const WARNING := Color("ffce54")
const EMPTY := Color("2c2d55")
const EDGE := Color("0a0814")
const ICON := Rect2(0, -3, 10, 10)

var uses_left := 0


func show_uses(left: int) -> void:
	uses_left = left
	queue_redraw()


func _draw() -> void:
	if uses_left <= 0:
		return
	draw_texture_rect(ArmorPickup.PICTURES[Hero.GLOVES], ICON, false)
	draw_rect(Rect2(12, -1, Hero.GLOVE_LIFE * STEP + 1, MARK.y + 2), EDGE)
	for i in Hero.GLOVE_LIFE:
		var color := EMPTY if i >= uses_left else WARNING if uses_left <= FEW_LEFT else RED
		draw_rect(Rect2(Vector2(13 + i * STEP, 0), MARK), color)
