class_name StreetBackdrop
extends Node2D
## The night street, built from the city tiles, with pools of light from the lamps.

const TILES: Texture2D = preload("res://assets/CITY_TILES/CITY-TILES-.png")
const LENGTH := int(StreetRun.LENGTH)
const MARGIN := 16
const HEIGHT := 196
const SKY := Color(0.05, 0.04, 0.1)
const AMBIENT := Color(0.36, 0.38, 0.59)
const LAMPLIGHT := Color(1.0, 0.89, 0.67)
const WINDOW_LIGHT := Color(1.0, 0.76, 0.36)

const FACADE := 48
## Which of the four building colours each stretch of street uses.
const FACADES: Array[int] = [1, 1, 2, 2, 2, 3, 3, 0, 0, 1, 1, 1, 3, 3, 2, 2, 0, 0, 0, 1, 2, 2, 3, 3, 3, 0, 1, 1]
const LIT_WINDOWS: Array[int] = [3, 8, 14, 18, 23]
const DOORS: Array[int] = [52, 292, 484, 676, 868, 1060, 1204]
const LAMP_SPACING := 154
const FIRST_LAMP := 96
const LAMP_Y := 31
const DUMPSTERS: Array[int] = [160, 620, 1000]
const HYDRANTS: Array[int] = [24, 430, 900, 1236]
const CONES: Array[int] = [545, 575, 1150]
const TAXIS: Array[int] = [330, 1030]
const CROSSWALKS: Array[int] = [690]
## The light map is drawn at half size and smoothed up.
const LIGHT_SCALE := 2


func _init() -> void:
	var light := Sprite2D.new()
	light.texture = _light_map()
	light.centered = false
	light.position = Vector2(-MARGIN, -MARGIN)
	light.scale = Vector2(LIGHT_SCALE, LIGHT_SCALE)
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var multiply := CanvasItemMaterial.new()
	multiply.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	light.material = multiply
	add_child(light)
	var glow := Node2D.new()
	glow.draw.connect(_draw_glow.bind(glow))
	add_child(glow)


func _draw() -> void:
	draw_rect(Rect2(-MARGIN, -MARGIN, LENGTH + 2 * MARGIN, HEIGHT + MARGIN), SKY)
	for i in LENGTH / FACADE + 2:
		var x := i * FACADE - MARGIN
		_tile(Rect2(FACADES[i % FACADES.size()] * FACADE, 128, FACADE, 80), Vector2(x, 36))
		_tile(Rect2(0, 96, FACADE, 32), Vector2(x, 116))
	for x in DOORS:
		_tile(Rect2(176, 4, 16, 28), Vector2(x, 88))
	for x in range(-32, LENGTH + 32, 32):
		for y: int in [148, 164, 180]:
			_tile(Rect2(64, 48, 32, 16), Vector2(x, y))
		draw_rect(Rect2(x + 4, 166, 10, 4), Color(1.0, 0.63, 0.08))
	draw_rect(Rect2(-MARGIN, 147, LENGTH + 2 * MARGIN, 2), Color(0.08, 0.07, 0.16))
	for x in CROSSWALKS:
		draw_rect(Rect2(x - 4, 149, 52, 32), Color(0.18, 0.18, 0.31))
		for stripe in 4:
			draw_rect(Rect2(x, 152 + stripe * 8, 44, 4), Color.WHITE)
	for x in DUMPSTERS:
		_tile(Rect2(144, 22, 32, 18), Vector2(x, 106))
	for x in HYDRANTS:
		_tile(Rect2(178, 32, 12, 14), Vector2(x, 122))
	for x in CONES:
		_tile(Rect2(160, 0, 16, 14), Vector2(x, 122))
	for x in TAXIS:
		_tile(Rect2(144, 55, 48, 38), Vector2(x, 151))


## Things that shine, so the night doesn't darken them.
func _draw_glow(canvas: Node2D) -> void:
	for i in 60:
		var star := Vector2(i * 7919 % LENGTH, i * 104729 % 32)
		canvas.draw_rect(Rect2(star, Vector2.ONE), Color(0.8, 0.85, 1.0, 0.25 + 0.1 * (i % 4)))
	for i in LIT_WINDOWS:
		var window := Rect2(i * FACADE - MARGIN + 6, 61, 36, 18)
		canvas.draw_rect(window, Color(WINDOW_LIGHT, 0.75))
		canvas.draw_rect(Rect2(window.position.x + 17, 61, 2, 18), Color(0.2, 0.12, 0.1))
		canvas.draw_rect(Rect2(window.position.x, 69, 36, 1), Color(0.2, 0.12, 0.1))
	for x in range(FIRST_LAMP, LENGTH, LAMP_SPACING):
		canvas.draw_rect(Rect2(x - 1, LAMP_Y - 5, 2, 5), Color(0.1, 0.1, 0.18))
		canvas.draw_rect(Rect2(x - 7, LAMP_Y, 14, 3), Color(0.1, 0.1, 0.18))
		canvas.draw_rect(Rect2(x - 5, LAMP_Y + 3, 10, 2), LAMPLIGHT)


func _light_map() -> ImageTexture:
	var image := Image.create((LENGTH + 2 * MARGIN) / LIGHT_SCALE, (HEIGHT + MARGIN) / LIGHT_SCALE, false, Image.FORMAT_RGB8)
	for column in image.get_width():
		var x := column * LIGHT_SCALE - MARGIN
		var to_lamp := absf(fposmod(x - FIRST_LAMP + LAMP_SPACING / 2.0, LAMP_SPACING) - LAMP_SPACING / 2.0)
		for row in image.get_height():
			var y := row * LIGHT_SCALE - MARGIN
			var depth := y - LAMP_Y
			var edge := 8.0 + maxf(depth, 0.0) * 0.46
			var strength := 1.0 - smoothstep(edge - 14.0, edge + 10.0, to_lamp)
			strength *= smoothstep(-6.0, 8.0, depth) * (1.0 - 0.75 * smoothstep(108.0, 140.0, depth))
			image.set_pixel(column, row, AMBIENT.lerp(LAMPLIGHT, strength))
	return ImageTexture.create_from_image(image)


func _tile(source: Rect2, at: Vector2) -> void:
	draw_texture_rect_region(TILES, Rect2(at, source.size), source)
