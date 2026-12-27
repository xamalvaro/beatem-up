class_name StreetBackdrop
extends Node2D
## A plain night street from the city tiles. The full street comes later.

const TILES: Texture2D = preload("res://assets/CITY_TILES/CITY-TILES-.png")
const LENGTH := 640
const NIGHT := Color(0.45, 0.47, 0.72)
const SKY := Color(0.02, 0.02, 0.05)
const FACADES: Array[int] = [1, 1, 2, 2, 3, 3, 0]


func _draw() -> void:
	draw_rect(Rect2(-16, -16, LENGTH + 32, 212), SKY)
	for i in LENGTH / 48 + 2:
		_tile(Rect2(FACADES[i % FACADES.size()] * 48, 128, 48, 80), Vector2(i * 48 - 16, 36))
		_tile(Rect2(0, 96, 48, 32), Vector2(i * 48 - 16, 116))
	for x in range(60, LENGTH, 144):
		_tile(Rect2(176, 4, 16, 28), Vector2(x, 88))
	for x in range(-32, LENGTH + 32, 32):
		_tile(Rect2(64, 48, 32, 16), Vector2(x, 148))
		_tile(Rect2(64, 48, 32, 16), Vector2(x, 164))
		_tile(Rect2(64, 48, 32, 16), Vector2(x, 180))
		draw_rect(Rect2(x + 4, 166, 10, 4), Color(1.0, 0.63, 0.08) * NIGHT)
	draw_rect(Rect2(-16, 147, LENGTH + 32, 2), Color(0.04, 0.03, 0.08))


func _tile(source: Rect2, at: Vector2) -> void:
	draw_texture_rect_region(TILES, Rect2(at, source.size), source, NIGHT)
