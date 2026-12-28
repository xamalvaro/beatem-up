class_name SpecialKill
extends RefCounted
## One of the five kills on a glowing zombie, while it plays. It moves both
## fighters together, and at the end the hero holds up a bandage.

signal landed(at: Vector2)

## Each step is: ticks, the hero's x and y, whether he turned around, the zombie's
## x and y, and whether it is in front of him. If its head is off, then also the
## head's drawing, x and y. All places are from where the hero stood, x toward the zombie.
const ALL: Array[Dictionary] = [
	{
		"id": "knee", "row": 0, "impacts": [11], "bandage_at": 43,
		"steps": [
			[3, 0, 0, false, 18, 0, false],
			[4, 2, 0, false, 17, 0, false],
			[4, 3, 0, false, 19, 0, false],
			[5, 4, 0, false, 18, 0, false],
			[3, 5, 0, false, 20, -3, false],
			[3, 5, 0, false, 22, -3, false],
			[4, 5, 0, false, 26, -1, false],
			[3, 5, 0, false, 27, -1, false],
			[3, 5, 0, false, 27, 0, false],
			[8, 5, 0, false, 27, 0, false],
			[3, 5, 0, false, 27, 0, false],
			[12, 5, 0, false, 27, 0, false],
		],
	},
	{
		"id": "slam", "row": 1, "impacts": [18], "bandage_at": 40,
		"steps": [
			[3, 0, 0, false, 18, 0, false],
			[4, 2, 0, false, 17, 0, false],
			[4, 3, 0, false, 14, -6, false],
			[4, 3, 0, false, 4, -20, true],
			[3, 3, 0, false, -9, -15, true],
			[7, 3, 0, true, -18, 4, false],
			[4, 3, 0, true, -19, 0, false],
			[8, 3, 0, true, -19, 0, false],
			[3, 3, 0, true, -19, 0, false],
			[12, 3, 0, true, -19, 0, false],
		],
	},
	{
		"id": "stomp", "row": 2, "impacts": [6, 22], "bandage_at": 43,
		"steps": [
			[3, 0, 0, false, 18, 0, false],
			[3, 1, 0, false, 18, 0, false],
			[4, 3, 0, false, 20, -1, false],
			[4, 3, 0, false, 22, 0, false],
			[3, 4, 0, false, 23, 0, false],
			[5, 4, 0, false, 23, 0, false],
			[6, 4, 0, false, 23, 0, false],
			[4, 4, 0, false, 23, 0, false],
			[8, 3, 0, false, 23, 0, false],
			[3, 3, 0, false, 23, 0, false],
			[12, 3, 0, false, 23, 0, false],
		],
	},
	{
		"id": "uppercut", "row": 3, "impacts": [7], "bandage_at": 40,
		"steps": [
			[5, 0, 0, false, 18, 0, false],
			[2, 2, 0, false, 18, 0, false],
			[7, 4, -1, false, 19, 0, false, 0, 16, -34],
			[3, 4, 0, false, 19, 0, false, 1, 20, -42],
			[3, 4, 0, false, 20, 0, false, 2, 24, -44],
			[3, 4, 0, false, 21, 0, false, 3, 28, -38],
			[3, 4, 0, false, 22, 0, false, 0, 32, -26],
			[3, 4, 0, false, 23, 0, false, 1, 40, -12],
			[8, 4, 0, false, 24, 0, false, 2, 44, -5],
			[3, 4, 0, false, 24, 0, false, 3, 47, -5],
			[12, 4, 0, false, 24, 0, false, 0, 48, -5],
		],
	},
	{
		"id": "headbutt", "row": 4, "impacts": [11, 21], "bandage_at": 45,
		"steps": [
			[3, 0, 0, false, 18, 0, false],
			[3, 2, 0, false, 17, 0, false],
			[5, 2, 0, false, 17, 0, false],
			[7, 3, 0, false, 19, 0, false],
			[3, 4, 0, false, 21, 0, false],
			[4, 6, 0, false, 27, 0, false],
			[3, 6, 0, false, 32, -3, false],
			[3, 10, 0, false, 35, 0, false],
			[3, 13, 0, false, 36, 0, false],
			[8, 14, 0, false, 36, 0, false],
			[3, 14, 0, false, 36, 0, false],
			[12, 14, 0, false, 36, 0, false],
		],
	},
]
## The same for every kill, so one can't be told from its first drawing.
const FREEZE := 6
const SLIDE_TICKS := 4
const HEAD_SIZE := 12

var id := ""
var _kill: Dictionary
var _hero: Hero
var _zombie: Zombie
var _origin := Vector2.ZERO
var _way := 1
## Where the zombie stood compared to where the kill needs it.
var _off_by := 0.0
## How far the kill moves over to stay inside the walls.
var _shift := 0.0
var _tick := -1
var _freeze := 0


func _init(kill: Dictionary, hero: Hero, zombie: Zombie, left_wall: float, right_wall: float) -> void:
	_kill = kill
	id = kill["id"]
	_hero = hero
	_zombie = zombie
	_origin = hero.position
	_way = hero.facing
	var lowest := INF
	var highest := -INF
	for step: Array in kill["steps"]:
		for x: int in [step[1], step[4]]:
			lowest = minf(lowest, _origin.x + x * _way)
			highest = maxf(highest, _origin.x + x * _way)
	_shift = maxf(left_wall - lowest, 0.0) - maxf(highest - right_wall, 0.0)
	_origin.x += _shift
	_off_by = zombie.position.x - (_origin.x + kill["steps"][0][4] * _way)


static func length_of(kill: Dictionary) -> int:
	var total := 0
	for step: Array in kill["steps"]:
		total += step[0]
	return total


static func hero_cels(kill: Dictionary) -> Array[Cel]:
	var cels: Array[Cel] = []
	for column in kill["steps"].size():
		cels.append(Cel.new(HeroMoves.KILLS, kill["row"], column, kill["steps"][column][0]))
	return cels


## Returns true once it is over.
func tick() -> bool:
	if _freeze > 0:
		_freeze -= 1
		return false
	_tick += 1
	if _tick >= length_of(_kill):
		_hero.end_special_kill()
		_zombie.end_special_kill()
		return true
	_place()
	if _tick in _kill["impacts"]:
		_freeze = FREEZE
		_zombie.flash()
		landed.emit(_zombie.position + Vector2(-4 * _way, -14 if _zombie.position.y < 0.0 or _tick < 12 else -8))
	if _tick == _kill["bandage_at"]:
		_hero.earn_bandage()
	return false


func _place() -> void:
	var steps: Array = _kill["steps"]
	var column := 0
	var left := _tick
	while left >= steps[column][0]:
		left -= steps[column][0]
		column += 1
	var step: Array = steps[column]
	var not_there_yet := maxf(1.0 - float(_tick + 1) / SLIDE_TICKS, 0.0)
	_hero.position = _origin + Vector2(step[1] * _way - _shift * not_there_yet, step[2])
	_hero.facing = -_way if step[3] else _way
	_hero.show_special_kill(_hero_cel(column))
	_zombie.position = _origin + Vector2(step[4] * _way + _off_by * not_there_yet, step[5])
	_zombie.facing = -_way
	_zombie.z_index = 2 if step[6] else 0
	var head: HeldCel = null
	if step.size() > 7:
		var drawing := _head_cel(step[7])
		head = HeldCel.new(drawing, Vector2(step[4] - step[8], step[9] - step[5] + drawing.size / 2))
	_zombie.show_special_kill(_zombie_cel(column), head)


func _hero_cel(column: int) -> Cel:
	return Cel.new(HeroMoves.KILLS, _kill["row"], column)


func _zombie_cel(column: int) -> Cel:
	return Cel.new(Zombie.KILLS, _kill["row"], column)


func _head_cel(column: int) -> Cel:
	var cel := Cel.new(Zombie.HEADS, int(_zombie is Spitter), column)
	cel.size = HEAD_SIZE
	cel.middle = HEAD_SIZE / 2
	return cel
