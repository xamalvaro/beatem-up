class_name RoomBackdrop
extends Node2D
## The room he is in. Its picture holds the room twice: closed, and below that
## with everything open, so each searched piece is copied from there.

const PICTURES: Dictionary = {
	"pizza": preload("res://assets/rooms/pizza.png"),
	"hotel": preload("res://assets/rooms/hotel.png"),
	"laundry": preload("res://assets/rooms/laundry.png"),
	"drugstore": preload("res://assets/rooms/drugstore.png"),
	"cinema": preload("res://assets/rooms/cinema.png"),
	"bar": preload("res://assets/rooms/bar.png"),
	"grocery": preload("res://assets/rooms/grocery.png"),
}
const SIZE := Vector2(352, 212)
## The pictures start this far outside the room, to cover screen shake.
const MARGIN := Vector2(16, 16)

var _room: Room


func show_room(room: Room) -> void:
	_room = room
	visible = room != null
	if room:
		position.x = room.left
		reset_physics_interpolation()
	queue_redraw()


func _draw() -> void:
	if _room == null:
		return
	var picture: Texture2D = PICTURES[_room.id]
	draw_texture_rect_region(picture, Rect2(-MARGIN, SIZE), Rect2(Vector2.ZERO, SIZE))
	for piece in _room.pieces:
		if piece.is_searched:
			var from := Rect2(piece.place.position + MARGIN + Vector2(0, SIZE.y), piece.place.size)
			draw_texture_rect_region(picture, piece.place, from)
