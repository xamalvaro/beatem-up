class_name LessonScreen
extends MenuScreen
## Shows what he just learned, played by him next to its buttons. The fight
## waits while it is open.

const BASICS := "basics"
## Presses from the end of a fight must not close it unread.
const DELAY := 35
const CARD_BOX := Rect2(240, 130, 800, 450)
const KEY := 44.0
## Who taught him, and what they said.
const MEMORIES: Dictionary[String, Array] = {
	BASICS: ["What he already knows", "\"Hands up, chin down, kid.\"", "his old boxing coach"],
	"shove": ["New combo", "\"Shoulder first, rookie. Every door opens.\"", "the Chief, week 1"],
	"spin_sweep": ["New combo", "\"Surrounded? Clear the floor.\"", "the Chief, week 4"],
	"flying_kick": ["New combo", "\"Door still stuck? Use your boots.\"", "the Chief, week 9"],
	"uppercut": ["New combo", "\"Bend your knees. Then take their head off.\"", "his old boxing coach"],
	"slip": ["Old boxing move, bare hands only", "\"Don't block it, kid. Be somewhere else.\"", "his old boxing coach"],
	"body_hook": ["Old boxing move, bare hands only", "\"Hands up high? Then go downstairs.\"", "his old boxing coach"],
	"haymaker": ["Old boxing move, bare hands only", "\"Throw that one when you mean it.\"", "his old boxing coach"],
	Skills.AXE: ["New weapon combos", "", ""],
	Skills.GUN: ["New weapon combos", "", ""],
}
const BASIC_KEYS: Array[Array] = [
	["Punch", ["S"]], ["Kick", ["D"]], ["Jump", ["J"]], ["Parry", ["A"]],
	["Combo", ["S", ">", "S", ">", "S"]], ["Combo", ["S", ">", "S", ">", "D"]]]
const AXE_KEYS: Array[Array] = [
	["Chop", ["S"]], ["Full swing", ["D"]], ["Slam", ["S", "+", "D"]], ["Throw", ["T"]],
	["Rising axe", ["S", ">", "S", ">", "r", "d", "dr", "+", "S"]], ["Axe whirlwind", ["S", ">", "S", ">", "d", "dl", "l", "+", "D"]]]
const GUN_KEYS: Array[Array] = [
	["Aim", ["F"]], ["Shoot", ["F", "+", "S"]], ["Turn the gun", ["F", "+", "u", "/", "d"]], ["Next weapon", ["Q"]],
	["Combo", ["S", ">", "S", ">", "F", "+", "S"]]]

var _what := ""
var _tick := 0


func _init() -> void:
	super()
	visible = false


func open(what: String) -> void:
	_what = what
	_tick = 0
	visible = true
	_canvas.queue_redraw()


func tick() -> void:
	_tick += 1
	_canvas.queue_redraw()
	if _tick > DELAY and ["confirm", "attack_b", "pickup", "pause"].any(func(action: String) -> bool: return Input.is_action_just_pressed(action)):
		visible = false


func _draw_page() -> void:
	if _what == "":
		return
	var memory := MEMORIES[_what]
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.027, 0.024, 0.078, 0.72))
	_canvas.draw_rect(CARD_BOX, Color("0f0e24f2"))
	_canvas.draw_rect(CARD_BOX, GOLD_EDGE, false, 4.0)
	_center(memory[0], 176, 22, GOLD)
	if _what in Skills.SPECIALS + Skills.BOXING:
		_draw_special()
	else:
		_draw_keys()
	if memory[1] != "":
		_center(memory[1], 528, 24, TEXT)
		_center(memory[2], 556, 18, SOFT)
	if _tick > DELAY:
		var wide := KeyIcons.width_of("J", 36.0)
		KeyIcons.draw_key(_canvas, "J", Vector2(640 - wide / 2.0 - 52, 600), 36.0)
		_write("continue", Vector2(640 + wide / 2.0 - 40, 626), 22, SOFT)


## The special on the left, and what it becomes after two hits on the right.
func _draw_special() -> void:
	var finisher := HeroMoves.named(HeroMoves.named(_what).finisher)
	_center(HeroMoves.named(_what).title.to_upper(), 226, 40, TEXT)
	var left := Rect2(270, 252, 360, 236)
	var right := Rect2(650, 252, 360, 236)
	_box(left, false)
	_box(right, true)
	_draw_move(_what, left.position + Vector2(180, 144), 3.2)
	_draw_move(finisher.id, right.position + Vector2(180, 144), 3.2)
	var moves := MoveList.MOVES + MoveList.BOXING
	var finishers := MoveList.FINISHERS + MoveList.BOXING_FINISHERS
	var keys := _keys_of(_what, moves)
	_draw_centered_row(keys, left, 156)
	_center_in(_note_of(_what, moves), left, 222, 18, SOFT)
	_center_in("After two hits: " + finisher.title, right, 26, 19, GOLD)
	_draw_centered_row(MoveList.TWO_HITS + [">"] + _keys_of(finisher.id, finishers), right, 160, 32.0)
	_center_in(_note_of(finisher.id, finishers), right, 222, 18, SOFT)


func _draw_keys() -> void:
	var rows := BASIC_KEYS
	var title := "BOXER'S BASICS"
	if _what == Skills.AXE:
		rows = AXE_KEYS
		title = "THE AXE"
	elif _what == Skills.GUN:
		rows = GUN_KEYS
		title = "GUNS"
	_center(title, 226, 40, TEXT)
	for i in rows.size():
		var at := Vector2(290 + i % 2 * 370, 262 + i / 2 * 78)
		_write(rows[i][0], at + Vector2(0, 14), 20, SOFT)
		KeyIcons.draw_row(_canvas, rows[i][1], at + Vector2(0, 22), KEY if rows[i][1].size() < 8 else 32.0)
	if _what == BASICS:
		return
	_center("All of them are in the move list", 536, 20, SOFT)
	KeyIcons.draw_key(_canvas, "TAB", Vector2(820, 513), 30.0)


func _draw_move(id: String, feet: Vector2, zoom: float) -> void:
	var cel := MoveLoop.cel_at(HeroMoves.named(id), _tick, false)
	_canvas.draw_set_transform(feet, 0.0, Vector2(-zoom if cel.mirrored else zoom, zoom))
	var size := Vector2(cel.size, cel.size)
	_canvas.draw_texture_rect_region(cel.sheet, Rect2(Vector2(-cel.middle, -cel.size), size), Rect2(Vector2(cel.column, cel.row) * cel.size, size))
	_canvas.draw_set_transform(Vector2.ZERO)


func _keys_of(id: String, entries: Array[Dictionary]) -> Array:
	return _entry(id, entries).keys


func _note_of(id: String, entries: Array[Dictionary]) -> String:
	return _entry(id, entries).note


func _entry(id: String, entries: Array[Dictionary]) -> Dictionary:
	return entries[entries.find_custom(func(entry: Dictionary) -> bool: return entry.move == id)]


func _draw_centered_row(keys: Array, box: Rect2, down: float, height := KEY) -> void:
	KeyIcons.draw_row(_canvas, keys, box.position + Vector2((box.size.x - KeyIcons.row_width(keys, height)) / 2.0, down), height)


func _center(text: String, y: float, size: int, color: Color) -> void:
	_canvas.draw_string(KeyIcons.bold, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, color)


func _center_in(text: String, box: Rect2, down: float, size: int, color: Color) -> void:
	_canvas.draw_string(ThemeDB.fallback_font, box.position + Vector2(0, down), text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size, color)
