class_name WaterShot
extends Node2D
## One shot of the Hydro ray: rings of water that grow as they fly, and wash
## away everyone they pass through.

const SPEED := 8.0
const RINGS := 4
## How far the rings fly behind each other.
const GAP := 30.0
const SMALLEST := 4.0
const LARGEST := 14.0
const GROWS := 0.08
## A hit counts this far above and below the middle, whatever the ring's size.
const REACH := 5.0
## Shots upward are gone this high above the street.
const HIGHEST := 160.0
const NEAR: Array[Color] = [Color("5ce2ff"), Color("f0fcff")]
const FAR := Color("1c7ab8")
const DOT := Vector2(2, 2)

var direction := Vector2.RIGHT
var hit: Hit
var struck: Array[Zombie] = []
var flown := 0.0
## Zombies show through: the far half of each ring is drawn behind them.
var _far_half := Node2D.new()


func _init(from: Vector2, p_direction: Vector2, p_hit: Hit) -> void:
	position = from
	direction = p_direction
	hit = p_hit
	z_index = 1
	_far_half.z_index = -1
	_far_half.draw.connect(func() -> void: _draw_rings(_far_half, false))
	add_child(_far_half)


func tick() -> void:
	flown += SPEED
	position += direction * SPEED
	queue_redraw()
	_far_half.queue_redraw()


## Covers the whole step the first ring just flew. It starts behind the nozzle,
## so a zombie right against him is hit too.
func hit_box() -> Rect2:
	var back := 20.0 if flown <= SPEED else SPEED
	return Rect2(position, Vector2.ZERO).expand(position - direction * back).grow(REACH)


func hits_the_ground() -> bool:
	return position.y > 0.0


## True once the last ring is past the edge that it flies toward.
func is_gone(left: float, right: float) -> bool:
	var tail := position - direction * GAP * (RINGS - 1)
	return direction.x > 0.0 and tail.x > right or direction.x < 0.0 and tail.x < left \
			or direction.y > 0.0 and tail.y > 0.0 or direction.y < 0.0 and tail.y < -HIGHEST


func _draw() -> void:
	_draw_rings(self, true)


func _draw_rings(canvas: Node2D, near: bool) -> void:
	var across := direction.orthogonal()
	for i in RINGS:
		var gone := flown - GAP * i
		var middle := -direction * GAP * i
		if gone < 0.0 or position.y + middle.y > -2.0:
			continue
		var radius := minf(SMALLEST + gone * GROWS, LARGEST)
		var dots := ceili(radius * 7.0)
		for dot in dots:
			var angle := TAU * dot / dots
			if (cos(angle) >= 0.0) != near:
				continue
			var at := middle + direction * cos(angle) * radius * 0.42 + across * sin(angle) * radius
			canvas.draw_rect(Rect2(at.round() - DOT / 2.0, DOT), NEAR[int(dot % 5 == 0)] if near else FAR)
