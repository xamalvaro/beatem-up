class_name ChiefKill
extends SpecialKill
## The end of the boss fight: the hero takes the Chief's axe, ends it, and
## holds up his helmet.

const CHIEF_SHEET: Texture2D = preload("res://assets/chief/finish/chief.png")
## Drawn mirrored, because it is part of the Chief, who faces the hero.
const HELMET: Texture2D = preload("res://assets/chief/finish/helmet.png")
const HELMET_SIZE := 24
## Steps as in SpecialKill, with the rolling helmet in place of a head.
const KILL: Dictionary = {
	"id": "chief", "row": 0, "impacts": [63], "bandage_at": -1,
	"steps": [
		[6, 0, 0, false, 24, 0, false],
		[7, 1, 0, false, 24, 0, false],
		[6, 1, 0, false, 24, 0, false],
		[8, -3, 0, false, 24, 0, false],
		[12, -4, 0, false, 24, 0, false],
		[9, -5, 0, false, 24, 0, false],
		[12, -6, 0, false, 24, 0, false],
		[3, -5, 0, false, 24, 0, false],
		[9, -4, 0, false, 25, 0, false],
		[6, -5, 0, false, 28, 0, false, 0, 9, -14],
		[6, -6, 0, false, 31, 0, false, 1, 6, -8],
		[6, -8, 0, false, 34, 0, false, 2, 5, -9],
		[6, -9, 0, false, 34, 0, false, 3, 4, -8],
		[8, -9, 0, false, 34, 0, false, 0, 2, -3],
		[12, -9, 0, false, 34, 0, false],
		[14, -9, 0, false, 34, 0, false],
		[30, -9, 0, false, 34, 0, false],
	],
}


func _init(hero: Hero, chief: Chief, left_wall: float, right_wall: float) -> void:
	super(KILL, hero, chief, left_wall, right_wall)


func _hero_cel(column: int) -> Cel:
	return _drawing(HeroMoves.CHIEF_KILL, column, HeroMoves.BIG_SIZE)


func _zombie_cel(column: int) -> Cel:
	return _drawing(CHIEF_SHEET, column, Chief.CEL_SIZE)


func _head_cel(column: int) -> Cel:
	return _drawing(HELMET, column, HELMET_SIZE)


static func _drawing(sheet: Texture2D, column: int, size: int) -> Cel:
	var cel := Cel.new(sheet, 0, column)
	cel.size = size
	cel.middle = size / 2
	return cel
