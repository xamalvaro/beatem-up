class_name GunEffects
extends Node2D
## Muzzle flashes, bullet trails and the bazooka's explosion.

const FLASH: Texture2D = preload("res://assets/guns/muzzle_flash.png")
const EXPLOSION: Texture2D = preload("res://assets/guns/explosion.png")
const FLASH_CEL := 2
const TRAIL_LIFE := 5
const TRAIL_COLOR := Color(1.0, 0.92, 0.6)
## Ticks for each drawing of the explosion.
const BLAST_TICKS: Array[int] = [3, 4, 5, 6, 7, 8]
const BLAST_SCALE := 2.5
const SPLASH_LIFE := 50
const SPLASH_DROPS := 26

var _trails: Array[Dictionary] = []
var _blasts: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []


func _init() -> void:
	z_index = 2


func shot(gun: Gun, from: Vector2, to: Vector2) -> void:
	_trails.append({"from": from, "to": to, "age": 0, "width": 2.0 if gun.pierces else 1.0})


func blast(at: Vector2) -> void:
	_blasts.append({"at": at, "age": 0})


## A zombie turns to water: drops rise, drift and fall.
func splash(at: Vector2) -> void:
	_splashes.append({"at": at, "age": 0})


func tick() -> void:
	for one: Dictionary in _trails + _blasts + _splashes:
		one["age"] += 1
	_trails = _trails.filter(func(one: Dictionary) -> bool: return one["age"] < TRAIL_LIFE)
	_blasts = _blasts.filter(func(one: Dictionary) -> bool: return _blast_frame(one["age"]) < BLAST_TICKS.size())
	_splashes = _splashes.filter(func(one: Dictionary) -> bool: return one["age"] < SPLASH_LIFE)
	queue_redraw()


func _draw() -> void:
	for one in _trails:
		var from: Vector2 = one["from"]
		var to: Vector2 = one["to"]
		var gone := float(one["age"]) / TRAIL_LIFE
		draw_line(from.lerp(to, gone), to, Color(TRAIL_COLOR, 1.0 - gone * 0.7), one["width"])
		var frame: int = one["age"] / FLASH_CEL
		if frame < 2:
			draw_set_transform(from, (to - from).angle())
			draw_texture_rect_region(FLASH, Rect2(0, -9, 16, 16), Rect2(frame * 16, 0, 16, 16))
			draw_set_transform(Vector2.ZERO)
	for one in _blasts:
		var size := Vector2(64, 64) * BLAST_SCALE
		draw_texture_rect_region(EXPLOSION, Rect2(one["at"] - size / 2.0, size), Rect2(_blast_frame(one["age"]) * 64, 0, 64, 64))

	for one in _splashes:
		_draw_splash(one["at"], one["age"])


func _draw_splash(at: Vector2, age: int) -> void:
	for i in SPLASH_DROPS:
		var speed := 0.4 + i % 5 * 0.22
		var drop := Vector2(i * 7 % 18 - 9 + cos(i * 2.4) * age * speed * 0.6, -4 - i * 5 % 28 - age * speed + age * age * 0.022)
		if drop.y < 0.0:
			var size := 2.0 + int(i % 3 == 0)
			draw_rect(Rect2((at + drop).round(), Vector2(size, size)), WaterShot.NEAR[int(i % 4 == 0)])


func _blast_frame(age: int) -> int:
	for i in BLAST_TICKS.size():
		if age < BLAST_TICKS[i]:
			return i
		age -= BLAST_TICKS[i]
	return BLAST_TICKS.size()
