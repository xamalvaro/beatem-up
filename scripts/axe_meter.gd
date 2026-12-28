class_name AxeMeter
extends Node2D
## One mark for each hit the axe still has in it. Hidden without an axe.

const MARK := Vector2(7, 3)
const STEP := 8.0
const STEEL := Color("c9d2e6")
const WARNING := Color("ff6a4d")
const EMPTY := Color("2c2d55")
const EDGE := Color("0a0814")
const FEW_LEFT := 3

var hits_left := 0


func show_hits(left: int) -> void:
	hits_left = left
	queue_redraw()


func _draw() -> void:
	if hits_left <= 0:
		return
	draw_rect(Rect2(-2, -1, Hero.AXE_LIFE * STEP + 3, MARK.y + 2), EDGE)
	var color := WARNING if hits_left <= FEW_LEFT else STEEL
	for i in Hero.AXE_LIFE:
		draw_rect(Rect2(Vector2(i * STEP, 0), MARK), color if i < hits_left else EMPTY)
