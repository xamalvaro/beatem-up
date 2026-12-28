class_name SwordSceneView
extends Node2D
## Draws the pizza trader and everyone else in the two sword scenes, behind the
## hero, and the light, fire and words in front of him. Only for looks: the
## SwordScene decides what happens when.

const CAST: Texture2D = preload("res://assets/trader/cast.png")
const GRAYSCALE: Shader = preload("res://scripts/grayscale.gdshader")
const CELL := 128.0
const FLOOR := 20.0
const CART_AT := 226.0
const DEMON_AT := 118.0
const SCOOTER_AT := 84.0
## In the cast: the row, and the drawings of the trader and the demon.
enum Row { TRADER, CART, DEMON, SWORDS }
enum Trader { STANDS, BREATHES, OFFERS, LAUGHS, PULLS, SHADOW }
enum Demon { WAITS, CLOSED_BOX, OPEN_BOX, EMPTY_HANDS, BILL, RIDES, SCOOTER }
const CLOSE_UP := 0.42
const CLOSE_AT := Vector2(168, -26)
const DEMON_LIGHT := Color(0.52, 0.3, 0.36)
const RED_LIGHT := Color(0.8, 0.34, 0.36)
const FIRE: Array[Color] = [Color("fff2b0"), Color("ffc846"), Color("ff7828"), Color("e63228")]
const SMOKE: Array[Color] = [Color("dcdce6"), Color("aaaab8"), Color("6e6e80")]
const RUST: Array[Color] = [Color("c88a52"), Color("8c5230"), Color("5a3a2a")]
const BLOOD: Array[Color] = [Color("c81428"), Color("8c0c20"), Color("5a0818")]
const HOT := Color("fff6e2")
const RED := Color("ec2630")
const GOLD := Color(1.0, 0.84, 0.35)
const EDGE := Color(0.05, 0.03, 0.1)


class Bit:
	var at := Vector2.ZERO
	var speed := Vector2.ZERO
	var pull := 0.0
	var age := 0
	var life := 30
	var size := 2.0
	var colors: Array[Color] = []


## For the street to pick up.
var shake := 0.0
var light := Color.WHITE
## How much closer the camera is while a scene plays.
var closeness := 0.0
var gray: ShaderMaterial

var _run: StreetRun
var _front := Node2D.new()
var _bits: Array[Bit] = []
var _cracked_at := 0.0
var _tick := 0
var _flash := 0.0
var _flash_color := Color.WHITE
## The scene that played in this room, also after it is over.
var _scene: SwordScene


func _init(run: StreetRun) -> void:
	_run = run
	gray = ShaderMaterial.new()
	gray.shader = GRAYSCALE
	material = gray
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_front.z_index = 3
	_front.draw.connect(_draw_front)
	add_child(_front)


func play(scene: SwordScene) -> void:
	_scene = scene
	scene.beat_started.connect(_on_beat)


func forget() -> void:
	_scene = null
	_bits.clear()
	light = Color.WHITE


func tick() -> void:
	_tick += 1
	shake = 0.0
	_flash = move_toward(_flash, 0.0, 0.07)
	var is_playing := _run.visit != null and _run.visit.scene != null
	var beat := _scene.beat if is_playing else ""
	gray.set_shader_parameter("gray", 1.0 if beat == "freeze" else 0.0)
	closeness = move_toward(closeness, CLOSE_UP * _zoomed(is_playing), 0.016)
	light = light.lerp(_light_for(beat), 0.14)
	if is_playing:
		_run_beat(beat, _scene.beat_tick)
	for bit in _bits:
		bit.age += 1
		bit.speed.y += bit.pull
		bit.at += bit.speed
		if bit.at.y > 0.0:
			bit.at.y = 0.0
			bit.speed *= 0.3
	_bits = _bits.filter(func(bit: Bit) -> bool: return bit.age < bit.life)
	queue_redraw()
	_front.queue_redraw()


## 1 while the camera should be close: from the trade to just before the end.
func _zoomed(is_playing: bool) -> float:
	return 1.0 if is_playing and not (_scene.beat in ["pose", "bill"] and _scene.progress() > 0.75) else 0.0


## The spot the camera moves toward.
func close_to() -> Vector2:
	return Vector2(_scene.left + CLOSE_AT.x, CLOSE_AT.y) if _scene else Vector2.ZERO


func _light_for(beat: String) -> Color:
	match beat:
		"laugh", "pull", "throw", "grab", "raise":
			return DEMON_LIGHT
		"lightning", "burn", "stab", "fall", "shatter":
			return RED_LIGHT
	return Color.WHITE


func _hero_at() -> Vector2:
	return _run.arena.hero.position


func _on_beat(beat: String) -> void:
	match beat:
		"freeze":
			_blink(Color.WHITE, 0.5)
		"grab":
			shake = 6.0
			_cracked_at = _scene.left + SwordScene.HERO_AT + 7.0
			_scatter(Vector2(_cracked_at, -1), 14, RUST, 2.2)
		"raise":
			shake = 2.0
			_scatter(Vector2(_cracked_at, -2), 10, RUST, 2.0)
		"lightning":
			shake = 10.0
			_blink(HOT, 1.0)
			_scatter(_hero_at() + Vector2(2, -62), 40, RUST, 3.4)
		"pose":
			_puff(_scene.left + SwordScene.TRADER_AT, 26)
			_puff(_scene.left + CART_AT, 26)
		"stab":
			shake = 10.0
			_blink(RED, 0.9)
			_scatter(_hero_at() + Vector2(8, -17), 34, BLOOD, 3.0)
		"shatter":
			shake = 11.0
			_blink(HOT, 1.0)
			_scatter(_hero_at() + Vector2(0, -20), 40, FIRE, 4.0)


func _run_beat(beat: String, tick_: int) -> void:
	match beat:
		"laugh":
			shake = 0.6 if tick_ > 20 else 0.0
		"grab":
			if tick_ > 14 and tick_ % 3 == 0:
				_ember(Vector2(_cracked_at, -4), 5.0)
		"raise":
			_ember(_hero_at() + Vector2(2, -60), 12.0)
		"lightning":
			if tick_ in [16, 32]:
				shake = 8.0
				_blink(HOT, 0.6)
			_ember(_hero_at() + Vector2(4, -56), 16.0)
		"burn":
			for i in 3:
				_flame(_hero_at(), 32.0 * minf(_scene.progress() * 1.5, 1.0))
		"arrive":
			if _scooter_x() < SCOOTER_AT - 1.0:
				_smoke(Vector2(_scene.left + _scooter_x() - 20, -2), Vector2(-1.2, -0.3))
			elif tick_ < 46:
				_smoke(Vector2(_scene.left + SCOOTER_AT + 16, -2), Vector2(0.8, -0.4))
		"open":
			if tick_ % 2 == 0:
				_ember(Vector2(_scene.left + DEMON_AT + 27, -36), 11.0)
		"shatter":
			_ember(_hero_at() + Vector2(0, -20), 18.0)


## Fast through the door, then hard on the brakes.
func _scooter_x() -> float:
	if _scene.beat != "arrive":
		return SCOOTER_AT
	return lerpf(-60.0, SCOOTER_AT, ease(minf(_scene.beat_tick / 34.0, 1.0), 0.35))


func _blink(color: Color, strength: float) -> void:
	_flash = strength
	_flash_color = color


func _bit(at: Vector2, speed: Vector2, pull: float, life: int, size: float, colors: Array[Color]) -> void:
	var bit := Bit.new()
	bit.at = at
	bit.speed = speed
	bit.pull = pull
	bit.life = life
	bit.size = size
	bit.colors = colors
	_bits.append(bit)


func _scatter(at: Vector2, amount: int, colors: Array[Color], speed: float) -> void:
	for i in amount:
		_bit(at, Vector2.from_angle(randf() * TAU) * speed * randf_range(0.3, 1.0) + Vector2(0, -0.8), 0.13, randi_range(24, 46), 2.0, colors)


func _ember(at: Vector2, wide: float) -> void:
	_bit(at + Vector2(randf_range(-wide, wide), randf_range(-wide, wide) * 0.4), Vector2(randf_range(-0.2, 0.2), randf_range(-1.1, -0.4)), 0.0, 26, 1.0, FIRE)


func _flame(feet: Vector2, tall: float) -> void:
	_bit(feet + Vector2(randf_range(-9, 9), -randf_range(0.0, tall)), Vector2(randf_range(-0.2, 0.2), randf_range(-1.3, -0.6)), 0.0, 16, randf_range(3.0, 6.0), FIRE)


func _smoke(at: Vector2, speed: Vector2) -> void:
	_bit(at + Vector2(randf_range(-3, 3), randf_range(-3, 0)), speed + Vector2(randf_range(-0.2, 0.2), randf_range(-0.3, 0)), 0.0, 26, randf_range(4.0, 7.0), SMOKE)


func _puff(x: float, amount: int) -> void:
	for i in amount:
		_smoke(Vector2(x + randf_range(-10, 10), -randf_range(0, 28)), Vector2(randf_range(-0.6, 0.6), -0.3))


func _draw() -> void:
	var visit := _run.visit
	if visit == null:
		return
	var left := visit.room.left
	if visit.scene == null:
		if visit.trader_is_here():
			_actor(Row.CART, 0, left + CART_AT)
			_actor(Row.TRADER, Trader.OFFERS if visit.can_trade() else _tick / 40 % 2, left + SwordScene.TRADER_AT)
		elif visit.room.has_unpaid_demon:
			_actor(Row.DEMON, Demon.SCOOTER, left + SCOOTER_AT)
			_actor(Row.DEMON, Demon.BILL, left + DEMON_AT)
		return
	if _scene.kind == SwordScene.Kind.AMULET:
		_draw_amulet(left)
	else:
		_draw_delivery(left)


func _draw_amulet(left: float) -> void:
	var beat := _scene.beat
	var tick_ := _scene.beat_tick
	var x := left + SwordScene.TRADER_AT
	if beat == "pose":
		return
	if beat in ["laugh", "pull", "throw", "grab", "raise", "lightning", "burn"]:
		var grown := minf(tick_ / 40.0, 1.0) if beat == "laugh" else 1.0
		_actor(Row.TRADER, Trader.SHADOW, x + 10.0, Color(1, 1, 1, grown), Vector2(1.0, 0.4 + 0.6 * grown))
	_actor(Row.CART, 0 if beat == "deal" and tick_ < 30 else 1, left + CART_AT)
	match beat:
		"deal":
			_draw_trader_dealing(x, tick_)
		"laugh":
			_actor(Row.TRADER, Trader.LAUGHS if tick_ / 5 % 2 == 0 else Trader.STANDS, x)
		"pull":
			_actor(Row.TRADER, Trader.PULLS if tick_ > 10 else Trader.STANDS, x)
		_:
			_actor(Row.TRADER, Trader.STANDS, x)


func _draw_trader_dealing(x: float, tick_: int) -> void:
	_actor(Row.TRADER, Trader.OFFERS if tick_ < SwordScene.WALK_TICKS else Trader.STANDS, x)


func _draw_delivery(left: float) -> void:
	var beat := _scene.beat
	var tick_ := _scene.beat_tick
	if beat in ["deal", "bite", "nothing", "arrive"]:
		# He knows what is coming, and leaves with the cart.
		var fled := 0.0 if beat != "arrive" else tick_ * tick_ * 0.07
		_actor(Row.CART, 0 if beat == "deal" and tick_ < 30 else 1, left + CART_AT + fled)
		if beat == "deal":
			_draw_trader_dealing(left + SwordScene.TRADER_AT, tick_)
		else:
			_actor(Row.TRADER, int(beat == "arrive" and tick_ / 4 % 2 == 0), left + SwordScene.TRADER_AT + fled)
	if beat in ["deal", "bite", "nothing"]:
		return
	if beat == "arrive":
		_actor(Row.DEMON, Demon.RIDES, left + _scooter_x())
		return
	_actor(Row.DEMON, Demon.SCOOTER, left + SCOOTER_AT)
	var pose := Demon.EMPTY_HANDS
	match beat:
		"present":
			pose = Demon.CLOSED_BOX
		"open", "stab":
			pose = Demon.OPEN_BOX
		"dead", "crack", "shatter":
			pose = Demon.WAITS
		"bill":
			pose = Demon.BILL
	_actor(Row.DEMON, pose, left + DEMON_AT)


func _actor(row: Row, column: int, x: float, color := Color.WHITE, scale_by := Vector2.ONE) -> void:
	draw_set_transform(Vector2(x, 0), 0.0, scale_by)
	if not (row == Row.TRADER and column == Trader.SHADOW):
		draw_rect(Rect2(-10, -1, 20, 2), Color(0, 0, 0, 0.35))
	draw_texture_rect_region(CAST, Rect2(-CELL / 2.0, FLOOR - CELL, CELL, CELL), Rect2(column * CELL, row * CELL, CELL, CELL), color)
	draw_set_transform(Vector2.ZERO)


func _draw_front() -> void:
	var visit := _run.visit
	if visit == null:
		return
	if visit.scene:
		_draw_beat(visit.room.left)
	for bit in _bits:
		var spent := float(bit.age) / bit.life
		var size := bit.size * (1.0 - spent * 0.6)
		var color := bit.colors[mini(int(spent * bit.colors.size()), bit.colors.size() - 1)]
		_front.draw_rect(Rect2((bit.at - Vector2(size, size) / 2.0).round(), Vector2(size, size)), Color(color, 1.0 if spent < 0.7 else 0.6))
	if _flash > 0.0:
		_front.draw_rect(Rect2(visit.room.left - 40, -190, 400, 280), Color(_flash_color, _flash))


func _draw_beat(left: float) -> void:
	var tick_ := _scene.beat_tick
	var progress := _scene.progress()
	var hero := _hero_at()
	match _scene.beat:
		"deal":
			_draw_gear_in_the_air(hero, left, tick_)
		"freeze":
			# The only color left is in his eyes.
			_glow(hero + Vector2(1, -27), 9.0 + 3.0 * sin(tick_ * 0.2), RED)
		"laugh":
			if tick_ > 14:
				_say("HA HA HA", Vector2(left + SwordScene.TRADER_AT + 46 + randf_range(-0.6, 0.6), -66), 10, RED)
		"throw":
			var from := Vector2(left + SwordScene.TRADER_AT - 8, -20)
			var to := Vector2(left + SwordScene.HERO_AT + 7, -26)
			var at := from.lerp(to, progress) + Vector2(0, -46.0 * sin(progress * PI))
			_sword((tick_ / 3 + 3) % 8, at)
		"grab":
			if tick_ < 14:
				_front.draw_texture_rect_region(CAST, Rect2(left + SwordScene.HERO_AT + 7 - CELL / 2.0, -26 - CELL / 2.0, CELL, CELL / 2.0 + 26), Rect2(6 * CELL, Row.SWORDS * CELL, CELL, CELL / 2.0 + 26))
			_draw_floor_cracks()
		"raise":
			_glow(hero + Vector2(2, -46), 20.0 * progress, RED)
			_draw_floor_cracks()
		"lightning":
			_glow(hero + Vector2(4, -56), 30.0 + 6.0 * sin(tick_ * 0.7), RED)
			if tick_ % 16 < 10:
				for i in 3:
					_bolt(Vector2(hero.x + (i - 1) * 46.0, -150), hero + Vector2(2, -84), tick_ / 3 + i * 31)
			_draw_floor_cracks()
		"burn":
			_glow(hero + Vector2(0, -14), 26.0, Color("ff6428"))
		"nothing":
			_say(". . . ?".left(1 + 2 * mini(tick_ / 14, 3)), hero + Vector2(0, -44), 12, Color.WHITE)
		"arrive":
			_draw_skid(left, tick_)
		"open":
			_glow(Vector2(left + DEMON_AT + 27, -38), 10.0 + 22.0 * progress, Color("ffc85a"))
		"stab":
			for i in 5:
				var y := -30.0 + i * 6.0
				_front.draw_line(Vector2(left + DEMON_AT + 20, y), Vector2(left + 320, y), Color(HOT, 0.8 * (1.0 - progress)), 1.0)
		"shatter":
			_glow(hero + Vector2(6, -30), 46.0 * (1.0 - progress * 0.4), RED)
		"bill":
			_say("$ 666.00", Vector2(left + DEMON_AT - 16, -48), 11, GOLD)


## His things fly over the trader's head, into the cart.
func _draw_gear_in_the_air(hero: Vector2, left: float, tick_: int) -> void:
	var flown := (tick_ - SwordScene.WALK_TICKS) / 18.0
	if flown <= 0.0 or flown >= 1.0:
		return
	var i := 0
	for weapon in _scene.traded_weapons:
		_fling(hero, left, clampf(flown * 1.3 - i * 0.12, 0.0, 1.0), func(at: Vector2) -> void: WeaponPictures.draw(_front, weapon, at, 0.8))
		i += 1
	for id in _scene.traded_armor:
		var picture: Texture2D = ArmorPickup.PICTURES[id]
		_fling(hero, left, clampf(flown * 1.3 - i * 0.12, 0.0, 1.0), func(at: Vector2) -> void: _front.draw_texture(picture, at - picture.get_size() / 2.0))
		i += 1


func _fling(hero: Vector2, left: float, flown: float, draw_at: Callable) -> void:
	var from := hero + Vector2(0, -20)
	draw_at.call((from.lerp(Vector2(left + CART_AT, -26), flown) + Vector2(0, -44.0 * sin(flown * PI))).round())


func _draw_skid(left: float, tick_: int) -> void:
	if tick_ < 36:
		for i in 5:
			var x := left + _scooter_x() - 30.0 - i * 5
			_front.draw_line(Vector2(x - 34, -8.0 - i * 8), Vector2(x, -8.0 - i * 8), Color(1, 1, 1, 0.7), 1.0)
	if tick_ > 14:
		_say("SKRRRT!", Vector2(left + SCOOTER_AT + 26, -60), 14, GOLD)


func _sword(column: int, at: Vector2) -> void:
	_front.draw_texture_rect_region(CAST, Rect2(at - Vector2(CELL, CELL) / 2.0, Vector2(CELL, CELL)), Rect2(column * CELL, Row.SWORDS * CELL, CELL, CELL))


func _draw_floor_cracks() -> void:
	for i in 6:
		var way := (i - 2.5) * 5.0
		_front.draw_line(Vector2(_cracked_at, 0), Vector2(_cracked_at + way * 1.6, 2.0 + i % 3), EDGE, 1.0)


func _glow(at: Vector2, reach: float, color: Color) -> void:
	for i in 5:
		_front.draw_circle(at, reach * (1.0 - i * 0.18), Color(color, 0.11))


func _bolt(from: Vector2, to: Vector2, luck: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = luck
	var points := PackedVector2Array([from])
	for i in range(1, 7):
		points.append(from.lerp(to, i / 7.0) + Vector2(random.randf_range(-8, 8), random.randf_range(-3, 3)))
	points.append(to)
	_front.draw_polyline(points, RED, 4.0)
	_front.draw_polyline(points, HOT, 1.5)


func _say(text: String, at: Vector2, size: int, color: Color) -> void:
	var start := at - Vector2(100, 0)
	_front.draw_string_outline(KeyIcons.bold, start, text, HORIZONTAL_ALIGNMENT_CENTER, 200, size, 4, EDGE)
	_front.draw_string(KeyIcons.bold, start, text, HORIZONTAL_ALIGNMENT_CENTER, 200, size, color)
