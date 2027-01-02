class_name RoomPrompt
extends Node2D
## Shows which key opens a door or searches the furniture, how far the search
## is, and what he found.

const KEY_SIZE := 9.0
const BAR := Vector2(20, 3)
const DOOR_KEY_Y := -47.0
## Pieces are drawn against the back wall, above the line he walks on.
const PIECE_KEY_Y := -14.0
const NEWS_TICKS := 70
const NEWS_WIDTH := 140.0
const NEWS: Dictionary = {
	Room.Loot.NOTHING: "EMPTY",
	Room.Loot.BULLETS: "BULLETS!",
	Room.Loot.AXE: "AN AXE!",
	Room.Loot.HANDGUN: "A HANDGUN!",
	Room.Loot.BANDAGE: "A BANDAGE!",
	Room.Loot.GLOVES: "BOXING GLOVES!",
}
const PRIZES: Dictionary = {
	SlotMachine.Prize.BULLETS: "BULLETS!",
	SlotMachine.Prize.HANDGUN: "A HANDGUN!",
	SlotMachine.Prize.AXE: "AN AXE!",
	SlotMachine.Prize.RIFLE: "A RIFLE!",
	SlotMachine.Prize.JACKET: "ARMOR!",
	SlotMachine.Prize.RAY: "THE HYDRO RAY!",
}
const PRIZE_NEWS_Y := -44.0
const OFFER: Array[String] = ["ALL YOUR WEAPONS AND ARMOR", "FOR A SLICE OF PIZZA"]
const COACH_OFFER: Array[String] = ["GIVE UP WEAPONS AND ARMOR", "FOR THE COACH'S GLOVES"]
const GOLD := Color(1.0, 0.84, 0.35)
const GRAY := Color(0.72, 0.74, 0.84)
const EDGE := Color(0.05, 0.03, 0.1)

var _run: StreetRun
var _ground: float
var _tick := 0
var _news := ""
var _news_at := Vector2.ZERO
var _news_left := 0


func _init(run: StreetRun, ground: float) -> void:
	_run = run
	_ground = ground
	z_index = 3
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func tell(room: Room, piece: Room.Piece) -> void:
	_news = NEWS[piece.loot]
	_news_at = Vector2(room.left + piece.center(), piece.place.position.y - _ground - 6)
	_news_left = NEWS_TICKS


func tell_prize(prize: SlotMachine.Prize, at: float) -> void:
	_announce(PRIZES[prize], at)


func tell_paid_back(at: float) -> void:
	_announce("YOU HAVE IT ALL: %d BACK" % SlotMachine.COST, at)


func _announce(news: String, at: float) -> void:
	_news = news
	_news_at = Vector2(at, PRIZE_NEWS_Y)
	_news_left = NEWS_TICKS * 2


func tick() -> void:
	_tick += 1
	_news_left = maxi(_news_left - 1, 0)
	queue_redraw()


func _draw() -> void:
	var bob := float(_tick / 12 % 2)
	if _run.door_in_reach():
		_draw_key(KeyIcons.arrow_for(Vector2i.UP), Vector2(_run.arena.hero.position.x, DOOR_KEY_Y - bob))
	var visit := _run.visit
	if visit and visit.can_trade():
		_draw_offer(OFFER, visit.room.left + SwordScene.TRADER_AT - 14.0, bob)
	if visit and visit.can_meet_coach():
		_draw_offer(COACH_OFFER, visit.coach_x(), bob)
	if visit and visit.can_play():
		var at := Vector2(visit.slots_x(), -72.0 - bob)
		_draw_key(KeyIcons.arrow_for(Vector2i.UP), at)
		_write_centered("SLOTS  %d" % SlotMachine.COST, at + Vector2(0, -4), GOLD)
	if visit and visit.piece:
		var at := Vector2(visit.room.left + visit.piece.center(), visit.piece.place.position.y - _ground + PIECE_KEY_Y)
		_draw_key("E", at if visit.progress > 0 else at - Vector2(0, bob))
		if visit.progress > 0:
			var bar := Rect2(at + Vector2(-BAR.x / 2.0, KEY_SIZE + 2), BAR)
			draw_rect(bar.grow(1), EDGE)
			draw_rect(Rect2(bar.position, Vector2(BAR.x * visit.progress / RoomVisit.SEARCH_TICKS, BAR.y)), GOLD)
	if _news_left > 0:
		var rise := Vector2(-NEWS_WIDTH / 2.0, minf(_news_left - NEWS_TICKS, 0.0) / 9.0)
		var color := GRAY if _news == NEWS[Room.Loot.NOTHING] else GOLD
		color.a = minf(_news_left / 20.0, 1.0)
		draw_string_outline(ThemeDB.fallback_font, _news_at + rise, _news, HORIZONTAL_ALIGNMENT_CENTER, NEWS_WIDTH, 8, 3, Color(EDGE, color.a))
		draw_string(ThemeDB.fallback_font, _news_at + rise, _news, HORIZONTAL_ALIGNMENT_CENTER, NEWS_WIDTH, 8, color)


func _write_centered(text: String, at: Vector2, color: Color) -> void:
	draw_string_outline(ThemeDB.fallback_font, at - Vector2(60, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, 3, EDGE)
	draw_string(ThemeDB.fallback_font, at - Vector2(60, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, color)


func _draw_offer(offer: Array[String], x: float, bob: float) -> void:
	# Signs on the wall would hide the words.
	draw_rect(Rect2(x - 70, -94, 140, 24), Color(EDGE, 0.75))
	_draw_key("E", Vector2(x, -58.0 - bob))
	for i in offer.size():
		var at := Vector2(x - 80, -84.0 + i * 10)
		draw_string_outline(ThemeDB.fallback_font, at, offer[i], HORIZONTAL_ALIGNMENT_CENTER, 160, 8, 3, EDGE)
		draw_string(ThemeDB.fallback_font, at, offer[i], HORIZONTAL_ALIGNMENT_CENTER, 160, 8, GOLD)


func _draw_key(key: String, at: Vector2) -> void:
	KeyIcons.draw_key(self, key, at - Vector2(KeyIcons.width_of(key, KEY_SIZE) / 2.0, 0), KEY_SIZE)
