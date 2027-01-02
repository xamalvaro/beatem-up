class_name OpenDoors
extends Node2D
## The signs and warm light of the doors he can enter this run.

const SIGN: Texture2D = preload("res://assets/rooms/open_sign.png")
const GLASS := Color(1.0, 0.8, 0.45, 0.55)
const SPILL := Color(1.0, 0.78, 0.42, 0.16)
const WALL_BOTTOM := 116.0

var _rooms: Array[Room]


func _init(rooms: Array[Room]) -> void:
	_rooms = rooms


func _draw() -> void:
	for room in _rooms:
		# The gym's own doors are painted with the light on.
		if room.id not in Room.GYM:
			draw_rect(Rect2(room.door - 5, 92, 10, 13), GLASS)
		for reach: float in [22.0, 27.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(room.door - 8, WALL_BOTTOM), Vector2(room.door + 8, WALL_BOTTOM),
				Vector2(room.door + reach * 0.8, WALL_BOTTOM + reach), Vector2(room.door - reach * 0.8, WALL_BOTTOM + reach)]), SPILL)
		draw_texture(SIGN, Vector2(room.door - 18, room.sign_top))
