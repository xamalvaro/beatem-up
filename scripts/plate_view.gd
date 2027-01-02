class_name PlateView
extends Node2D
## The plate in his arms, and the key that takes, hangs up or searches.

const SHEET: Texture2D = preload("res://assets/gym/plates.png")
const CELL := 20.0
const KEY_SIZE := 9.0
const SKIN := Color("e0a878")
const GOLD := Color(1.0, 0.84, 0.35)
const GRAY := Color(0.72, 0.74, 0.84)
const EDGE := Color(0.05, 0.03, 0.1)
## From his feet to the lower edge of the plate in his arms.
const ARMS := Vector2(6, -11)
## The hanging plates must stay in sight.
const BELOW_HOOK := -50.0
const BAR := Vector2(20, 3)
const NEWS_TICKS := 70

var _gate: GatePuzzle
var _hero: Hero
var _tick := 0
var _news_at := Vector2.ZERO
var _news_left := 0


func _init(gate: GatePuzzle, hero: Hero) -> void:
	_gate = gate
	_hero = hero
	z_index = 2
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	gate.searched.connect(_on_searched)


func _on_searched(spot: GatePuzzle.Spot) -> void:
	if spot.half == null and not spot.hides_zombie:
		_news_at = Vector2(spot.x, -spot.height)
		_news_left = NEWS_TICKS


func _physics_process(_delta: float) -> void:
	_tick += 1
	_news_left = maxi(_news_left - 1, 0)
	queue_redraw()


## `bottom` is the middle of its lower edge.
static func draw_plate(canvas: CanvasItem, weight: int, bottom: Vector2, zoom := 1.0, tint := Color.WHITE) -> void:
	var i := GatePuzzle.WEIGHTS.find(weight)
	canvas.draw_texture_rect_region(SHEET, Rect2(bottom - Vector2(CELL / 2.0, CELL) * zoom, Vector2(CELL, CELL) * zoom), Rect2(i * CELL, 0, CELL, CELL), tint)
	var middle := bottom + Vector2(0.5, -7.0 - i / 2) * zoom
	canvas.draw_string(KeyIcons.bold, middle + Vector2(-10, 2.3) * zoom, str(weight), HORIZONTAL_ALIGNMENT_CENTER, CELL * zoom, roundi(6 * zoom), tint)


func _draw() -> void:
	if _gate.carried:
		var at := _hero.position + Vector2(ARMS.x * _hero.facing, ARMS.y)
		draw_plate(self, _gate.carried.weight, at)
		for side: int in [-1, 1]:
			draw_rect(Rect2(at + Vector2(side * 6 - 1.5, -5), Vector2(3, 3)), EDGE)
			draw_rect(Rect2(at + Vector2(side * 6 - 1, -4.5), Vector2(2, 2)), SKIN)
	_draw_prompt()
	if _news_left > 0:
		_write("NOTHING", _news_at, Color(GRAY, minf(_news_left / 20.0, 1.0)))


func _draw_prompt() -> void:
	var spot := _gate.spot_in_reach()
	if spot:
		var at := Vector2(spot.x, -spot.height)
		_draw_key("SEARCH", at)
		if _gate.progress > 0:
			var bar := Rect2(at + Vector2(-BAR.x / 2.0, KEY_SIZE + 2), BAR)
			draw_rect(bar.grow(1), EDGE)
			draw_rect(Rect2(bar.position, Vector2(BAR.x * _gate.progress / GatePuzzle.SEARCH_TICKS, BAR.y)), GOLD)
		return
	if not _gate.can_act():
		return
	var hook := _gate.hook_in_reach()
	if _gate.carried:
		if hook:
			_draw_key("HANG UP", Vector2(hook.x - 24.0, BELOW_HOOK))
	elif _gate.plate_in_reach():
		_draw_key("TAKE", Vector2(_gate.plate_in_reach().x, BELOW_HOOK))
	else:
		_draw_key("TAKE OFF", Vector2(hook.x - 24.0, BELOW_HOOK))


func _draw_key(what: String, at: Vector2) -> void:
	at.y -= float(_tick / 12 % 2)
	KeyIcons.draw_key(self, "E", at - Vector2(KeyIcons.width_of("E", KEY_SIZE) / 2.0, 0), KEY_SIZE)
	_write(what, at - Vector2(0, 3), GOLD)


func _write(text: String, at: Vector2, color: Color) -> void:
	draw_string_outline(ThemeDB.fallback_font, at - Vector2(40, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, 3, Color(EDGE, color.a))
	draw_string(ThemeDB.fallback_font, at - Vector2(40, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, color)
