class_name GateThoughtView
extends Node2D
## What he says at the closed gate, in a bubble over his head.

var _run: StreetRun


func _init(run: StreetRun) -> void:
	_run = run
	z_index = 4
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func tick() -> void:
	queue_redraw()


func _draw() -> void:
	var thought := _run.thought
	if thought == null:
		return
	TextBubble.draw_skip(self, thought.skip.share(), _run.view_left())
	if thought.lines.has(thought.beat):
		TextBubble.draw_line_of(self, thought, _run.arena.hero.position + Vector2(0, TextBubble.OVER_HIS_HEAD), _run.view_left())
