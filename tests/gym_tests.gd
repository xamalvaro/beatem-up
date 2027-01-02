class_name GymTests
extends RefCounted
## The boxer zombie and the rival of the Old Gym. Called by run_tests.gd.

var _root: Node
var _check: Callable


func _init(root: Node, check: Callable) -> void:
	_root = root
	_check = check


func run() -> void:
	for side: int in [1, -1]:
		_gloves_stop_punches(side)
		_gloves_do_not_stop_the_rest(side)
		_a_boxer_punches_and_can_be_parried(side)
		_the_rival_slips_a_move_he_knows(side)
		_he_forgets_when_the_hero_mixes(side)
		_big_moves_need_an_opening(side)
		_a_parried_counter_opens_him(side)
		_he_finishes_a_punch_up_close(side)
	_the_gym_can_be_won()


func _gloves_stop_punches(side: int) -> void:
	var arena := _arena(side)
	var boxer := arena.add_boxer(300.0 + 20.0 * side)
	boxer.facing = -side
	_check.call(not _land(arena, "jab", boxer, side) or boxer.health == boxer.full_health, "a jab bounces off his gloves")
	boxer.facing = side
	_land(arena, "jab", boxer, side)
	_check.call(boxer.health < boxer.full_health, "a jab from behind hurts him")
	arena.free()


func _gloves_do_not_stop_the_rest(side: int) -> void:
	for id: String in ["low_kick", "front_kick", "sweep", "shove", "uppercut", "axe_chop"]:
		var arena := _arena(side)
		var boxer := arena.add_boxer(300.0 + 20.0 * side)
		boxer.facing = -side
		_land(arena, id, boxer, side)
		_check.call(boxer.health < boxer.full_health, "%s gets past his gloves" % id)
		arena.free()


func _a_boxer_punches_and_can_be_parried(side: int) -> void:
	for parries: bool in [false, true]:
		var arena := _arena(side)
		var boxer := arena.add_boxer(300.0 + 24.0 * side)
		boxer.facing = -side
		boxer._begin_attack(Zombie.State.GRAB_WINDUP)
		for i in 45:
			var presses: Array[String] = []
			if parries and i == Boxer.WINDUP_TICKS - 2:
				presses.append("parry")
			arena.step(InputFrame.create(Vector2i.ZERO, presses))
		_check.call((arena.hero.health == Hero.MAX_HEALTH) == parries, "his punch lands unless it is parried")
		arena.free()


func _the_rival_slips_a_move_he_knows(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	for i in Rival.KNOWN_AFTER:
		_check.call(_land(arena, "jab", rival, side), "the first jabs hit him")
	_check.call(", ".join(rival.known_moves()) == "Jab", "he knows the jab now")
	var health := rival.health
	_check.call(not _land(arena, "jab", rival, side), "he slips the next jab")
	_check.call(rival.health == health and rival.state == Zombie.State.SLIP, "the slipped jab does nothing")
	_wait(arena, 60)
	_check.call(arena.hero.health < Hero.MAX_HEALTH, "his counter lands")
	arena.free()


func _he_forgets_when_the_hero_mixes(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	for id: String in ["jab", "jab", "cross", "low_kick", "front_kick", "sweep", "shove", "uppercut"]:
		rival.state = Zombie.State.IDLE
		_land(arena, id, rival, side)
	_check.call(rival.known_moves().is_empty(), "other moves push the jab out of his memory")
	arena.free()


func _big_moves_need_an_opening(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	_check.call(not _land(arena, "flying_kick", rival, side), "he sees a flying kick coming")
	rival.is_open = true
	rival.state = Zombie.State.STUNNED
	_land(arena, "flying_kick", rival, side)
	_check.call(rival.full_health - rival.health == ceili(rival.full_health * Rival.KILLING_SHARE), "open, it takes an eighth of his health")
	arena.free()


func _a_parried_counter_opens_him(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	for i in Rival.KNOWN_AFTER + 1:
		_land(arena, "jab", rival, side)
	for i in Rival.SLIP_TICKS + 30:
		var presses: Array[String] = []
		if rival.state == Zombie.State.COUNTER and rival._windup_ticks() - rival._state_tick == 3:
			presses.append("parry")
		arena.step(InputFrame.create(Vector2i.ZERO, presses))
	_check.call(rival.is_open and arena.hero.health == Hero.MAX_HEALTH, "a parried counter leaves him open")
	_check.call(rival.known_moves().is_empty(), "and he forgets what he knew")
	_wait(arena, Rival.OPEN_TICKS + 30)
	_check.call(not rival.is_open, "he gets over it")
	arena.free()


## He once stood frozen after a punch thrown with the hero right against him.
func _he_finishes_a_punch_up_close(side: int) -> void:
	for state in Rival.PUNCHES:
		var arena := _arena(side)
		var rival := _rival(arena, side)
		rival.position.x = arena.hero.position.x + 12.0 * side
		rival._enter(state)
		_wait(arena, 90)
		_check.call(rival.state != state or rival._state_tick < 80, "he finishes punch %d up close" % state)
		arena.free()


func _the_gym_can_be_won() -> void:
	var run := StreetRun.new(1, Level.old_gym())
	_root.add_child(run.arena)
	var boxers := 0
	var right := InputFrame.create(Vector2i.RIGHT, [])
	for i in 60 * 120:
		run.step(right)
		run.arena.hero.health = Hero.MAX_HEALTH
		for zombie in run.arena.zombies:
			if zombie.in_view and zombie.is_alive():
				boxers += int(zombie is Boxer)
				zombie.health = 0
				zombie._enter(Zombie.State.DYING)
		if run.state == StreetRun.State.WON:
			break
	_check.call(run.state == StreetRun.State.WON and run.rival != null, "the gym leads to the rival and ends after him")
	_check.call(boxers == 10, "every boxer arrives")
	for wave in run.waves:
		_check.call(wave.arrivals.any(func(one: Wave.Arrival) -> bool: return one.spits) and wave.arrivals.any(func(one: Wave.Arrival) -> bool: return not one.spits and not one.boxes), "every wave has Spitters and common zombies too")
	run.arena.free()


func _arena(side: int) -> Arena:
	var arena := Arena.new()
	_root.add_child(arena)
	arena.left_wall = -1000.0
	arena.right_wall = 2000.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	return arena


func _rival(arena: Arena, side: int) -> Rival:
	var rival := arena.add_rival(300.0 + 24.0 * side)
	rival.facing = -side
	return rival


## Hits with a move directly. Returns false if it was slipped.
func _land(arena: Arena, id: String, zombie: Zombie, side: int) -> bool:
	return arena._apply(HeroMoves.named(id).hit, zombie, side)


func _wait(arena: Arena, ticks: int) -> void:
	for i in ticks:
		arena.step(InputFrame.create(Vector2i.ZERO, []))
