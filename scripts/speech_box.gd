class_name SpeechBox
extends CanvasLayer
## What people say in a scene: dark bars above and below the picture, the
## words typed out below it, and how to go on or skip.

const TOP := 56.0
const BOTTOM := 128.0
const SLIDE := 0.07
const LETTERS_PER_TICK := 1.1
const DARK := Color(0.02, 0.015, 0.05)
const NAME_COLORS: Dictionary[String, Color] = {"ROOKIE": Color("7fb4ff"), "CHIEF": Color("ffd65a"), "THE CHIEF": Color("ff7a4d"), "THE DOC": Color("7be08a"), "DANIEL": Color("b6ff6e")}

var _canvas := Node2D.new()
var _speaker := ""
var _text := ""
var _age := 0
var _skip := 0.0
var _open := 0.0
var _is_open := false


func _init() -> void:
	layer = 3
	visible = false
	_canvas.scale = Vector2(0.25, 0.25)
	_canvas.draw.connect(_draw_box)
	add_child(_canvas)


func open() -> void:
	_is_open = true
	visible = true
	hush()


func close() -> void:
	_is_open = false
	hush()


func say(speaker: String, text: String) -> void:
	_speaker = speaker
	_text = text
	_age = 0


func hush() -> void:
	say("", "")


func tick(skip_share: float) -> void:
	_age += 1
	_skip = skip_share
	_open = move_toward(_open, 1.0 if _is_open else 0.0, SLIDE)
	visible = _is_open or _open > 0.0
	_canvas.queue_redraw()


func _draw_box() -> void:
	var share := ease(_open, 0.4)
	_canvas.draw_rect(Rect2(0, 0, 1280, TOP * share), DARK)
	_canvas.draw_rect(Rect2(0, 720 - BOTTOM * share, 1280, BOTTOM), DARK)
	if not _is_open:
		return
	if _text != "":
		_canvas.draw_string(KeyIcons.bold, Vector2(120, 624), _speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, NAME_COLORS.get(_speaker, Color.WHITE))
		var shown := mini(floori(_age * LETTERS_PER_TICK), _text.length())
		_canvas.draw_multiline_string(ThemeDB.fallback_font, Vector2(120, 660), _typed(shown), HORIZONTAL_ALIGNMENT_LEFT, 1040, 30, 2, MenuScreen.TEXT)
	_draw_skip()


## Breaks the lines as if every letter was there, so words don't jump down while they are typed.
func _typed(shown: int) -> String:
	var words := _text.split(" ")
	var line := ""
	var whole := ""
	for word in words:
		var longer := word if line == "" else line + " " + word
		if ThemeDB.fallback_font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x > 1040.0:
			whole += line + "\n"
			line = word
		else:
			line = longer
	return (whole + line).left(shown)


func _draw_skip() -> void:
	var words := "hold to skip"
	var wide := KeyIcons.width_of("J", 28.0)
	var x := 1240.0 - wide - 10.0 - KeyIcons.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	KeyIcons.draw_key(_canvas, "J", Vector2(x, 12), 28.0)
	_canvas.draw_string(KeyIcons.bold, Vector2(x + wide + 10.0, 33), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, KeyIcons.QUIET)
	_canvas.draw_rect(Rect2(x, 46, (1240.0 - x) * _skip, 4), MenuScreen.GOLD)
