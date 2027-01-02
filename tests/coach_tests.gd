class_name CoachTests
extends RefCounted
## The boxer: his chains, his specials, the KO Meter and its three knockouts.

const CHAINS: Dictionary[String, Array] = {
	"jab, cross, rip": ["attack_a", "attack_a", "attack_a", "coach_rip"],
	"jab, cross, turning hook": ["attack_a", "attack_a", "attack_b", "coach_turn"],
	"jab, body hook, turning hook": ["attack_a", "attack_b", "attack_b", "coach_turn"],
	"body hook, turning hook, hammer": ["attack_b", "attack_b", "attack_b", "coach_hammer"],
	"body hook, cross, rip": ["attack_b", "attack_a", "attack_a", "coach_rip"],
	"body hook, turning hook, rip": ["attack_b", "attack_b", "attack_a", "coach_rip"]}
## Motion, button, special, knockout. Forward is 1.
const SPECIALS: Array[Array] = [
	[[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "attack_a", "coach_uppercut", "ko_uppercut"],
	[[Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)], "attack_a", "coach_charge", "ko_charge"],
	[[Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)], "attack_b", "coach_haymaker", "ko_haymaker"]]

var _root: Node
var _check: Callable


func _init(root: Node, check: Callable) -> void:
	_root = root
	_check = check


func run() -> void:
	for side: int in [-1, 1]:
		for chain in CHAINS:
			_chain_connects(side, chain)
		_low_punches_connect(side)
		for special in SPECIALS:
			_special_comes_out(side, special)
			_full_meter_knocks_out(side, special)
		_parry_fills_it(side)
		_haymaker_goes_through_a_blow(side)
		_air_punch_is_weak(side)
	_loose_and_stale_hits_add_nothing()
	_blows_fill_it()
	_a_miss_costs_half()
	_gloves_cost_everything()
	_gear_keeps_them()
	_bosses_lose_a_share()
	_he_sits_only_in_the_gym()
	for kind: CoachScene.Kind in [CoachScene.Kind.TEN_COUNT, CoachScene.Kind.MORNING_RUN]:
		for skips: bool in [false, true]:
			_scene_makes_him_a_boxer(kind, skips)


func _arena(side: int, distance := 20.0) -> Arena:
	var arena := Arena.new()
	_root.add_child(arena)
	arena.left_wall = 0.0
	arena.right_wall = 900.0
	arena.hero.position.x = 450.0
	arena.hero.facing = side
	arena.hero.take_coach_gloves()
	if distance > 0.0:
		var zombie := arena.add_zombie(450.0 + distance * side)
		zombie.attack_delay = 99999
		zombie.facing = -side
		zombie.on_street = true
	return arena


func _wait(arena: Arena, ticks: int) -> void:
	for i in ticks:
		arena.step(InputFrame.new())


func _until_free(arena: Arena) -> void:
	for i in 200:
		arena.step(InputFrame.new())
		if arena.hero.state == Hero.State.FREE and arena.hero.hitstop == 0:
			return


func _enter_special(arena: Arena, side: int, special: Array) -> void:
	for way: Vector2i in special[0]:
		for i in 2:
			arena.step(InputFrame.create(Vector2i(way.x * side, way.y)))
	var last: Vector2i = special[0].back()
	arena.step(InputFrame.create(Vector2i(last.x * side, last.y), [special[1]]))


func _chain_connects(side: int, chain: String) -> void:
	var arena := _arena(side)
	var landed: Array[int] = []
	var ids: Array[String] = []
	arena.hit_landed.connect(func(_at: Vector2, hit: Hit) -> void: landed.append(hit.damage))
	arena.hero.move_started.connect(func(move: Move) -> void: ids.append(move.id))
	for button: String in CHAINS[chain].slice(0, 3):
		var before := landed.size()
		arena.step(InputFrame.create(Vector2i.ZERO, [button]))
		for i in 40:
			if landed.size() > before:
				break
			arena.step(InputFrame.new())
	_check.call(landed.size() == 3 and ids.back() == CHAINS[chain][3], "%s connects (side %d): %s" % [chain, side, ids])
	_check.call(is_equal_approx(arena.hero.ko, CoachMoves.KO_FOR_CHAIN[1] + CoachMoves.KO_FOR_CHAIN[2]), "and %s fills the meter a little (%.0f)" % [chain, arena.hero.ko])
	arena.free()


func _low_punches_connect(side: int) -> void:
	for button: String in ["attack_a", "attack_b"]:
		var arena := _arena(side)
		arena.step(InputFrame.create(Vector2i.DOWN, [button]))
		_wait(arena, 20)
		_check.call(arena.zombies[0].health < arena.zombies[0].full_health, "the low %s connects (side %d)" % [button, side])
		arena.free()


func _special_comes_out(side: int, special: Array) -> void:
	var arena := _arena(side, 24.0)
	_enter_special(arena, side, special)
	_check.call(arena.hero.move != null and arena.hero.move.id == special[2], "%s comes out (side %d)" % [special[2], side])
	_wait(arena, 60)
	_check.call(arena.zombies[0].health < arena.zombies[0].full_health, "%s connects (side %d)" % [special[2], side])
	_check.call(arena.hero.ko == CoachMoves.KO_FOR_SPECIAL, "%s fills the meter a little" % special[2])
	arena.free()


func _full_meter_knocks_out(side: int, special: Array) -> void:
	var arena := _arena(side, 24.0)
	var behind := arena.add_zombie(450.0 + 34.0 * side)
	behind.attack_delay = 99999
	behind.on_street = true
	arena.hero._fill_ko(CoachMoves.KO_FULL)
	_enter_special(arena, side, special)
	_check.call(arena.hero.move != null and arena.hero.move.id == special[3], "a full meter turns it into %s (side %d)" % [special[3], side])
	_check.call(arena.hero.ko == 0.0, "%s empties the meter" % special[3])
	var first := arena.zombies[0]
	var alive := [true, true]
	for i in 160:
		arena.step(InputFrame.new())
		alive = [is_instance_valid(first) and first.is_alive(), is_instance_valid(behind) and behind.is_alive()]
		if alive == [false, false]:
			break
	_check.call(alive == [false, false], "%s knocks out everyone it reaches (side %d)" % [special[3], side])
	_check.call(arena.hero.ko == 0.0, "and a knockout doesn't refill the meter")
	arena.free()


func _parry_fills_it(side: int) -> void:
	var arena := _arena(side, 12.0)
	arena.step(InputFrame.create(Vector2i.ZERO, ["parry"]))
	_wait(arena, 3)
	arena.zombies[0]._enter(Zombie.State.LUNGE)
	arena.zombies[0].hitstop = 0
	arena.step(InputFrame.new())
	_check.call(arena.hero.state == Hero.State.PARRIED and arena.hero.ko == CoachMoves.KO_FOR_PARRY, "a parry fills the meter (side %d)" % side)
	arena.free()


func _haymaker_goes_through_a_blow(side: int) -> void:
	for is_full: bool in [false, true]:
		var arena := _arena(side, 24.0)
		if is_full:
			arena.hero._fill_ko(CoachMoves.KO_FULL)
		_enter_special(arena, side, SPECIALS[2])
		_wait(arena, 10)
		arena.hero.take_hit(10, side * -1, 4)
		_check.call(arena.hero.state == Hero.State.ATTACK and arena.hero.health == Hero.MAX_HEALTH - 10, "a blow hurts but doesn't stop the haymaker (full %s, side %d)" % [is_full, side])
		_check.call(not arena.hero.get_grabbed(arena.zombies[0]), "nobody grabs him out of it")
		_wait(arena, 70)
		_check.call(not is_instance_valid(arena.zombies[0]) or arena.zombies[0].health < arena.zombies[0].full_health, "and it still lands")
		arena.free()


func _air_punch_is_weak(side: int) -> void:
	var arena := _arena(side, 22.0)
	arena.step(InputFrame.create(Vector2i(side, 0), ["jump"]))
	_wait(arena, 12)
	arena.step(InputFrame.create(Vector2i(side, 0), ["attack_a"]))
	_check.call(arena.hero.move != null and arena.hero.move.id == CoachMoves.IN_AIR, "he punches in the air (side %d)" % side)
	_until_free(arena)
	_check.call(arena.zombies[0].is_alive(), "and it doesn't kill")
	arena.free()


func _loose_and_stale_hits_add_nothing() -> void:
	for button: String in ["attack_a", "attack_b"]:
		var arena := _arena(1)
		arena.zombies[0].fights_back = false
		for i in 12:
			arena.zombies[0].position.x = arena.hero.position.x + 20.0
			arena.zombies[0].health = arena.zombies[0].full_health
			arena.step(InputFrame.create(Vector2i.ZERO, [button]))
			_wait(arena, 60)
		_check.call(arena.hero.ko == 0.0, "loose hits with %s never fill the meter (%.0f)" % [button, arena.hero.ko])
		arena.free()


func _blows_fill_it() -> void:
	var arena := _arena(1, 0.0)
	arena.hero.take_hit(20, -1, 4)
	_check.call(is_equal_approx(arena.hero.ko, 20 * CoachMoves.KO_FOR_DAMAGE), "a blow he takes fills the meter")
	arena.free()


func _a_miss_costs_half() -> void:
	var arena := _arena(1, 0.0)
	arena.hero._fill_ko(CoachMoves.KO_FULL)
	_enter_special(arena, 1, SPECIALS[0])
	_until_free(arena)
	_check.call(arena.hero.ko == CoachMoves.KO_AFTER_MISS, "a knockout that hits nobody costs half (%.0f)" % arena.hero.ko)
	arena.free()


func _gloves_cost_everything() -> void:
	var arena := _arena(1, 0.0)
	var hero := arena.hero
	hero.wear(Hero.JACKET)
	_check.call(hero.armor.is_empty() and hero.weapons().is_empty() and not hero.has_axe, "no armor and no weapons with the coach's gloves")
	arena.free()


func _gear_keeps_them() -> void:
	var arena := _arena(1, 0.0)
	var other := _arena(1, 0.0)
	other.hero.has_coach = false
	Gear.of(arena.hero).give_to(other.hero)
	_check.call(other.hero.has_coach, "he is still the boxer on another try")
	arena.free()
	other.free()


func _bosses_lose_a_share() -> void:
	for is_chief: bool in [true, false]:
		var arena := _arena(1, 0.0)
		var boss: Zombie = arena.add_chief(470.0) if is_chief else arena.add_rival(470.0)
		boss.fights_back = false
		boss.on_street = true
		arena.hero._fill_ko(CoachMoves.KO_FULL)
		_enter_special(arena, 1, SPECIALS[0])
		_wait(arena, 30)
		_check.call(boss.is_alive() and boss.health < boss.full_health, "a knockout hurts the %s, and doesn't kill him" % ("Chief" if is_chief else "rival"))
		arena.free()


func _he_sits_only_in_the_gym() -> void:
	var found := 0
	var runs := 0
	for luck in 600:
		for room in Room.open_gym(RandomNumberGenerator.new()):
			var chance := RandomNumberGenerator.new()
			chance.seed = hash([luck, room.id])
			room.roll_coach(chance)
			if room.has_coach:
				found += 1
				runs += int(room.coach_scene == CoachScene.Kind.MORNING_RUN)
				_check.call(not room.has_slots and not room.has_ambush, "nothing disturbs the coach")
	_check.call(found > 5 and found < 40, "the coach is rare (%d of 1800)" % found)
	_check.call(runs > 0 and runs < found, "both scenes turn up (%d of %d are runs)" % [runs, found])
	_check.call(Room.COACH_AT.size() == 3, "and has a bench in every gym room")


func _scene_makes_him_a_boxer(kind: CoachScene.Kind, skips: bool) -> void:
	var run := StreetRun.new(9, Level.old_gym())
	_root.add_child(run.arena)
	run.skip_to_coach(kind)
	var hero := run.arena.hero
	hero.lose_health(40)
	run._put_hero(run.visit.coach_x() - 20.0)
	run.step(InputFrame.new())
	_check.call(run.visit.can_meet_coach() and hero.has_axe, "he can talk to the coach")
	run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
	_check.call(run.is_in_scene(), "the scene starts (kind %d)" % kind)
	var ticks := 0
	while run.is_in_scene() and ticks < 3000:
		var held: Array[String] = []
		if skips and ticks > 40:
			held.append("attack_a")
		run.step(InputFrame.create(Vector2i.ZERO, [], held))
		ticks += 1
	_check.call(not run.is_in_scene() and (ticks < 300 if skips else ticks >= CoachScene.length_of(kind)), "it ends (kind %d, skipped %s, %d ticks)" % [kind, skips, ticks])
	_check.call(hero.has_coach and not hero.has_axe and hero.armor.is_empty() and hero.health == Hero.MAX_HEALTH, "and he is a healthy boxer with nothing else (kind %d, skipped %s)" % [kind, skips])
	_check.call(run.visit != null and run.visit.room.has_coach and not run.visit.can_meet_coach(), "the coach stays, and has no second pair")
	run.step(InputFrame.create(Vector2i.ZERO, ["attack_a"]))
	_check.call(hero.move != null and hero.move.id == "coach_jab", "his fists work right away")
	run.arena.free()
