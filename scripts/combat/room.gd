class_name Room
extends RefCounted
## A room behind an open door: three pieces of furniture to search, and
## sometimes an ambush. tools/draw_rooms.py paints the pictures.

enum Loot { NOTHING, BULLETS, AXE, HANDGUN, BANDAGE, GLOVES }

## A cupboard, box or machine he can look into.
class Piece:
	## Where its picture changes when it is opened, from the left of the room.
	var place: Rect2
	var loot := Loot.NOTHING
	var is_searched := false

	func _init(p_place: Rect2) -> void:
		place = p_place

	func center() -> float:
		return place.get_center().x

## Rooms lie far beyond the end of the street, side by side.
const FIRST_LEFT := 10000.0
const SPACING := 480.0
## The way out, from the left of the room.
const EXIT := 24.0
## How many of a hundred pieces hold something, and how many rooms are a trap.
const LOOT_CHANCE := 25
const AMBUSH_CHANCE := 33
## The pizza trader is in one of a hundred rooms.
const TRADER_CHANCE := 1
## So is the old boxing coach, in the rooms of the gym.
const COACH_CHANCE := 1
## Where he sits, clear of the furniture and the slot machines.
const COACH_AT: Dictionary[String, float] = {"showers": 182.0, "juice": 214.0, "office": 200.0}
## Where the slot machine stands, from the left of each room, clear of the furniture he can search.
const SLOTS_AT: Dictionary[String, float] = {
	"pizza": 227.0, "hotel": 249.0, "laundry": 240.0, "drugstore": 268.0, "cinema": 95.0, "bar": 249.0, "grocery": 266.0}
## In the gym the same rooms always have one.
const GYM_SLOTS_AT: Dictionary[String, float] = {"juice": 259.0, "office": 239.0}
## The first piece he searches here always holds a bandage. Each of the others
## has one in BANDAGE_CHANCE of a hundred. No other room has bandages.
const HOSPITAL := "drugstore"
const BANDAGE_CHANCE := 5
const BULLETS_SHARE := 60
const AXE_SHARE := 20
## For each room: its door on the street, the top of its open sign, and the
## furniture. In each block, one door per group is open.
const GROUPS: Array = [
	{
		"pizza": [206.0, 69.0, [Rect2(42, 93, 21, 14), Rect2(85, 109, 27, 16), Rect2(278, 85, 26, 42)]],
		"hotel": [338.0, 48.0, [Rect2(44, 103, 23, 18), Rect2(136, 112, 20, 14), Rect2(203, 73, 36, 52)]],
	},
	{
		"laundry": [486.0, 69.0, [Rect2(41, 109, 34, 19), Rect2(127, 103, 21, 22), Rect2(278, 111, 20, 12)]],
		"drugstore": [582.0, 65.0, [Rect2(42, 86, 23, 41), Rect2(161, 112, 20, 14), Rect2(284, 113, 29, 7)]],
	},
	{
		"cinema": [733.0, 50.0, [Rect2(47, 105, 32, 23), Rect2(149, 113, 20, 14), Rect2(276, 86, 24, 41)]],
		"bar": [858.0, 69.0, [Rect2(47, 107, 20, 8), Rect2(122, 106, 30, 25), Rect2(261, 107, 26, 18)]],
		"grocery": [1014.0, 69.0, [Rect2(68, 113, 29, 7), Rect2(219, 83, 24, 41), Rect2(290, 105, 18, 7)]],
	},
]

## The side rooms of the Old Gym, in the same form. All of them are always open.
const GYM: Dictionary = {
	"showers": [314.0, 66.0, [Rect2(74, 83, 23, 43), Rect2(209, 113, 38, 12), Rect2(279, 107, 36, 21)]],
	"juice": [617.0, 66.0, [Rect2(45, 102, 36, 25), Rect2(156, 111, 18, 14), Rect2(272, 79, 33, 46)]],
	"office": [1095.0, 66.0, [Rect2(43, 87, 27, 38), Rect2(120, 112, 18, 14), Rect2(270, 81, 34, 44)]],
}

var id := ""
var door := 0.0
var sign_top := 0.0
var left := 0.0
var pieces: Array[Piece] = []
var has_ambush := false
var has_trader := false
var has_coach := false
## Which of his two scenes plays.
var coach_scene := CoachScene.Kind.TEN_COUNT
var has_slots := false
## The next piece he searches holds a bandage, whatever else was in it.
var owes_bandage := false
## Which of the two scenes his pizza starts.
var trader_scene := SwordScene.Kind.AMULET
## The delivery demon stays, still holding out the bill.
var has_unpaid_demon := false


static func pick_three(luck: RandomNumberGenerator, block: int) -> Array[Room]:
	var rooms: Array[Room] = []
	for group: Dictionary in GROUPS:
		var ids := group.keys()
		var picked: String = ids[luck.randi_range(0, ids.size() - 1)]
		rooms.append(_build(picked, group[picked], block * StreetRun.BLOCK, block * GROUPS.size() + rooms.size(), luck))
	return rooms


static func open_gym(luck: RandomNumberGenerator) -> Array[Room]:
	var rooms: Array[Room] = []
	for name: String in GYM:
		rooms.append(_build(name, GYM[name], 0.0, rooms.size(), luck))
		rooms[-1].has_slots = name in GYM_SLOTS_AT
	return rooms


static func _build(name: String, plan: Array, street: float, place_in_line: int, luck: RandomNumberGenerator) -> Room:
	var room := Room.new()
	room.id = name
	room.door = street + plan[0]
	room.sign_top = plan[1]
	room.left = FIRST_LEFT + SPACING * place_in_line
	for place: Rect2 in plan[2]:
		var piece := Piece.new(place)
		piece.loot = _roll_loot(luck)
		room.pieces.append(piece)
	room.has_ambush = luck.randi_range(1, 100) <= AMBUSH_CHANCE
	return room


## One room of each block has a slot machine, never the one with the trader.
static func place_slots(rooms: Array[Room], luck: RandomNumberGenerator) -> void:
	var free := rooms.filter(func(room: Room) -> bool: return not room.has_trader)
	if free:
		free[luck.randi_range(0, free.size() - 1)].has_slots = true


## The boxing gloves lie in one of the gym's rooms.
static func hide_gloves(rooms: Array[Room], luck: RandomNumberGenerator) -> void:
	var room := rooms[luck.randi_range(0, rooms.size() - 1)]
	room.pieces[luck.randi_range(0, room.pieces.size() - 1)].loot = Loot.GLOVES


## Also rolled apart from the rest.
func stock_bandages(luck: RandomNumberGenerator) -> void:
	if id != HOSPITAL:
		return
	owes_bandage = true
	for piece in pieces:
		if luck.randi_range(1, 100) <= BANDAGE_CHANCE:
			piece.loot = Loot.BANDAGE


## Rolled apart from the rest, so the same seed still fills the rooms the same way.
func roll_trader(luck: RandomNumberGenerator) -> void:
	var is_here := luck.randi_range(1, 100) <= TRADER_CHANCE
	var scene := luck.randi_range(0, 1) as SwordScene.Kind
	if is_here:
		bring_trader(scene)


## Rolled apart from the rest too. Only the gym has a place for him.
func roll_coach(luck: RandomNumberGenerator) -> void:
	if luck.randi_range(1, 100) <= COACH_CHANCE and not has_trader and id in COACH_AT:
		bring_coach(CoachScene.Kind.MORNING_RUN if luck.randi_range(0, 1) else CoachScene.Kind.TEN_COUNT)


## Nobody ambushes him either.
func bring_coach(scene: CoachScene.Kind) -> void:
	has_coach = true
	coach_scene = scene
	has_slots = false
	has_ambush = false


func slots_at() -> float:
	return GYM_SLOTS_AT[id] if id in GYM_SLOTS_AT else SLOTS_AT[id]


## Nobody ambushes a room with the trader in it.
func bring_trader(scene: SwordScene.Kind) -> void:
	has_trader = true
	has_slots = false
	trader_scene = scene
	has_ambush = false


static func _roll_loot(luck: RandomNumberGenerator) -> Loot:
	if luck.randi_range(1, 100) > LOOT_CHANCE:
		return Loot.NOTHING
	var kind := luck.randi_range(1, 100)
	if kind <= BULLETS_SHARE:
		return Loot.BULLETS
	return Loot.AXE if kind <= BULLETS_SHARE + AXE_SHARE else Loot.HANDGUN
