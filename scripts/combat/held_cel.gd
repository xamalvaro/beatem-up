class_name HeldCel
extends RefCounted
## A drawing on a fighter's body, such as the axe on the hero's back.

var cel: Cel
var offset := Vector2.ZERO
var is_behind := false


func _init(p_cel: Cel, p_offset := Vector2.ZERO, p_is_behind := false) -> void:
	cel = p_cel
	offset = p_offset
	is_behind = p_is_behind
