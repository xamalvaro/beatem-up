class_name TextBubble
extends RefCounted
## A comic bubble with a tail, for scenes that are only a few words.

const WIDE := 196.0
const SIZE := 8
const LINE := 10.0
const EDGE := 6.0
const LETTERS_PER_TICK := 1.1
## Bubbles stay this far inside the screen.
const MARGIN := 8.0
const OVER_HIS_HEAD := -42.0
const SKIP_Y := -140.0
const PAPER := Color("f4f1e4")
const INK := Color(0.05, 0.03, 0.1)
const NAMES: Dictionary[String, Color] = {"THE DOC": Color("1f7a3a"), "ROOKIE": Color("2456a8"), "COACH": Color("a85a1c")}


## What is said in this beat of `scene`, with its tail at `tip`.
static func draw_line_of(canvas: CanvasItem, scene: StreetScene, tip: Vector2, view_left: float) -> void:
	var line: Array = scene.lines[scene.beat]
	draw(canvas, line[0], line[1], tip, view_left, int(scene.beat_tick * LETTERS_PER_TICK), scene.beat_tick > StreetScene.READ_TICKS)


## Nobody's name means a noise, in a bubble just big enough.
static func draw(canvas: CanvasItem, who: String, text: String, tip: Vector2, view_left: float, shown := 999, shows_key := false) -> void:
	var font := KeyIcons.bold
	var lines := _broken(text, font)
	var left := clampf(tip.x - WIDE / 2.0, view_left + MARGIN, view_left + StreetRun.VIEW - MARGIN - WIDE)
	var box := Rect2(left, 0, WIDE, lines.size() * LINE + 2 * EDGE - 2.0)
	if who == "":
		box.size.x = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x + 2 * EDGE
		box.position.x = tip.x - box.size.x / 2.0
	else:
		box.size.y += LINE
	box.position.y = tip.y - 6.0 - box.size.y
	canvas.draw_rect(box.grow(1), INK)
	canvas.draw_rect(box.grow_individual(2, -1, 2, -1), INK)
	canvas.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 2), Vector2(tip.x - 6, box.end.y), Vector2(tip.x + 6, box.end.y)]), INK)
	canvas.draw_rect(box, PAPER)
	canvas.draw_rect(box.grow_individual(1, -1, 1, -1), PAPER)
	canvas.draw_colored_polygon(PackedVector2Array([tip, Vector2(tip.x - 4, box.end.y - 0.5), Vector2(tip.x + 4, box.end.y - 0.5)]), PAPER)
	var at := box.position + Vector2(EDGE, EDGE + 6.0)
	if who != "":
		canvas.draw_string(font, at, who, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, NAMES[who])
		if shows_key:
			KeyIcons.draw_key(canvas, "J", Vector2(box.end.x - KeyIcons.width_of("J", 8.0) - 4.0, box.position.y + 4.0), 8.0)
		at.y += LINE
	for line in lines:
		canvas.draw_string(font, at, line.left(shown), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, INK)
		shown = maxi(shown - line.length(), 0)
		at.y += LINE


static func draw_skip(canvas: CanvasItem, share: float, view_left: float) -> void:
	var words := "hold to skip"
	var wide := KeyIcons.width_of("J", 7.0)
	var right := view_left + StreetRun.VIEW - 6.0
	var left := right - wide - 3.0 - KeyIcons.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x
	KeyIcons.draw_key(canvas, "J", Vector2(left, SKIP_Y), 7.0)
	canvas.draw_string(KeyIcons.bold, Vector2(left + wide + 3.0, SKIP_Y + 5.5), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, KeyIcons.QUIET)
	canvas.draw_rect(Rect2(left, SKIP_Y + 8.0, (right - left) * share, 1), MenuScreen.GOLD)


static func _broken(text: String, font: Font) -> Array[String]:
	var lines: Array[String] = [""]
	for word in text.split(" "):
		var longer := word if lines[-1] == "" else lines[-1] + " " + word
		if font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x > WIDE - 2 * EDGE:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines
