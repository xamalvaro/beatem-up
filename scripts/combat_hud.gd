class_name CombatHud
extends CanvasLayer
## Health bar, combo counter, move names, inputs, banners and the end screen.

const HEALTH_SIZE := Vector2(80, 6)
const COMBO_LINGER := 50
const MOVE_LINGER := 50
const WARNING_LINGER := 80
const BANNER_LINGER := 80
const FINISHER_LINGER := 60
const BULLET_ROOM := 11.0
const KO_ROOM := 13.0
const MOVE_COLOR := Color(0.75, 0.85, 1.0)
const WARNING_COLOR := Color(1.0, 0.55, 0.3)
const SHRUGGED_OFF := "Shrugged off! Mix it up"
const USED_TO_HIM := "Too many loose hits! Do a combo"
const BOUNCED_OFF := "It bounced off! Parry him first"
const BLOCKED := "His guard is up! Go low or behind"
const SLIPPED := "He saw it coming! Parry the counter"
const SWATTED := "He knows that one! Parry the counter"
const NOT_OPEN := "Wait until his fist is stuck in the ground"
## Above Daniel, in the middle.
const SPIKES_Y := 54.0
const SPIKES := "Spikes! Parry them, jumping won't help"
const AXE_BROKE := "The axe broke!"
const GLOVES_TORE := "The gloves tore!"

var _combo := _label(Vector2(8, 20), 14, Color(1.0, 0.84, 0.35))
var _damage := _label(Vector2(8, 64), 7, Color.WHITE)
var _warning := _label(Vector2(8, 84), 7, WARNING_COLOR)
var _move := _label(Vector2(8, 74), 7, MOVE_COLOR)
## The lines below the health bar, and how far down each one sits.
var _lines: Dictionary[Label, float] = {_combo: 20.0, _damage: 64.0, _move: 74.0, _warning: 84.0}
var _inputs := InputDisplay.new()
var _axe := AxeMeter.new()
var _gloves := GloveMeter.new()
var _ko := KoMeter.new()
var _bullets := BulletMeter.new()
var _boss := BossMeter.new()
var _rival := RivalMeter.new()
var _pot: PotMeter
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
var _spikes := _plate(SPIKES, SPIKES_Y)
var _spikes_left := 0


func _init() -> void:
	_health.color = Color(0.84, 0.19, 0.19)
	var back := ColorRect.new()
	back.color = Color(0.04, 0.03, 0.08)
	back.position = Vector2(8, 6)
	back.size = HEALTH_SIZE + Vector2(4, 4)
	add_child(back)
	_health.position = Vector2(10, 8)
	_health.size = HEALTH_SIZE
	add_child(_health)
	_axe.position = Vector2(10, 18)
	add_child(_axe)
	_gloves.position = Vector2(9, 142)
	add_child(_gloves)
	_ko.position = Vector2(8, 18)
	add_child(_ko)
	_bullets.position = Vector2(8, 17)
	add_child(_bullets)
	_boss.position = Vector2(36, 149)
	add_child(_boss)
	_rival.position = Vector2(36, 149)
	add_child(_rival)
	_inputs.position = Vector2(102, 6)
	add_child(_inputs)
	_finisher.add_theme_color_override("font_color", Color(1.0, 0.84, 0.35))
	_dim.color = Color(0.02, 0.02, 0.06, 0.72)
	_dim.size = Vector2(320, 180)
	_dim.visible = false
	add_child(_dim)
	move_child(_dim, 0)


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


func hide_end() -> void:
	_dim.visible = false
	for label: Label in [_title, _stats, _prompt]:
		label.text = ""


func show_move(move: Move) -> void:
	if move.finishes != "":
		show_big(move.title.to_upper() + "!")
	_move.text = move.title
	_move_left = MOVE_LINGER


func show_big(text: String) -> void:
	_finisher.text = text
	_finisher_left = FINISHER_LINGER


func show_shrugged_off(loose: bool) -> void:
	_warn(USED_TO_HIM if loose else SHRUGGED_OFF)


func show_bounced_off() -> void:
	_warn(BOUNCED_OFF)


func show_boss(chief: Chief) -> void:
	_boss.follow(chief)


func show_rival(rival: Rival) -> void:
	_rival.follow(rival)


func show_blocked() -> void:
	_warn(BLOCKED)


func show_swatted() -> void:
	_warn(SWATTED)


func show_not_open() -> void:
	_warn(NOT_OPEN)


func show_spikes() -> void:
	_spikes_left = WARNING_LINGER
	_spikes.position.x = (320.0 - _spikes.get_minimum_size().x) / 2.0


func show_slipped() -> void:
	_warn(SLIPPED)


func show_pot(pot: ComboPot) -> void:
	_pot = PotMeter.new(pot)
	add_child(_pot)
	move_child(_pot, 1)


func show_axe(hits_left: int) -> void:
	_axe.show_hits(hits_left)


func show_gloves(uses_left: int) -> void:
	_gloves.show_uses(uses_left)


func show_gloves_tore() -> void:
	_warn(GLOVES_TORE)


func show_bullets(gun: Gun) -> void:
	_bullets.show_gun(gun)
	# The bullets take the place right under the health bar.
	_make_room(BULLET_ROOM if gun else 0.0)


## The KO Meter takes that place too. He never has both.
func show_ko(share: float) -> void:
	_ko.show_share(share)
	_make_room(KO_ROOM)


func hide_ko() -> void:
	_ko.visible = false


func _make_room(room: float) -> void:
	for label: Label in _lines:
		label.position.y = _lines[label] + room
	if _pot:
		_pot.position.y = room


func show_spare_bullets(count: int) -> void:
	_bullets.show_spare(count)


func show_axe_broke() -> void:
	_warn(AXE_BROKE)


func _warn(text: String) -> void:
	_warning.text = text
	_warning_left = WARNING_LINGER


func show_input(frame: InputFrame) -> void:
	_inputs.record(frame)


func tick(combo_running: bool) -> void:
	if not combo_running:
		_combo_left = maxi(_combo_left - 1, 0)
	_move_left = maxi(_move_left - 1, 0)
	_warning_left = maxi(_warning_left - 1, 0)
	_spikes_left = maxi(_spikes_left - 1, 0)
	_spikes.visible = _spikes_left > 0
	_banner_left -= 1
	_boss.tick()
	_rival.tick()
	_ko.tick()
	_pot.tick()
	_finisher_left = maxi(_finisher_left - 1, 0)
	_finisher.visible = _finisher_left > 0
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


## Text on a dark plate, readable over the orange bricks.
func _plate(text: String, y: float) -> Label:
	var label := _label(Vector2(0, y), 7, Color(1.0, 0.86, 0.5))
	label.text = text
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.03, 0.03, 0.07, 0.85)
	back.set_content_margin_all(3)
	label.add_theme_stylebox_override("normal", back)
	label.visible = false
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
