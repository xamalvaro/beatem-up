class_name TitleScreen
extends Node2D
## The start screen: the night street drifting by, the name of the game, and
## the hero waiting next to a burning dumpster.

signal started

const TITLE: Texture2D = preload("res://assets/story/title.png")
const GROUND_Y := 142.0
const PAN_SPEED := 0.16
const NAMES: Array[String] = ["Start", "Moves"]
const DUMPSTER_AT := 52.0
const HERO_AT := 268.0

var _backdrop := StreetBackdrop.new()
var _front := Node2D.new()
var _menu_layer := CanvasLayer.new()
var _menu := Node2D.new()
var _list := ChoiceList.new(NAMES, Vector2(640, 480))
var _moves := MoveListScreen.new()
var _clicked := -1
var _tick := 0


func _ready() -> void:
	_backdrop.blocks = 2
	add_child(_backdrop)
	_front.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_front.draw.connect(_draw_front)
	add_child(_front)
	_menu.scale = Vector2(0.25, 0.25)
	_menu.draw.connect(_draw_menu)
	_menu_layer.add_child(_menu)
	add_child(_menu_layer)
	_moves.visible = false
	add_child(_moves)


func _input(event: InputEvent) -> void:
	KeyIcons.notice(event)
	if event is InputEventMouse and not _moves.visible:
		_clicked = maxi(_clicked, _list.mouse(event))


func _physics_process(_delta: float) -> void:
	_tick += 1
	# There and back along the first block, slowly.
	var left := pingpong(_tick * PAN_SPEED, StreetRun.BLOCK - StreetRun.VIEW)
	_backdrop.position.x = -left
	_backdrop.tick(left)
	_front.queue_redraw()
	_menu.queue_redraw()
	if _moves.visible:
		_clicked = -1
		if _moves.read_buttons():
			_moves.visible = false
		return
	var picked := maxi(_list.tick(), _clicked)
	_clicked = -1
	if picked == 0:
		started.emit()
	elif picked == 1:
		_moves.open()


func _draw_front() -> void:
	# Darker below and behind the words, so they are easy to read.
	for i in 12:
		_front.draw_rect(Rect2(0, i * 9, 320, 9), Color(0.03, 0.02, 0.08, 0.62 * (1.0 - i / 12.0)))
	_front.draw_rect(Rect2(0, 0, 320, 180), Color(0.03, 0.02, 0.08, 0.22))
	var bob := sin(_tick * 0.035) * 1.5
	_front.draw_texture(TITLE, Vector2(160 - TITLE.get_width() / 2.0, 10 + bob).round())
	StoryArt.dumpster(_front, Vector2(DUMPSTER_AT, GROUND_Y), _tick)
	StoryArt.cel(_front, Cel.at(HeroMoves.idle, _tick, true), Vector2(HERO_AT, GROUND_Y), -1)


func _draw_menu() -> void:
	_list.draw(_menu)
	var x := 486.0
	x += KeyIcons.draw_row(_menu, ["u", "d"], Vector2(x, 628), 30.0) + 6.0
	_menu.draw_string(KeyIcons.bold, Vector2(x, 650), "choose", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, MenuScreen.SOFT)
	x += 96.0
	x += KeyIcons.draw_key(_menu, "J", Vector2(x, 628), 30.0) + 10.0
	_menu.draw_string(KeyIcons.bold, Vector2(x, 650), "select", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, MenuScreen.SOFT)
