class_name ChartScreen
extends MenuScreen
## The Doc's training chart, torn in two. Shows the halves he has found. The
## fight waits while it is open.

const DELAY := 35
const PAPER := Color("e9dfc3")
const SHADE := Color("cdbf9c")
const INK := Color("2c2a3e")
const FAINT := Color("6d6658")
const STAMP := Color("b3262e")
const TOP := 92.0
const SIZE := Vector2(330, 470)
const MIDDLE := 640.0
const TEETH := 14
const PLATE_ZOOM := 4.6
## What the Doc wrote about each of them.
const NOTES: Dictionary[String, Array] = {
	"ROOKIE": ["VITAMIN", ["30 days of vitamins.", "No side effects. None!", "Why not him?"]],
	"DANIEL": ["TEST", ["30 days of vitamins.", "Stronger. Angrier.", "Double the dose."]],
}

var _gate: GatePuzzle
var _newest: GatePuzzle.Hook
var _tick := 0


func _init() -> void:
	super()
	visible = false


func open(gate: GatePuzzle, newest: GatePuzzle.Hook = null) -> void:
	_gate = gate
	_newest = newest
	_tick = 0
	visible = true
	_canvas.queue_redraw()


func tick() -> void:
	_tick += 1
	_canvas.queue_redraw()
	if _tick > DELAY and ["confirm", "attack_b", "pickup", "pause"].any(func(action: String) -> bool: return Input.is_action_just_pressed(action)):
		visible = false


func _draw_page() -> void:
	if _gate == null:
		return
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.027, 0.024, 0.078, 0.78))
	for i in _gate.hooks.size():
		var hook := _gate.hooks[i]
		if hook.has_chart:
			var drop := 60.0 * pow(1.0 - minf(_tick / 16.0, 1.0), 2.0) if hook == _newest else 0.0
			_draw_half(hook, i, Vector2(0, -drop))
		else:
			_draw_missing(i)
	var found := _gate.hooks.filter(func(hook: GatePuzzle.Hook) -> bool: return hook.has_chart).size()
	if found == 2:
		_center("Hang up what each of them lifted", 612, 24, GOLD)
	else:
		_center("On the back: \"The other half is %s.\"" % _gate.clue(), 612, 24, GOLD)
	if _tick > DELAY:
		var wide := KeyIcons.width_of("J", 36.0)
		KeyIcons.draw_key(_canvas, "J", Vector2(640 - wide / 2.0 - 52, 640), 36.0)
		_write("continue", Vector2(640 + wide / 2.0 - 40, 666), 22, SOFT)


## The tear runs down the middle of the page.
func _edge(i: int, away: float) -> PackedVector2Array:
	var side := -1.0 if i == 0 else 1.0
	var shape := PackedVector2Array([Vector2(MIDDLE + side * SIZE.x, TOP), Vector2(MIDDLE + side * SIZE.x, TOP + SIZE.y)])
	for tooth in range(TEETH, -1, -1):
		var jag := sin(tooth * 2.4) * 9.0 + sin(tooth * 5.1) * 5.0
		shape.append(Vector2(MIDDLE + jag + side * away, TOP + SIZE.y * tooth / TEETH))
	return shape


func _draw_half(hook: GatePuzzle.Hook, i: int, at: Vector2) -> void:
	_canvas.draw_set_transform(at)
	_canvas.draw_colored_polygon(_edge(i, 5.0), SHADE)
	_canvas.draw_colored_polygon(_edge(i, 12.0), PAPER)
	var left := MIDDLE - SIZE.x if i == 0 else MIDDLE + 26.0
	var wide := SIZE.x - 26.0
	var note := NOTES[hook.who]
	_canvas.draw_string(KeyIcons.bold, Vector2(left, TOP + 52), note[0], HORIZONTAL_ALIGNMENT_RIGHT if i == 0 else HORIZONTAL_ALIGNMENT_LEFT, wide, 34, STAMP)
	_canvas.draw_line(Vector2(left + 14, TOP + 70), Vector2(left + wide - 14, TOP + 70), FAINT, 2.0)
	_canvas.draw_string(KeyIcons.bold, Vector2(left, TOP + 118), hook.who, HORIZONTAL_ALIGNMENT_CENTER, wide, 40, INK)
	_canvas.draw_string(ThemeDB.fallback_font, Vector2(left, TOP + 146), "lifted", HORIZONTAL_ALIGNMENT_CENTER, wide, 22, FAINT)
	for plate in hook.answer.size():
		PlateView.draw_plate(_canvas, hook.answer[plate].weight, Vector2(left + wide * (0.3 + 0.4 * plate), TOP + 262), PLATE_ZOOM)
	for line in note[1].size():
		_canvas.draw_string(ThemeDB.fallback_font, Vector2(left, TOP + 322 + line * 34), note[1][line], HORIZONTAL_ALIGNMENT_CENTER, wide, 24, INK)
	if i == 1:
		_canvas.draw_string(KeyIcons.bold, Vector2(left, TOP + 442), "the Doc", HORIZONTAL_ALIGNMENT_RIGHT, wide - 24, 26, STAMP)
	_canvas.draw_set_transform(Vector2.ZERO)


func _draw_missing(i: int) -> void:
	var edge := _edge(i, 12.0)
	edge.append(edge[0])
	_canvas.draw_polyline(edge, Color(SOFT, 0.35), 3.0)
	_canvas.draw_string(KeyIcons.bold, Vector2(MIDDLE - SIZE.x if i == 0 else MIDDLE, TOP + SIZE.y / 2.0 + 30), "?", HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 90, Color(SOFT, 0.5))


func _center(text: String, y: float, size: int, color: Color) -> void:
	_canvas.draw_string(KeyIcons.bold, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, color)
