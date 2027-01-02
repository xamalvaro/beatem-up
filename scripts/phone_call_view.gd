class_name PhoneCallView
extends Node2D
## The phone on the wall of the ring, and what is said in the call after the
## rival falls, in text bubbles.

const PHONE_Y := -78.0
const LOWEST_DOC := -85.0
const PAPER := TextBubble.PAPER
const INK := TextBubble.INK
const RED := Color("c8343c")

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
	var left := _run.view_left()
	TextBubble.draw_skip(self, call.skip.share(), left)
	var tip := Vector2(_x, LOWEST_DOC)
	if rings:
		TextBubble.draw(self, "", "RING! RING!", tip, left)
	elif call.beat == "click":
		TextBubble.draw(self, "", "*click*", tip, left)
	elif call.lines.has(call.beat):
		if call.lines[call.beat][0] == "ROOKIE":
			tip = _run.arena.hero.position + Vector2(0, TextBubble.OVER_HIS_HEAD)
		TextBubble.draw_line_of(self, call, tip, left)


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
