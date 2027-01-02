class_name PhoneCallView
extends Node2D
## The phone on the wall of the ring, and what is said in the call after the
## rival falls, in text bubbles.

const PHONE_Y := -78.0
const WIDE := 196.0
const SIZE := 8
const LINE := 10.0
const EDGE := 6.0
const LETTERS_PER_TICK := 1.1
## The bubbles stay this far inside the screen.
const MARGIN := 8.0
const LOWEST_DOC := -85.0
const SKIP_Y := -140.0
const OVER_HIS_HEAD := -42.0
const PAPER := Color("f4f1e4")
const INK := Color(0.05, 0.03, 0.1)
const RED := Color("c8343c")
const NAMES: Dictionary[String, Color] = {"THE DOC": Color("1f7a3a"), "ROOKIE": Color("2456a8")}

var _run: StreetRun
var _x: float
var _tick := 0


func _init(run: StreetRun) -> void:
	_run = run
	_x = run.level.length() - StreetRun.VIEW + PhoneCall.PHONE_AT
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func tick() -> void:
	_tick += 1
	queue_redraw()


func _draw() -> void:
	var call := _run.phone_call
	var rings := call != null and call.beat == "ring" and call.beat_tick % 55 < 34
	_draw_phone(Vector2(_x + (float(_tick / 2 % 3) - 1.0 if rings else 0.0), PHONE_Y), call != null and call.beat in ["pick_up", "best", "tests", "hospital"])
	if call == null or _run.state != StreetRun.State.ENDING:
		return
	_draw_skip(call.skip.share())
	if rings:
		_bubble("", "RING! RING!", Vector2(_x, LOWEST_DOC), 99)
	elif call.beat == "click":
		_bubble("", "*click*", Vector2(_x, LOWEST_DOC), 99)
	elif call.lines.has(call.beat):
		var line: Array = call.lines[call.beat]
		var at := Vector2(_x, LOWEST_DOC)
		if line[0] == "ROOKIE":
			at = _run.arena.hero.position + Vector2(0, OVER_HIS_HEAD)
		_bubble(line[0], line[1], at, int(call.beat_tick * LETTERS_PER_TICK))


## An old wall phone. Off the hook, the Doc's voice comes out of it.
func _draw_phone(at: Vector2, talks: bool) -> void:
	draw_rect(Rect2(at + Vector2(-6, 0), Vector2(12, 16)), INK)
	draw_rect(Rect2(at + Vector2(-5, 1), Vector2(10, 14)), RED)
	draw_rect(Rect2(at + Vector2(-5, 1), Vector2(10, 1)), RED.lightened(0.35))
	draw_rect(Rect2(at + Vector2(-2, 7), Vector2(5, 5)), PAPER.darkened(0.15))
	draw_rect(Rect2(at + Vector2(0, 9), Vector2(1, 1)), INK)
	var receiver := at + Vector2(-7, 2 if not talks else -1)
	draw_rect(Rect2(receiver, Vector2(14, 4)), INK)
	draw_rect(Rect2(receiver + Vector2(1, 1), Vector2(12, 2)), RED.darkened(0.3))
	if talks and _tick / 8 % 2 == 0:
		for side: int in [-1, 1]:
			draw_rect(Rect2(at + Vector2(side * 10, 0), Vector2(1, 4)), PAPER)


func _draw_skip(share: float) -> void:
	var words := "hold to skip"
	var wide := KeyIcons.width_of("J", 7.0)
	var right := _run.view_left() + StreetRun.VIEW - 6.0
	var left := right - wide - 3.0 - KeyIcons.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x
	KeyIcons.draw_key(self, "J", Vector2(left, SKIP_Y), 7.0)
	draw_string(KeyIcons.bold, Vector2(left + wide + 3.0, SKIP_Y + 5.5), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, KeyIcons.QUIET)
	draw_rect(Rect2(left, SKIP_Y + 8.0, (right - left) * share, 1), MenuScreen.GOLD)


func _left_edge(x: float) -> float:
	var left := _run.view_left()
	return clampf(x - WIDE / 2.0, left + MARGIN, left + StreetRun.VIEW - MARGIN - WIDE)


## `tip` is the point of its tail. Nobody's name means a noise.
func _bubble(who: String, text: String, tip: Vector2, shown: int) -> void:
	var font := KeyIcons.bold
	var lines := _broken(text, font)
	var box := Rect2(_left_edge(tip.x), 0, WIDE, lines.size() * LINE + 2 * EDGE - 2.0)
	if who == "":
		box.size.x = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x + 2 * EDGE
		box.position.x = tip.x - box.size.x / 2.0
	else:
		box.size.y += LINE
	box.position.y = tip.y - 6.0 - box.size.y
	draw_rect(box.grow(1), INK)
	draw_rect(box.grow_individual(2, -1, 2, -1), INK)
	draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 2), Vector2(tip.x - 6, box.end.y), Vector2(tip.x + 6, box.end.y)]), INK)
	draw_rect(box, PAPER)
	draw_rect(box.grow_individual(1, -1, 1, -1), PAPER)
	draw_colored_polygon(PackedVector2Array([tip, Vector2(tip.x - 4, box.end.y - 0.5), Vector2(tip.x + 4, box.end.y - 0.5)]), PAPER)
	var at := box.position + Vector2(EDGE, EDGE + 6.0)
	if who != "":
		draw_string(font, at, who, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, NAMES[who])
		if _run.phone_call.beat_tick > StreetScene.READ_TICKS:
			KeyIcons.draw_key(self, "J", Vector2(box.end.x - KeyIcons.width_of("J", 8.0) - 4.0, box.position.y + 4.0), 8.0)
		at.y += LINE
	for line in lines:
		draw_string(font, at, line.left(shown), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, INK)
		shown = maxi(shown - line.length(), 0)
		at.y += LINE


static func _broken(text: String, font: Font) -> Array[String]:
	var lines: Array[String] = [""]
	for word in text.split(" "):
		var longer := word if lines[-1] == "" else lines[-1] + " " + word
		if font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x > WIDE - 2 * EDGE:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines
