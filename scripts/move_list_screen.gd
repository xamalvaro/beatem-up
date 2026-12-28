class_name MoveListScreen
extends CanvasLayer
## The move list: four pages of moves, each played by the hero next to its keys.

const PAGES: Array[String] = ["MOVES", "COMBOS", "WITH THE AXE", "WITH A GUN"]
const HINTS: Array[String] = [
	"Hold down to crouch. Grabbed? Mash any button to break free.",
	"Zombies shrug off repeats and loose hits. Do chains and specials.",
	"It breaks after 10 hits. Dripping blood? The next hit sticks: kick.",
	"He carries one weapon at a time. Shots alone won't save you: mix them into combos."]
const AXE_PAGE := 2
const LAST_PAGE := 3
const POWER: Array[Array] = [["2 hits", 0.66, "x2"], ["3 hits", 0.83, "x2.5"], ["4 hits", 1.0, "x3"]]
const GOLD := Color("ffd65a")
const TEXT := Color("eef0ff")
const SOFT := Color("b9bee0")
const TAB_COLOR := Color("d63030")
const CARD := Color("171732b0")
const CARD_EDGE := Color("2c2d55")
const GOLD_CARD := Color("2b2133c0")
const GOLD_EDGE := Color("e0a92e")
## Skips most of the first rest, so something moves right away.
const FIRST_TICK := (MoveLoop.REST_TICKS - 6) * MoveLoop.SLOWDOWN
const KEY := 36.0
const LEFT := 40.0
const WIDE := 1200.0
const TOP := 128.0
const GAP := 14.0
## Swinging an axe takes more room than a punch.
const AXE_ROOM := 152.0

var page := 0
var _canvas := Node2D.new()
var _tick := FIRST_TICK
## Only for the pictures.
var _gun := Gun.handgun()


func _init() -> void:
	layer = 5
	# Laid out on a 1280x720 page.
	_canvas.scale = Vector2(0.25, 0.25)
	_canvas.draw.connect(_draw_page)
	add_child(_canvas)


func open() -> void:
	visible = true
	_tick = FIRST_TICK
	_canvas.queue_redraw()


func turn_page(by: int) -> void:
	if by != 0:
		page = clampi(page + by, 0, LAST_PAGE)
		_tick = FIRST_TICK


func tick() -> void:
	_tick += 1
	_canvas.queue_redraw()


func _draw_page() -> void:
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.027, 0.024, 0.078, 0.9))
	_draw_header()
	_write(HINTS[page], Vector2(LEFT, 106), 18, SOFT, ThemeDB.fallback_font)
	match page:
		0:
			_draw_grid(MoveList.MOVES, Rect2(LEFT, TOP, WIDE, 111), 3)
			_draw_parry(Rect2(LEFT, TOP + 3 * (111 + GAP), WIDE, 111))
		1:
			_draw_combos()
		2:
			_draw_axe()
		3:
			_draw_guns()
	_draw_footer()


func _draw_header() -> void:
	var x := LEFT
	for i in PAGES.size():
		var wide := KeyIcons.bold.get_string_size(PAGES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 40.0
		if i == page:
			_canvas.draw_rect(Rect2(x, 26, wide, 42), TAB_COLOR)
		_write(PAGES[i], Vector2(x + 20, 56), 24, Color.WHITE if i == page else KeyIcons.QUIET)
		x += wide + 8.0
	KeyIcons.draw_row(_canvas, ["l", "r"], Vector2(x + 12, 30), 32)
	_write("Play", Vector2(1184, 54), 22, SOFT)
	KeyIcons.draw_key(_canvas, "J", Vector2(1176 - 34 * (1.0 if KeyIcons.for_gamepad else 1.9), 29), 34)


func _draw_footer() -> void:
	KeyIcons.draw_key(_canvas, "r", Vector2(LEFT, 652), 34)
	_write("the way he faces", Vector2(LEFT + 46, 676), 18, SOFT)
	var x := 292.0
	if KeyIcons.for_gamepad:
		x = 1040.0
	else:
		_write("Gamepad", Vector2(x, 676), 18, SOFT)
		x += 96.0
		for key: String in ["S", "D", "J", "A", "E", "T", "F"]:
			x += KeyIcons.draw_key(_canvas, key, Vector2(x, 652), 34) + 5.0
			_write(KeyIcons.name_of(key, true), Vector2(x, 676), 18, TEXT)
			x += 26.0 + 10.0 * KeyIcons.name_of(key, true).length()
	x = maxf(x, 1052.0) if KeyIcons.for_gamepad else x + 14.0
	x += KeyIcons.draw_key(_canvas, "TAB", Vector2(x, 652), 34) + 8.0
	_write("open / close", Vector2(x, 676), 18, SOFT)


func _draw_parry(card: Rect2) -> void:
	_box(card, false)
	var works: Array[Cel] = HeroMoves.parry + HeroMoves.parried
	_draw_cel(MoveLoop.play(works, _tick, HeroMoves.idle[0]), card.position + Vector2(65, 101), false, 2.5)
	_write(MoveList.PARRY.title, card.position + Vector2(130, 44), 22, TEXT)
	KeyIcons.draw_row(_canvas, MoveList.PARRY.keys, card.position + Vector2(130, 58), KEY)
	for i in MoveList.PARRY_NOTES.size():
		_write(MoveList.PARRY_NOTES[i], card.position + Vector2(260, 48 + i * 32), 18, SOFT, ThemeDB.fallback_font)


func _draw_combos() -> void:
	var start := Rect2(LEFT, TOP, 270, 484)
	_box(start, false)
	_step("1", "Land two hits", start.position + Vector2(16, 16))
	_draw_hero("jab", Vector2(110, 330), false)
	_draw_hero("cross", Vector2(220, 330), false)
	KeyIcons.draw_row(_canvas, MoveList.TWO_HITS, Vector2(120, 352), KEY)
	for i in POWER.size():
		var y := 474.0 + i * 32.0
		_write(POWER[i][0], Vector2(58, y), 17, TEXT)
		_canvas.draw_rect(Rect2(124, y - 14, 118.0 * POWER[i][1], 14), GOLD)
		_write(POWER[i][2], Vector2(252, y), 17, GOLD)
	_write("More hits,", Vector2(58, 574), 17, SOFT, ThemeDB.fallback_font)
	_write("stronger finisher", Vector2(58, 596), 17, SOFT, ThemeDB.fallback_font)
	_step("2", "Pick a finisher", Vector2(340, TOP))
	_draw_grid(MoveList.FINISHERS, Rect2(340, 172, 900, 140), 2, true)
	_write("or a quick ending", Vector2(340, 494), 20, SOFT)
	_draw_grid(MoveList.QUICK_ENDINGS, Rect2(340, 508, 900, 104), 3)


func _draw_axe() -> void:
	_draw_grid(MoveList.AXE_MOVES, Rect2(LEFT, TOP, WIDE, 140), 3)
	var pick_up := Rect2(LEFT + 2.0 * (WIDE + GAP) / 3.0, TOP + 154, (WIDE - 2.0 * GAP) / 3.0, 140)
	_box(pick_up, false)
	_canvas.draw_texture_rect_region(BackAxe.PARTS, Rect2(pick_up.position + Vector2(18, 24), Vector2(108, 108)), Rect2(36, 0, 36, 36))
	_write("Pick up the axe", pick_up.position + Vector2(AXE_ROOM, 56), 22, TEXT)
	KeyIcons.draw_key(_canvas, "E", pick_up.position + Vector2(AXE_ROOM, 70), KEY)
	_write("Finishers: land two hits first", Vector2(LEFT, 452), 20, SOFT)
	_draw_grid(MoveList.AXE_FINISHERS, Rect2(LEFT, 468, WIDE, 144), 2, true)


func _draw_guns() -> void:
	var size := Vector2((WIDE - 2.0 * GAP) / 3.0, 140)
	for i in MoveList.GUN_CARDS.size():
		var entry := MoveList.GUN_CARDS[i]
		var card := Rect2(Vector2(LEFT, TOP) + Vector2(i % 3, i / 3) * (size + Vector2(GAP, GAP)), size)
		_box(card, false)
		_draw_gun_picture(entry.shows, card.position + Vector2(AXE_ROOM / 2.0, size.y - 10.0))
		var at := card.position + Vector2(AXE_ROOM, 20)
		_write(entry.title, at + Vector2(0, 20), 22, TEXT)
		KeyIcons.draw_row(_canvas, entry.keys, at + Vector2(0, 34), KEY)
		_write(entry.note, at + Vector2(0, 97 if entry.keys else 56), 17, SOFT, ThemeDB.fallback_font)
	for i in MoveList.GUN_NOTES.size():
		var note := MoveList.GUN_NOTES[i]
		var box := Rect2(LEFT + i * (WIDE + GAP) / 2.0, 446, (WIDE - GAP) / 2.0, 166)
		_box(box, true)
		_draw_picture(GunPickup.SHEET, Rect2(i * 32, 0, 32, 16), box.position + Vector2(24, 20), 3.0)
		_write(note[0], box.position + Vector2(130, 46), 22, GOLD)
		_write(note[1], box.position + Vector2(24, 92), 18, SOFT, ThemeDB.fallback_font)
		var wide := KeyIcons.draw_row(_canvas, note[2], box.position + Vector2(24, 110), KEY)
		_write(note[3], box.position + Vector2(36 + wide, 135), 18, SOFT, ThemeDB.fallback_font)


func _draw_gun_picture(what: String, feet: Vector2) -> void:
	match what:
		"pickup":
			_draw_picture(GunPickup.SHEET, Rect2(0, 0, 32, 16), feet + Vector2(-48, -70), 3.0)
		"bullets":
			_draw_picture(BulletPickup.SHEET, Rect2(0, 0, 32, 16), feet + Vector2(-42, -80), 3.0)
		"club":
			_draw_hero("gun_whip", feet, false)
		"turn":
			var turn := absi(_tick / 10 % (2 * _gun.HIGHEST) - _gun.HIGHEST)
			_draw_aiming(turn, feet)
		_:
			_draw_aiming(0, feet)
			if what == "shoot" and _tick / 6 % 8 == 0:
				_draw_picture(GunEffects.FLASH, Rect2(0, 0, 16, 16), feet + Vector2(_gun.muzzle_at(0, 1) + Vector2(0, -9)) * 3.0, 3.0)


func _draw_aiming(step: int, feet: Vector2) -> void:
	_draw_cel(HeroMoves.aim(step), feet, false, 3.0)
	_draw_cel(_gun.drawing(step), feet, false, 3.0)


func _draw_picture(sheet: Texture2D, part: Rect2, at: Vector2, zoom: float) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(at, part.size * zoom), part)


## `area` is as wide as the grid and as high as one row.
func _draw_grid(entries: Array[Dictionary], area: Rect2, columns: int, gold := false) -> void:
	var size := Vector2((area.size.x - GAP * (columns - 1)) / columns, area.size.y)
	for i in entries.size():
		var at := area.position + Vector2(i % columns, i / columns) * (size + Vector2(GAP, GAP))
		_draw_card(entries[i], Rect2(at, size), gold)


func _draw_card(entry: Dictionary, card: Rect2, gold: bool) -> void:
	var with_axe := page == AXE_PAGE
	_box(card, gold)
	var hero_room := 130.0
	if with_axe:
		hero_room = 176.0 if gold else AXE_ROOM
	var feet := card.position + Vector2(hero_room / 2.0, card.size.y - 10.0)
	_draw_hero(entry.move, feet, with_axe, 3.0 if card.size.y > 120.0 else 2.5)
	var has_note := entry.has("note")
	var at := card.position + Vector2(hero_room, card.size.y / 2.0 - (50.0 if has_note else 38.0))
	_write(HeroMoves.named(entry.move).title, at + Vector2(0, 20), 22, GOLD if gold else TEXT)
	var keys: Array = entry.keys
	if entry.get("chain", false) and with_axe:
		keys = MoveList.TWO_HITS + [">"] + keys
	KeyIcons.draw_row(_canvas, keys, at + Vector2(0, 34), KEY)
	if has_note:
		_write(entry.note, at + Vector2(0, 97), 17, SOFT, ThemeDB.fallback_font)


func _draw_hero(move_id: String, feet: Vector2, with_axe: bool, zoom := 3.0) -> void:
	_draw_cel(MoveLoop.cel_at(HeroMoves.named(move_id), _tick, with_axe), feet, with_axe, zoom)


func _draw_cel(cel: Cel, feet: Vector2, with_axe: bool, zoom: float) -> void:
	_canvas.draw_set_transform(feet, 0.0, Vector2(-zoom if cel.mirrored else zoom, zoom))
	for part: Cel in [cel, cel.overlay]:
		if part:
			var size := Vector2(part.size, part.size)
			var sheet: Texture2D = HeroMoves.STRAPPED.get(part.sheet, part.sheet) if with_axe else part.sheet
			_canvas.draw_texture_rect_region(sheet, Rect2(Vector2(-part.middle, -part.size), size), Rect2(Vector2(part.column, part.row) * part.size, size))
	_canvas.draw_set_transform(Vector2.ZERO)


func _box(box: Rect2, gold: bool) -> void:
	_canvas.draw_rect(box, GOLD_CARD if gold else CARD)
	_canvas.draw_rect(box, GOLD_EDGE if gold else CARD_EDGE, false, 2.0)


func _step(number: String, title: String, at: Vector2) -> void:
	_canvas.draw_rect(Rect2(at, Vector2(34, 34)), GOLD)
	_write(number, at + Vector2(10, 25), 22, KeyIcons.INK)
	_write(title, at + Vector2(46, 26), 24, TEXT)


func _write(text: String, at: Vector2, size: int, color: Color, font: Font = KeyIcons.bold) -> void:
	_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
