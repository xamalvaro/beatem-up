class_name KoMeter
extends Node2D
## The KO Meter, below his health. Full, it flashes: the next special knocks out.

const BAR := Rect2(15, 1, 69, 6)
const WORD_SIZE := 9
const EDGE := Color("0a0814")
const EMPTY := Color("2c2d55")
const GREEN := Color("46c460")
const LIGHT := Color("b4f2a0")
const GOLD := Color("ffc43a")
const HOT := Color("fff4b0")
## The bar catches up with the meter this fast.
const CATCH_UP := 0.03
const BUMP := 8

var _share := 0.0
var _shown := 0.0
var _tick := 0
var _bump := 0


func _init() -> void:
	visible = false


func show_share(share: float) -> void:
	visible = true
	if share > _share:
		_bump = BUMP
	_share = share
	if share == 0.0:
		_shown = 0.0


func is_full() -> bool:
	return _share >= 1.0


func tick() -> void:
	_tick += 1
	_bump = maxi(_bump - 1, 0)
	_shown = move_toward(_shown, _share, CATCH_UP)
	queue_redraw()


func _draw() -> void:
	var blink := is_full() and _tick / 6 % 2 == 0
	var color := (HOT if blink else GOLD) if is_full() else LIGHT if _bump > 0 else GREEN
	draw_string_outline(KeyIcons.bold, Vector2(0, 8), "KO", HORIZONTAL_ALIGNMENT_LEFT, -1, WORD_SIZE, 3, EDGE)
	draw_string(KeyIcons.bold, Vector2(0, 8), "KO", HORIZONTAL_ALIGNMENT_LEFT, -1, WORD_SIZE, color if is_full() else Color.WHITE)
	draw_rect(BAR.grow(2.0 if blink else 1.0), GOLD if is_full() else EDGE)
	draw_rect(BAR, EMPTY)
	draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * _shown, BAR.size.y)), color)
	draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * _shown, 1)), Color(1, 1, 1, 0.45))
