class_name PotMeter
extends Node2D
## His points, and the pot his combo is filling. When the pot pays out, the
## points fly over to the total.

const TITLE_SIZE := 7
const POT := Rect2(8, 40, 72, 13)
const FULL := 300.0
const TOTAL_RIGHT := 312.0
const TOTAL_Y := 30.0
const SHOWN := 64
## The payment leaves the pot after this long, and arrives this much later.
const WAITS := 18
const FLIES := 30
const BUMP := 6
const INK := Color(0.05, 0.03, 0.1)
const BACK := Color("47203a")
const LOST_BACK := Color("5c1420")
const GOLD := Color("ffce54")
const RED := Color("ff5a50")
const SOFT := Color("d8c6dc")
const WORDS: Dictionary[ComboPot.Ending, String] = {
	ComboPot.Ending.FINISHER: "Finisher: pot doubled!",
	ComboPot.Ending.DROPPED: "Dropped: half the pot",
	ComboPot.Ending.LOST: "Hit: pot lost"}

var _pot: ComboPot
## What was in the last pot, and what it paid.
var _was := 0
var _paid := 0
var _how := ComboPot.Ending.LOST
var _age := SHOWN
var _bump := 0


func _init(pot: ComboPot) -> void:
	_pot = pot
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	pot.banked.connect(func(pot_was: int, points: int, how: ComboPot.Ending) -> void:
		_was = pot_was
		_paid = points
		_how = how
		_age = 0)


func tick() -> void:
	_age = mini(_age + 1, SHOWN)
	_bump = maxi(_bump - 1, 0)
	if _paid > 0 and _age == WAITS + FLIES:
		_bump = BUMP
	queue_redraw()


## The total leaves out what is still on its way.
func shown_points() -> int:
	return _pot.points - (_paid if _age < WAITS + FLIES else 0)


func _draw() -> void:
	_draw_total()
	var is_lost := _pot.pot == 0 and _how == ComboPot.Ending.LOST
	if _pot.pot > 0 or _age < (SHOWN if is_lost else WAITS):
		_draw_pot(_pot.pot if _pot.pot > 0 else _was, is_lost)
	if _pot.pot == 0 and _age < SHOWN and _paid + int(is_lost) > 0:
		_write(WORDS[_how], Vector2(POT.position.x, POT.end.y + 9), TITLE_SIZE, RED if is_lost else GOLD if _how == ComboPot.Ending.FINISHER else SOFT)
	if _paid > 0 and _age >= WAITS and _age < WAITS + FLIES:
		var gone := float(_age - WAITS) / FLIES
		var at := POT.get_center().lerp(Vector2(TOTAL_RIGHT - 24, TOTAL_Y), gone * gone)
		_write("+%d" % _paid, at - Vector2(0, sin(gone * PI) * 12.0), 10, GOLD)


func _draw_pot(amount: int, is_lost: bool) -> void:
	var box := POT
	if is_lost and _age < 20:
		box.position.x += sin(_age * 2.0) * 2.0
	draw_rect(box.grow(1), INK)
	draw_rect(box, LOST_BACK if is_lost else BACK)
	draw_rect(Rect2(box.position + Vector2(0, box.size.y - 2), Vector2(box.size.x * minf(amount / FULL, 1.0), 2)), RED if is_lost else GOLD)
	_write("POT", box.position + Vector2(4, 8.5), TITLE_SIZE, Color.WHITE)
	_write_right(str(amount), box.position + Vector2(box.size.x - 4, 9.5), 10, RED if is_lost else GOLD)


func _draw_total() -> void:
	var points := shown_points()
	if points == 0 and _pot.pot == 0:
		return
	var at := Vector2(TOTAL_RIGHT, TOTAL_Y - _bump / 2.0)
	var wide := _write_right(with_commas(points), at, 11, GOLD)
	draw_circle(at + Vector2(-wide - 7, -4), 4.0, INK)
	draw_circle(at + Vector2(-wide - 7, -4), 3.0, GOLD)
	draw_rect(Rect2(at + Vector2(-wide - 7.5, -5.5), Vector2(1, 3)), Color("a06c34"))


static func with_commas(number: int) -> String:
	var text := str(number)
	for at in range(text.length() - 3, 0, -3):
		text = text.insert(at, ",")
	return text


func _write(text: String, at: Vector2, size: int, color: Color) -> void:
	draw_string_outline(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, INK)
	draw_string(KeyIcons.bold, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _write_right(text: String, end: Vector2, size: int, color: Color) -> float:
	var wide := KeyIcons.bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_write(text, end - Vector2(wide, 0), size, color)
	return wide
