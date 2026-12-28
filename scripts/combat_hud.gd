class_name CombatHud
extends CanvasLayer
## Health bar, combo counter, move names, move list, banners and the end screen.

const HEALTH_SIZE := Vector2(80, 6)
const COMBO_LINGER := 50
const MOVE_LINGER := 50
const BANNER_LINGER := 80
const FINISHER_LINGER := 60
const MOVE_COLOR := Color(0.75, 0.85, 1.0)
const WARNING_COLOR := Color(1.0, 0.55, 0.3)
const SHRUGGED_OFF := "Shrugged off! Mix it up"
const HELP := """S punch   D kick   Space jump   Down crouch
S S S / S S D / S S Down+S  chains. Mix them up:
zombies shrug off the same attack again and again
End a chain with a special below: FINISHER, 2x-3x damage
Down, Down-Fwd, Fwd + S  shove    + D  flying kick
Down, Down-Back, Back + D  spinning sweep
Fwd, Down, Down-Fwd + S  uppercut, then Space, S
E pick up axe   T throw it   S+D together: axe slam
With the axe: jump, then Down+D  falling chop
Jump, then S or D  drop kick: kills, but leaves you down
Axe dripping? Its next hit sticks: kick (D) to free it
Grabbed? Mash any button to break free
Gamepad: X punch  Y kick  A jump  B pick up  RB throw
Tab or Back hides this"""

var _combo := _label(Vector2(8, 16), 14, Color(1.0, 0.84, 0.35))
var _damage := _label(Vector2(8, 34), 7, Color.WHITE)
var _warning := _label(Vector2(8, 54), 7, WARNING_COLOR)
var _move := _label(Vector2(8, 44), 7, MOVE_COLOR)
var _help := _label(Vector2(140, 4), 6, Color(0.85, 0.87, 0.95))
var _banner := _centered(56, 16)
var _finisher := _centered(26, 18)
var _finisher_left := 0
var _dim := ColorRect.new()
var _title := _centered(52, 22)
var _stats := _centered(86, 8)
var _prompt := _centered(106, 8)
var _banner_left := 0
var _banner_stays := false
var _health := ColorRect.new()
var _combo_left := 0
var _move_left := 0
var _warning_left := 0


func _init(show_help := true) -> void:
	_health.color = Color(0.84, 0.19, 0.19)
	var back := ColorRect.new()
	back.color = Color(0.04, 0.03, 0.08)
	back.position = Vector2(8, 6)
	back.size = HEALTH_SIZE + Vector2(4, 4)
	add_child(back)
	_health.position = Vector2(10, 8)
	_health.size = HEALTH_SIZE
	add_child(_health)
	_help.visible = show_help
	var panel := ColorRect.new()
	panel.color = Color(0.03, 0.02, 0.07, 0.72)
	panel.show_behind_parent = true
	panel.position = Vector2(-5, -2)
	panel.size = Vector2(182, 130)
	_help.add_child(panel)
	_finisher.add_theme_color_override("font_color", Color(1.0, 0.84, 0.35))
	_dim.color = Color(0.02, 0.02, 0.06, 0.72)
	_dim.size = Vector2(320, 180)
	_dim.visible = false
	add_child(_dim)
	move_child(_dim, 0)
	_help.text = HELP


func show_combo(hits: int, damage: int) -> void:
	_combo.text = "%d %s" % [hits, "HIT" if hits == 1 else "HITS"]
	_damage.text = "%d damage" % damage
	_combo_left = COMBO_LINGER


func show_health(health: int) -> void:
	_health.size.x = HEALTH_SIZE.x * health / Hero.MAX_HEALTH


## A big line in the middle. It fades after a moment, or stays until the next one.
func show_banner(text: String, stays: bool) -> void:
	_banner.text = text
	_banner_left = BANNER_LINGER
	_banner_stays = stays


func show_end(title: String, stats: String, prompt: String) -> void:
	_banner.text = ""
	_finisher.text = ""
	_dim.visible = true
	_title.text = title
	_stats.text = stats
	_prompt.text = prompt


func show_move(move: Move) -> void:
	if move.finishes != "":
		_finisher.text = move.title.to_upper() + "!"
		_finisher_left = FINISHER_LINGER
	_move.text = move.title
	_move_left = MOVE_LINGER


func show_shrugged_off() -> void:
	_warning.text = SHRUGGED_OFF
	_warning_left = MOVE_LINGER


func hide_help() -> void:
	_help.visible = false


func toggle_help() -> void:
	_help.visible = not _help.visible


func tick(combo_running: bool) -> void:
	if not combo_running:
		_combo_left = maxi(_combo_left - 1, 0)
	_move_left = maxi(_move_left - 1, 0)
	_warning_left = maxi(_warning_left - 1, 0)
	_banner_left -= 1
	_finisher_left = maxi(_finisher_left - 1, 0)
	_finisher.visible = _finisher_left > 0 and not _help.visible
	_banner.visible = _banner_left > 0 or (_banner_stays and _banner_left / 20 % 2 == 0)
	_combo.visible = _combo_left > 0
	_damage.visible = _combo_left > 0
	_move.visible = _move_left > 0
	_warning.visible = _warning_left > 0


func _centered(y: float, font_size: int) -> Label:
	var label := _label(Vector2(0, y), font_size, Color.WHITE)
	label.size.x = 320
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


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
