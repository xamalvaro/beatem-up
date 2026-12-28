class_name Fighter
extends Node2D
## Shared body for the hero and zombies: position on the ground line, gravity,
## the hit freeze, and drawing. The ground is y = 0 and up is negative.

const GRAVITY := 0.3

var velocity := Vector2.ZERO
var facing := 1
var hitstop := 0
var half_width := 6.0
var height := 28.0
var _flash := 0
var _flash_color := Color.WHITE
var _cel: Cel
var _held: Array[HeldCel] = []
var _jitter := 0.0
## Stays on the ground line while the fighter jumps.
var _shadow := Node2D.new()


func _init() -> void:
	_shadow.show_behind_parent = true
	_shadow.draw.connect(func() -> void: _shadow.draw_rect(Rect2(-9, -1, 18, 2), Color(0, 0, 0, 0.35)))
	add_child(_shadow)


func on_ground() -> bool:
	return position.y >= 0.0


func body_box() -> Rect2:
	return Rect2(position.x - half_width, position.y - height, half_width * 2.0, height)


## Moves one tick. Returns true on the tick the fighter lands.
func move_body(friction := 0.0) -> bool:
	var was_airborne := position.y < 0.0 or velocity.y < 0.0
	if was_airborne:
		velocity.y += GRAVITY
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction)
	position += velocity
	if position.y >= 0.0:
		position.y = 0.0
		velocity.y = 0.0
		return was_airborne
	return false


## Call every tick. Returns true while the hit freeze holds this fighter still.
func tick_hitstop() -> bool:
	_flash = maxi(_flash - 1, 0)
	if hitstop <= 0:
		_jitter = 0.0
		return false
	hitstop -= 1
	return true


func flash(color := Color(8, 8, 8)) -> void:
	_flash = 4
	_flash_color = color


## `held` are extra drawings, on top or behind.
func show_cel(cel: Cel, held: Array[HeldCel] = []) -> void:
	_cel = cel
	_held = held
	_shadow.position.y = -position.y
	queue_redraw()


func _draw() -> void:
	if _cel == null:
		return
	var flipped := (facing < 0) != _cel.mirrored
	draw_set_transform(Vector2(_jitter, 0), 0.0, Vector2(-1 if flipped else 1, 1))
	_draw_all(self, _cel, _held)


func _draw_all(canvas: CanvasItem, cel: Cel, held: Array[HeldCel]) -> void:
	for part in held:
		if part.is_behind:
			_draw_cel(canvas, part.cel, part.offset)
	_draw_cel(canvas, cel, Vector2.ZERO)
	for part in held:
		if not part.is_behind:
			_draw_cel(canvas, part.cel, part.offset)
	if cel.overlay:
		_draw_cel(canvas, cel.overlay, Vector2.ZERO)


## Every drawing has the feet at the bottom.
func _draw_cel(canvas: CanvasItem, cel: Cel, offset: Vector2) -> void:
	var size := Vector2(cel.size, cel.size)
	var source := Rect2(Vector2(cel.column, cel.row) * cel.size, size)
	var tint := _flash_color if _flash > 0 else Color.WHITE
	for sheet in _sheets_for(cel):
		canvas.draw_texture_rect_region(sheet, Rect2(Vector2(-cel.middle, cel.below - cel.size) + offset, size), source, tint)


## Lets a fighter wear something without a second set of drawings.
func _sheets_for(cel: Cel) -> Array[Texture2D]:
	return [cel.sheet]
