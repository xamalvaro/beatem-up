class_name RivalMeter
extends Node2D
## Daniel's health along the bottom of the screen, and the moves he has learned
## at the top. While he is open the frame lights up.

const SIZE := Vector2(196, 4)
const BAR_AT := Vector2(50, 2)
const BACK := Color(0.04, 0.03, 0.08)
const FILL := Color(0.3, 0.45, 0.9)
const LOST := Color(1.0, 0.93, 0.75)
const READ := Color(0.62, 1.0, 0.4)
const NAME := "DANIEL"
const NAME_SIZE := 8
## Up by the buttons he pressed, where nothing covers it.
const READS_AT := Vector2(74, -119)
const MOST_LISTED := 3
const SHRINK := 0.004
## A move he just learned blinks for this long.
const NEWS_TICKS := 50

var _rival: Rival
var _shown := 1.0
var _moves: Array[String] = []
var _news := 0


func _init() -> void:
	visible = false


func follow(rival: Rival) -> void:
	_rival = rival
	visible = true
	rival.learned.connect(func(moves: Array[String]) -> void:
		if moves.size() > _moves.size():
			_news = NEWS_TICKS
		_moves = moves)


func tick() -> void:
	if not is_instance_valid(_rival):
		visible = false
		return
	_news = maxi(_news - 1, 0)
	_shown = maxf(_shown - SHRINK, _share())
	queue_redraw()


func _share() -> float:
	return float(_rival.health) / _rival.full_health


func _draw() -> void:
	if not is_instance_valid(_rival):
		return
	_write(Vector2(0, 7), NAME, Color.WHITE)
	var bar := Rect2(BAR_AT, SIZE)
	draw_rect(bar.grow(1), MenuScreen.GOLD if _rival.is_open else BACK)
	draw_rect(bar, BACK)
	draw_rect(Rect2(bar.position, Vector2(SIZE.x * _shown, SIZE.y)), LOST)
	draw_rect(Rect2(bar.position, Vector2(SIZE.x * _share(), SIZE.y)), FILL)
	draw_rect(Rect2(bar.position + Vector2(SIZE.x * Rival.SECOND_WIND, 0), Vector2(1, SIZE.y)), BACK)
	if _moves and (_news == 0 or _news / 5 % 2 == 0):
		_write(READS_AT, "HE READS: " + _listed(), READ)


## Only as many as fit beside the points.
func _listed() -> String:
	var more := _moves.size() - MOST_LISTED
	return ", ".join(_moves.slice(-MOST_LISTED)) + (" +%d" % more if more > 0 else "")


func _write(at: Vector2, words: String, color: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, 3, BACK)
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, color)
