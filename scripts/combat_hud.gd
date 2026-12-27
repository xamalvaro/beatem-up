class_name CombatHud
extends CanvasLayer
## Combo counter, the name of the last move, and the move list.

const COMBO_LINGER := 50
const MOVE_LINGER := 50
const HELP := """S punch   D kick   Space jump   Down crouch
S S S / S S D / S S Down+S  chains
Down, Down-Fwd, Fwd + S  shove    + D  flying kick
Down, Down-Back, Back + D  spinning sweep
Fwd, Down, Down-Fwd + S  uppercut, then Space, S
Gamepad: X punch  Y kick  A jump      Tab hides this"""

var _combo := _label(Vector2(8, 8), 14, Color(1.0, 0.84, 0.35))
var _damage := _label(Vector2(8, 26), 7, Color.WHITE)
var _move := _label(Vector2(8, 36), 7, Color(0.75, 0.85, 1.0))
var _help := _label(Vector2(140, 4), 6, Color(0.85, 0.87, 0.95))
var _combo_left := 0
var _move_left := 0


func _init() -> void:
	_help.text = HELP


func show_combo(hits: int, damage: int) -> void:
	_combo.text = "%d %s" % [hits, "HIT" if hits == 1 else "HITS"]
	_damage.text = "%d damage" % damage
	_combo_left = COMBO_LINGER


func show_move(move: Move) -> void:
	_move.text = move.title
	_move_left = MOVE_LINGER


func toggle_help() -> void:
	_help.visible = not _help.visible


func tick(combo_running: bool) -> void:
	if not combo_running:
		_combo_left = maxi(_combo_left - 1, 0)
	_move_left = maxi(_move_left - 1, 0)
	_combo.visible = _combo_left > 0
	_damage.visible = _combo_left > 0
	_move.visible = _move_left > 0


func _label(at: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.07))
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_constant_override("line_spacing", 0)
	add_child(label)
	return label
