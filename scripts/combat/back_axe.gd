class_name BackAxe
extends RefCounted
## Where the axe hangs on the hero's back in each drawing.

const PARTS: Texture2D = preload("res://assets/axe/axe_parts.png")
const HANGING := 0
const FLAT_BLADE_LEFT := 1
const FLAT_BLADE_RIGHT := 4
const UPRIGHT := [HANGING, 1, -3]

## Drawing (row, column) -> axe part, x, y. Drawings not listed use UPRIGHT.
const ON_BODY: Dictionary[Vector2i, Array] = {
	# Jump and fall.
	Vector2i(2, 4): [HANGING, 1, 0], Vector2i(2, 7): [HANGING, -2, 0],
	# Drop kick: he lies on his back in the air, on top of the axe.
	Vector2i(2, 8): [FLAT_BLADE_LEFT, -5, 4], Vector2i(2, 9): [FLAT_BLADE_LEFT, -7, 5],
	Vector2i(2, 10): [FLAT_BLADE_LEFT, -7, 6], Vector2i(3, 0): [FLAT_BLADE_LEFT, -7, 6],
	Vector2i(3, 1): [FLAT_BLADE_LEFT, -5, 6],
	# Face down, then getting up.
	Vector2i(3, 2): [FLAT_BLADE_RIGHT, 3, 3], Vector2i(3, 3): [FLAT_BLADE_RIGHT, 3, 2],
	Vector2i(3, 8): [FLAT_BLADE_RIGHT, 1, 1], Vector2i(3, 9): [HANGING, 2, 5], Vector2i(3, 10): [HANGING, 1, 4],
	# Crouch and sweep.
	Vector2i(4, 0): [HANGING, 1, 1], Vector2i(4, 7): [HANGING, 1, 4], Vector2i(4, 9): [HANGING, 0, 6],
	Vector2i(5, 0): [HANGING, 0, 6], Vector2i(5, 1): [HANGING, 5, 9], Vector2i(5, 2): [HANGING, 5, 9],
	Vector2i(5, 3): [HANGING, 5, 9], Vector2i(5, 4): [HANGING, 1, 6], Vector2i(5, 5): [HANGING, -3, 6],
	# Kicks.
	Vector2i(5, 10): [HANGING, -2, -3], Vector2i(6, 0): [HANGING, -2, -3], Vector2i(6, 1): [HANGING, -2, -3],
	Vector2i(6, 2): [HANGING, -2, -3], Vector2i(6, 3): [HANGING, -2, -3], Vector2i(6, 4): [HANGING, -2, -3],
	Vector2i(6, 6): [HANGING, -2, -3], Vector2i(6, 8): [HANGING, -2, -3], Vector2i(6, 9): [HANGING, -2, -3],
	Vector2i(6, 10): [HANGING, -2, -3], Vector2i(7, 0): [HANGING, -1, -3],
}
const ON_NEW: Dictionary[Vector2i, Array] = {
	Vector2i(2, 1): [HANGING, 1, 0], Vector2i(2, 3): [HANGING, -1, -3], Vector2i(5, 0): [HANGING, -1, -3],
	# Knocked out: he ends up lying on the handle.
	Vector2i(6, 1): [FLAT_BLADE_LEFT, -7, 1], Vector2i(6, 2): [FLAT_BLADE_LEFT, -12, 5],
	Vector2i(6, 3): [FLAT_BLADE_LEFT, -12, 5],
}
const ON_SPIN: Dictionary[Vector2i, Array] = {
	Vector2i(0, 0): [HANGING, 0, 6], Vector2i(0, 1): [HANGING, 0, 6], Vector2i(0, 2): [HANGING, 5, 9],
	Vector2i(0, 3): [HANGING, 5, 9], Vector2i(0, 4): [HANGING, 1, 6], Vector2i(0, 5): [HANGING, 1, 5],
	Vector2i(0, 6): [HANGING, -2, 6], Vector2i(0, 7): [HANGING, -2, 6], Vector2i(0, 8): [HANGING, 0, 6],
}
const ON_CARRYING: Dictionary[Vector2i, Array] = {
	Vector2i(0, 0): [HANGING, 0, -1],
	Vector2i(0, 1): [HANGING, 0, -2],
	Vector2i(0, 2): [HANGING, 0, -3],
	Vector2i(0, 3): [HANGING, 0, -2],
	Vector2i(0, 4): [HANGING, 0, -1],
	Vector2i(0, 5): [HANGING, 0, -2],
	Vector2i(0, 6): [HANGING, 0, -3],
	Vector2i(0, 7): [HANGING, 0, -2],
	Vector2i(1, 0): [HANGING, 0, -2],
	Vector2i(1, 1): [HANGING, 0, -1],
	Vector2i(1, 2): [HANGING, -1, 4],
	Vector2i(1, 3): [HANGING, -1, 1],
	Vector2i(1, 4): [HANGING, 2, -3],
	Vector2i(1, 5): [HANGING, 1, -3],
	Vector2i(1, 6): [HANGING, 1, -3],
}
const ON_BOXING: Dictionary[Vector2i, Array] = {
	Vector2i(0, 0): [HANGING, 1, 0],
	Vector2i(0, 1): [HANGING, 1, 2],
	Vector2i(0, 2): [HANGING, 2, 5],
	Vector2i(0, 3): [HANGING, 4, 4],
	Vector2i(0, 4): [HANGING, 4, 2],
	Vector2i(0, 5): [HANGING, 4, 0],
	Vector2i(0, 6): [HANGING, 2, -2],
	Vector2i(1, 0): [HANGING, 0, -1],
	Vector2i(1, 1): [HANGING, 3, -1],
	Vector2i(1, 2): [HANGING, 4, -1],
	Vector2i(1, 3): [HANGING, 3, -3],
	Vector2i(1, 4): [HANGING, 2, -3],
	Vector2i(1, 5): [HANGING, 1, -3],
	Vector2i(2, 0): [HANGING, 2, 1],
	Vector2i(2, 1): [HANGING, 2, 1],
	Vector2i(2, 2): [HANGING, 2, 1],
	Vector2i(2, 3): [HANGING, -1, 3],
	Vector2i(2, 4): [HANGING, 5, -1],
	Vector2i(2, 5): [HANGING, 5, -1],
	Vector2i(2, 6): [HANGING, 2, -2],
	Vector2i(3, 0): [HANGING, -1, -2],
	Vector2i(3, 1): [HANGING, -1, -3],
	Vector2i(3, 2): [HANGING, -1, -3],
	Vector2i(3, 3): [HANGING, -1, -2],
	Vector2i(3, 4): [HANGING, -1, -2],
	Vector2i(3, 5): [HANGING, -1, -2],
	Vector2i(4, 0): [HANGING, -1, -2],
	Vector2i(4, 1): [HANGING, -1, -3],
	Vector2i(4, 2): [HANGING, -1, -3],
	Vector2i(4, 3): [HANGING, -1, -2],
	Vector2i(4, 4): [HANGING, -1, -2],
	Vector2i(4, 5): [HANGING, -1, -2],
	Vector2i(5, 0): [HANGING, -1, -2],
	Vector2i(5, 1): [HANGING, -1, -3],
	Vector2i(5, 2): [HANGING, -1, -3],
	Vector2i(5, 3): [HANGING, -1, -2],
	Vector2i(5, 4): [HANGING, -1, -2],
	Vector2i(5, 5): [HANGING, -1, -2],
	Vector2i(6, 0): [HANGING, -1, -2],
	Vector2i(6, 1): [HANGING, 6, -1],
	Vector2i(6, 2): [HANGING, 8, 1],
	Vector2i(6, 3): [HANGING, 7, 4],
	Vector2i(6, 4): [HANGING, 4, -1],
	Vector2i(7, 0): [HANGING, -1, -2],
	Vector2i(7, 1): [HANGING, 6, -1],
	Vector2i(7, 2): [HANGING, 8, 1],
	Vector2i(7, 3): [HANGING, 7, 4],
	Vector2i(7, 4): [HANGING, 4, -1],
	Vector2i(8, 0): [HANGING, -1, -2],
	Vector2i(8, 1): [HANGING, 6, -1],
	Vector2i(8, 2): [HANGING, 8, 1],
	Vector2i(8, 3): [HANGING, 7, 4],
	Vector2i(8, 4): [HANGING, 4, -1],
}
const ON_PARRY: Dictionary[Vector2i, Array] = {Vector2i(0, 2): [HANGING, 0, -3], Vector2i(0, 6): [HANGING, 0, -3]}
const ON_KILLS: Dictionary[Vector2i, Array] = {
	Vector2i(0, 3): [HANGING, 0, -5],
	Vector2i(0, 4): [HANGING, 0, -5],
	Vector2i(0, 5): [HANGING, 0, -5],
	Vector2i(0, 9): [HANGING, 2, 0],
	Vector2i(1, 2): [HANGING, 2, 0],
	Vector2i(1, 5): [HANGING, 4, 0],
	Vector2i(1, 6): [HANGING, 4, 0],
	Vector2i(1, 7): [HANGING, 2, 0],
	Vector2i(2, 0): [HANGING, 1, 1],
	Vector2i(2, 1): [HANGING, 0, 6],
	Vector2i(2, 2): [HANGING, 5, 9],
	Vector2i(2, 3): [HANGING, 5, 9],
	Vector2i(2, 4): [HANGING, 1, 1],
	Vector2i(2, 5): [HANGING, -2, -3],
	Vector2i(2, 6): [HANGING, -2, -3],
	Vector2i(2, 7): [HANGING, -1, -3],
	Vector2i(2, 8): [HANGING, 2, 0],
	Vector2i(3, 0): [HANGING, 1, 0],
	Vector2i(3, 2): [HANGING, -1, -3],
	Vector2i(3, 3): [HANGING, -1, -3],
	Vector2i(3, 8): [HANGING, 2, 0],
	Vector2i(4, 2): [HANGING, -1, -3],
	Vector2i(4, 3): [HANGING, 4, -3],
	Vector2i(4, 9): [HANGING, 2, 0],
}
const ON_CHIEF_KILL: Dictionary[Vector2i, Array] = {
	Vector2i(0, 3): [HANGING, -1, -3], Vector2i(0, 6): [HANGING, -1, -3], Vector2i(0, 7): [HANGING, 2, -3],
	Vector2i(0, 8): [HANGING, 4, -3], Vector2i(0, 9): [HANGING, 2, -3], Vector2i(0, 10): [HANGING, 2, -3],
	Vector2i(0, 14): [HANGING, 2, 0],
}
## Here the camera sees his back, or he lies face down, so the axe is in front.
const IN_FRONT_ON_BODY: Array[Vector2i] = [
	Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 8), Vector2i(5, 1), Vector2i(5, 2), Vector2i(5, 3)]
const IN_FRONT_ON_SPIN: Array[Vector2i] = [Vector2i(0, 2), Vector2i(0, 3)]
const IN_FRONT_ON_KILLS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(2, 3)]

static var _parts: Dictionary[int, Cel] = {
	HANGING: _part(HANGING), FLAT_BLADE_LEFT: _part(FLAT_BLADE_LEFT), FLAT_BLADE_RIGHT: _part(FLAT_BLADE_RIGHT)}

var cel: Cel
var offset: Vector2
var is_behind: bool
var lies_flat: bool


static func for_drawing(hero: Cel) -> BackAxe:
	var at := Vector2i(hero.row, hero.column)
	var place: Array = UPRIGHT
	var in_front := false
	match hero.sheet:
		HeroMoves.BODY:
			place = ON_BODY.get(at, UPRIGHT)
			in_front = at in IN_FRONT_ON_BODY
		HeroMoves.NEW:
			place = ON_NEW.get(at, UPRIGHT)
		HeroMoves.SPIN:
			place = ON_SPIN.get(at, UPRIGHT)
			in_front = at in IN_FRONT_ON_SPIN
		HeroMoves.CARRYING:
			place = ON_CARRYING.get(at, UPRIGHT)
		HeroMoves.BOXING:
			place = ON_BOXING.get(at, UPRIGHT)
		HeroMoves.PARRY:
			place = ON_PARRY.get(at, UPRIGHT)
		HeroMoves.KILLS:
			place = ON_KILLS.get(at, UPRIGHT)
			in_front = at in IN_FRONT_ON_KILLS
		HeroMoves.CHIEF_KILL:
			place = ON_CHIEF_KILL.get(at, UPRIGHT)
	var axe := BackAxe.new()
	axe.cel = _parts[place[0]]
	axe.offset = Vector2(place[1], place[2])
	axe.is_behind = not in_front
	axe.lies_flat = place[0] != HANGING
	return axe


static func _part(column: int) -> Cel:
	var part := Cel.new(PARTS, 0, column)
	part.size = HeroMoves.SWING_SIZE
	return part
