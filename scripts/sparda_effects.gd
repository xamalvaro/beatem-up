class_name SpardaEffects
extends Node2D
## What gives Sparda's Sword its weight on screen: red copies of him behind a
## swing, cuts of light on whoever it hits, embers, and a floor that breaks.
## It also says how dark the street gets and how close the camera moves.
## Only for looks: nothing here changes the fight.

const CUT_LIFE := 13
const EMBER_LIFE := 34
const CRACK_LIFE := 100
const WAVE_LIFE := 26
const BOLT_LIFE := 12
const GHOST_LIFE := 14
const GHOST_EVERY := 3
const HEAVY_SHAKE := 6.0
const DARK := Color(0.34, 0.16, 0.26)
const HEAT: Array[Color] = [Color("fff6e2"), Color("ff9660"), Color("ec2630"), Color("8c0c28")]
## Which way each swing cuts, in degrees: 0 is level, 90 straight down.
const CUT_ANGLES: Dictionary[String, float] = {
	"sword_cut": 28.0, "sword_rise": -50.0, "sword_drop": 72.0,
	"scythe_hook": 18.0, "scythe_back": -20.0, "scythe_lift": -72.0,
	"whip_lash": 4.0, "whip_yank": 40.0,
	"greatsword_slam": 84.0, "spinning_scythe": 0.0, "devils_leash": -10.0,
}
## Swings that end in the floor -> how far in front of him it breaks.
const BREAKS_FLOOR: Dictionary[String, float] = {"sword_drop": 40.0, "greatsword_slam": 48.0}
const FLOOR_SHAKE: Dictionary[String, float] = {"sword_drop": 3.0, "greatsword_slam": 9.0}


## A red copy of him that fades out where he was.
class Ghost extends Node2D:
	var age := 0

	func _init(hero: Hero) -> void:
		var cel := hero.move.cel_at(hero.move_tick)
		position = hero.position
		scale.x = -1.0 if (hero.facing < 0) != cel.mirrored else 1.0
		show_behind_parent = true
		draw.connect(func() -> void: hero.draw_look(self, cel))
		fade()

	func fade() -> void:
		modulate = Color(1.0, 0.12, 0.2, 0.45 * (1.0 - float(age) / GHOST_LIFE))


## 0 is the normal light, 1 is DARK.
var darkness := 0.0
## How much closer the camera is, and to where.
var closeness := 0.0
var close_to := Vector2.ZERO
## Shake for the street to pick up, from a sword that hit the floor.
var floor_shake := 0.0

var _arena: Arena
var _ghosts: Array[Ghost] = []
var _cuts: Array[Dictionary] = []
var _embers: Array[Dictionary] = []
var _cracks: Array[Dictionary] = []
var _waves: Array[Dictionary] = []
var _bolts: Array[Dictionary] = []
var _broke_floor := false


func _init(arena: Arena) -> void:
	_arena = arena
	z_index = 2
	arena.hero.move_started.connect(func(_move: Move) -> void: _broke_floor = false)
	arena.hit_landed.connect(_on_hit_landed)


func light() -> Color:
	return Color.WHITE.lerp(DARK, darkness)


func tick() -> void:
	var hero := _arena.hero
	var swinging := _is_swinging()
	var frozen := swinging and hero.hitstop > 0
	var finishing := swinging and hero.move.finishes != ""
	floor_shake = 0.0
	darkness = move_toward(darkness, 1.0 if finishing else 0.0, 0.12 if finishing else 0.05)
	if not frozen:
		closeness *= 0.84
	if swinging and not frozen:
		if hero.move.is_active_at(hero.move_tick):
			_swing(hero)
		if hero.move_tick % GHOST_EVERY == 0 and hero.move_tick >= hero.move.startup_ticks() - 4 and hero.move_tick < hero.move.startup_ticks() + 12:
			_leave_ghost(hero)
	_age_all()
	queue_redraw()


func _is_swinging() -> bool:
	var hero := _arena.hero
	return hero.has_sparda and hero.state == Hero.State.ATTACK and hero.move != null and SpardaMoves.uses_sword(hero.move)


func _swing(hero: Hero) -> void:
	var id := hero.move.id
	if _broke_floor or id not in BREAKS_FLOOR:
		return
	_broke_floor = true
	var at := Vector2(hero.position.x + BREAKS_FLOOR[id] * hero.facing, 0)
	floor_shake = FLOOR_SHAKE[id]
	var heavy := id == "greatsword_slam"
	_cracks.append({"at": at, "age": 0, "lines": _crack_lines(9 if heavy else 5, 46.0 if heavy else 24.0)})
	_throw_embers(at, Vector2(0, -1), 26 if heavy else 10, 4.2 if heavy else 2.6)
	if heavy:
		_waves.append({"at": at, "age": 0})
		_bolts.append({"at": at, "age": 0, "points": _bolt_points(at)})


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	if not _is_swinging() or hit != _arena.hero.move.hit:
		return
	var hero := _arena.hero
	var heavy := hit.shake >= HEAVY_SHAKE
	var way := Vector2.from_angle(deg_to_rad(CUT_ANGLES[hero.move.id]))
	way.x *= hero.facing
	_cuts.append({"at": at, "age": 0, "way": way, "reach": 48.0 if heavy else 32.0, "wide": 7.0 if heavy else 4.5})
	_throw_embers(at, Vector2(hero.facing, -0.5), 14 if heavy else 7, 3.8 if heavy else 2.6)
	closeness = maxf(closeness, 0.12 if hero.move.finishes != "" else 0.07 if heavy else 0.025)
	close_to = at


func _leave_ghost(hero: Hero) -> void:
	var ghost := Ghost.new(hero)
	_ghosts.append(ghost)
	_arena.add_child(ghost)
	# Behind the fighters.
	_arena.move_child(ghost, 0)


func _throw_embers(at: Vector2, way: Vector2, amount: int, speed: float) -> void:
	for i in amount:
		var fling := (way + Vector2(randf_range(-0.9, 0.9), randf_range(-0.9, 0.4))) * speed * randf_range(0.4, 1.0)
		_embers.append({"at": at, "speed": fling, "age": randi_range(0, 12)})


func _crack_lines(amount: int, reach: float) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	for i in amount:
		var points := PackedVector2Array([Vector2.ZERO])
		var way := Vector2(lerpf(-1.0, 1.0, float(i) / (amount - 1)), 0.0)
		for step in 4:
			points.append(Vector2(way.x * reach * (step + 1) / 4.0 + randf_range(-3, 3), 1.0 + (step + 1) * randf_range(0.6, 2.6)))
		lines.append(points)
	return lines


func _bolt_points(at: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 9:
		points.append(at + Vector2(randf_range(-9, 9) if i < 8 else 0.0, -150.0 + i * 150.0 / 8.0))
	return points


func _age_all() -> void:
	for ember in _embers:
		ember["speed"].y += Fighter.GRAVITY / 3.0
		ember["at"] += ember["speed"]
	_embers = _grow_old(_embers, EMBER_LIFE)
	_cuts = _grow_old(_cuts, CUT_LIFE)
	_cracks = _grow_old(_cracks, CRACK_LIFE)
	_waves = _grow_old(_waves, WAVE_LIFE)
	_bolts = _grow_old(_bolts, BOLT_LIFE)
	for i in range(_ghosts.size() - 1, -1, -1):
		_ghosts[i].age += 1
		_ghosts[i].fade()
		if _ghosts[i].age >= GHOST_LIFE:
			_ghosts.pop_at(i).queue_free()


func _grow_old(things: Array[Dictionary], life: int) -> Array[Dictionary]:
	for thing in things:
		thing["age"] += 1
	return things.filter(func(thing: Dictionary) -> bool: return thing["age"] < life)


func _draw() -> void:
	for crack in _cracks:
		_draw_crack(crack)
	for wave in _waves:
		_draw_wave(wave)
	for bolt in _bolts:
		var left := 1.0 - float(bolt["age"]) / BOLT_LIFE
		draw_polyline(bolt["points"], Color(HEAT[2], left), 6.0 * left + 1.0)
		draw_polyline(bolt["points"], Color(HEAT[0], left), 2.0)
	for ember in _embers:
		var heat: int = ember["age"] * HEAT.size() / EMBER_LIFE
		var size := 2.0 if heat < 2 else 1.0
		draw_rect(Rect2((ember["at"] as Vector2).round(), Vector2(size, size)), HEAT[heat])
	for cut in _cuts:
		_draw_cut(cut)


## A thin blade of light that opens in a moment and closes slowly.
func _draw_cut(cut: Dictionary) -> void:
	var progress := float(cut["age"]) / CUT_LIFE
	var reach: float = cut["reach"] * minf(0.5 + progress * 3.0, 1.0)
	var wide: float = cut["wide"] * (1.0 - progress)
	_draw_blade(cut["at"], cut["way"], reach, wide, HEAT[2])
	_draw_blade(cut["at"], cut["way"], reach * 0.85, wide * 0.5, HEAT[0])


func _draw_blade(at: Vector2, way: Vector2, reach: float, wide: float, color: Color) -> void:
	if wide < 0.3:
		return
	var across := way.orthogonal() * wide
	draw_colored_polygon(PackedVector2Array([at - way * reach, at + across, at + way * reach, at - across]), color)


func _draw_crack(crack: Dictionary) -> void:
	var progress := float(crack["age"]) / CRACK_LIFE
	draw_set_transform(crack["at"])
	for line: PackedVector2Array in crack["lines"]:
		draw_polyline(line, Color(0.06, 0.02, 0.06, 1.0 - progress * progress), 2.0)
		draw_polyline(line, Color(HEAT[1].lerp(HEAT[3], minf(progress * 2.0, 1.0)), 1.0 - progress), 1.0)
	draw_set_transform(Vector2.ZERO)


## Pillars of red light that run along the floor, away from the sword.
func _draw_wave(wave: Dictionary) -> void:
	var age: int = wave["age"]
	for side: int in [-1, 1]:
		for i in 6:
			var own := (age - i * 2) / 12.0
			if own <= 0.0 or own >= 1.0:
				continue
			var tall := (34.0 - i * 4.0) * sin(own * PI)
			var x: float = wave["at"].x + side * (8.0 + i * 11.0)
			draw_rect(Rect2(x - 3, -tall, 6, tall), Color(HEAT[2], 0.85))
			draw_rect(Rect2(x - 1, -tall * 0.8, 2, tall * 0.8), HEAT[0])
