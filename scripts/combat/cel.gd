class_name Cel
extends RefCounted
## One drawing from a sprite sheet, shown for a number of ticks.

const SIZE := 32

var sheet: Texture2D
var row: int
var column: int
var ticks: int
var mirrored: bool
## Width and height of the drawing on its sheet.
var size := SIZE
## The column of the drawing that stands on the fighter's position.
var middle := 16
## How much of the drawing goes below the fighter's feet.
var below := 0
## A second drawing on top, such as the axe in the hero's hands.
var overlay: Cel


func _init(p_sheet: Texture2D, p_row: int, p_column: int, p_ticks := 1, p_mirrored := false) -> void:
	sheet = p_sheet
	row = p_row
	column = p_column
	ticks = p_ticks
	mirrored = p_mirrored


static func length_of(cels: Array[Cel]) -> int:
	var total := 0
	for cel in cels:
		total += cel.ticks
	return total


## The drawing to show at `tick`. Past the end it holds the last one, or loops.
static func at(cels: Array[Cel], tick: int, loop := false) -> Cel:
	if loop:
		tick %= length_of(cels)
	for cel in cels:
		if tick < cel.ticks:
			return cel
		tick -= cel.ticks
	return cels[-1]
