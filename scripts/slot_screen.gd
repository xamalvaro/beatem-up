class_name SlotScreen
extends MenuScreen
## The slot machine up close, while he plays. tools/draw_slots.py paints it.
## It only shows what the SlotMachine decided.

const MACHINE: Texture2D = preload("res://assets/slots/machine.png")
const SYMBOLS: Texture2D = preload("res://assets/slots/symbols.png")
const SIGNS: Texture2D = preload("res://assets/slots/signs.png")
## One dot of the game on the page.
const DOT := 4.0
const INK := Color("0e091a")
const PAPER := Color("faeed0")
const CYAN := Color("5ce2ff")
const RED := Color("ff5a50")
const BOARD := Color("47203a")
const BOARD_TOP := Color("d8343c")
## The places below are in dots: the machine on the screen, the rest on the machine.
const MACHINE_AT := Vector2(136, 20)
const SIGN := Rect2(10, 10, 132, 20)
const WINDOW := Rect2(18, 45, 36, 48)
const WINDOW_STEP := 40.0
const SYMBOL := Vector2(32, 24)
const SYMBOL_STEP := 28.0
const PRICES := Rect2(8, 14, 118, 152)
const ROW := 17.0
const LEVER_TICKS := 26

var _slots: SlotMachine
var _tick := 0


func open(slots: SlotMachine) -> void:
	_slots = slots
	visible = true


func tick(slots: SlotMachine) -> void:
	visible = slots != null
	if visible:
		_slots = slots
		_tick += 1
		_canvas.queue_redraw()


func _draw_page() -> void:
	if _slots == null:
		return
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.015, 0.06, 0.72))
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(DOT, DOT))
	var color := _winning_color()
	var is_lit := _slots.has_won() and _tick / 8 % 2 == 0
	_draw_light(color, is_lit)
	_canvas.draw_texture(MACHINE, MACHINE_AT)
	_draw_sign(color, is_lit)
	for reel in SlotMachine.REELS:
		_draw_reel(reel, color, is_lit)
	_draw_lever()
	_draw_board(is_lit)
	_canvas.draw_set_transform(Vector2.ZERO)
	_write_all()


func _winning_color() -> Color:
	match _slots.prize:
		SlotMachine.Prize.RAY:
			return CYAN
		SlotMachine.Prize.AMBUSH:
			return RED
	return GOLD


func _draw_light(color: Color, is_lit: bool) -> void:
	var middle := MACHINE_AT + Vector2(76, -5)
	if is_lit:
		for side: int in [-1, 1]:
			_canvas.draw_colored_polygon([middle, middle + Vector2(side * 190, -45), middle + Vector2(side * 190, 65)], Color(color, 0.16))
	var on := is_lit or _slots.is_rolling() and _tick / 16 % 2 == 0
	_dots(Rect2(middle - Vector2(11, 6), Vector2(22, 12)), INK)
	_dots(Rect2(middle - Vector2(9, 4), Vector2(18, 9)), (color if is_lit else Color("ff8a5c")) if on else Color("a0242c"))
	_dots(Rect2(middle - Vector2(6, 2), Vector2(3, 5)), Color("ffd9c0"))


func _draw_sign(color: Color, is_lit: bool) -> void:
	var words := 0
	if _slots.has_won():
		words = {SlotMachine.Prize.RAY: 2, SlotMachine.Prize.AMBUSH: 3}.get(_slots.prize, 1)
	var tint := Color("ff7a5c")
	if words > 0:
		tint = Color.WHITE if is_lit else color
	_canvas.draw_texture_rect_region(SIGNS, Rect2(MACHINE_AT + SIGN.position, SIGN.size), Rect2(Vector2(0, words * SIGN.size.y), SIGN.size), tint)


## Cut to the window by hand, symbol by symbol.
func _draw_reel(reel: int, color: Color, is_lit: bool) -> void:
	var window := WINDOW
	window.position += MACHINE_AT + Vector2(reel * WINDOW_STEP, 0)
	_dots(window, PAPER)
	var turned := _slots.position_of(reel)
	var first := floori(turned)
	var strip: Array = _slots.strips[reel]
	for i in range(first - 1, first + 3):
		if i < 0 or i >= strip.size():
			continue
		var y := roundf((WINDOW.size.y - SYMBOL.y) / 2.0 - (i - turned) * SYMBOL_STEP)
		var from := maxf(-y, 0.0)
		var to := minf(SYMBOL.y, WINDOW.size.y - y)
		if to > from:
			var part := Rect2(strip[i] * SYMBOL.x, from, SYMBOL.x, to - from)
			_canvas.draw_texture_rect_region(SYMBOLS, Rect2(window.position + Vector2(2, y + from), part.size), part)
	for edge: float in [0.0, WINDOW.size.y - 5.0]:
		_dots(Rect2(window.position + Vector2(0, edge), Vector2(WINDOW.size.x, 5)), Color(INK, 0.32))
	for edge: float in [5.0, WINDOW.size.y - 10.0]:
		_dots(Rect2(window.position + Vector2(0, edge), Vector2(WINDOW.size.x, 5)), Color(INK, 0.14))
	if is_lit:
		_canvas.draw_rect(Rect2(window.position + Vector2(1, 10), Vector2(34, 28)), color.darkened(0.2), false, 2.0)


func _draw_lever() -> void:
	var pulled := sin(float(_slots.spin_tick) / LEVER_TICKS * PI) if _slots.is_rolling() and _slots.spin_tick < LEVER_TICKS else 0.0
	var socket := MACHINE_AT + Vector2(154, 80)
	var knob := MACHINE_AT + Vector2(150, roundf(28.0 + pulled * 62.0))
	var rod := Rect2(socket, Vector2(4, 0)).expand(Vector2(socket.x, knob.y + 6))
	_dots(rod, INK)
	_dots(Rect2(rod.position + Vector2(1, 0), Vector2(2, rod.size.y)), Color("c8cee0"))
	_dots(Rect2(knob, Vector2(12, 12)), INK)
	_dots(Rect2(knob + Vector2(1, 1), Vector2(10, 10)), BOARD_TOP)
	_dots(Rect2(knob + Vector2(2, 2), Vector2(3, 3)), Color("ffb0a0"))


func _draw_board(is_lit: bool) -> void:
	_dots(PRICES, INK)
	_dots(PRICES.grow(-1), BOARD)
	_dots(Rect2(PRICES.position + Vector2(1, 1), Vector2(PRICES.size.x - 2, 13)), BOARD_TOP)
	for i in SlotMachine.CHANCES.size():
		if is_lit and _slots.prize == i:
			_dots(Rect2(_row(i), Vector2(PRICES.size.x - 2, ROW)), Color("8a3a5c"))
		# The tallest symbols lose their edges, or they would touch.
		var part := Rect2(i * SYMBOL.x, 3, SYMBOL.x, 18)
		_canvas.draw_texture_rect_region(SYMBOLS, Rect2(_row(i) + Vector2(2, 0), part.size), part)


func _row(i: int) -> Vector2:
	return PRICES.position + Vector2(1, 15 + i * ROW)


func _write_all() -> void:
	_write("THREE OF A KIND", (PRICES.position + Vector2(25, 10.5)) * DOT, 30, Color.WHITE)
	for i in SlotMachine.CHANCES.size() + 1:
		var at := (_row(i) + Vector2(38, 11.5)) * DOT
		var color := Color.WHITE
		if i == SlotMachine.Prize.RAY:
			color = CYAN
		elif i == SlotMachine.Prize.AMBUSH:
			color = RED
		elif i == SlotMachine.Prize.NOTHING:
			color = SOFT
		_write(SlotMachine.TITLES[i], at, 28, color)
		var chance := "%d%%" % SlotMachine.chance_of(i as SlotMachine.Prize)
		var wide := KeyIcons.bold.get_string_size(chance, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		_write(chance, Vector2((PRICES.end.x - 5) * DOT - wide, at.y), 28, SOFT if i == SlotMachine.Prize.NOTHING else GOLD)
	var left := (MACHINE_AT + Vector2(19, 103)) * DOT
	_write("POINTS", left + Vector2(0, 32), 22, SOFT)
	_write(PotMeter.with_commas(_slots.points()), left + Vector2(0, 92), 46, GOLD)
	if _slots.is_rolling() or _slots.has_won():
		return
	var keys := left + Vector2(212, 14)
	var can_pay := _slots.can_pay()
	KeyIcons.draw_key(_canvas, "S", keys, 40)
	_write("Spin %d" % SlotMachine.COST if can_pay else "Need %d" % SlotMachine.COST, keys + Vector2(52, 29), 24, Color.WHITE if can_pay else RED)
	KeyIcons.draw_key(_canvas, "D", keys + Vector2(0, 52), 40)
	_write("Step back", keys + Vector2(52, 81), 24, SOFT)


func _dots(box: Rect2, color: Color) -> void:
	_canvas.draw_rect(box, color)
