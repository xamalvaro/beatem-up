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
		_the_rival_parries_a_move_he_knows(side)
		_he_forgets_when_the_hero_mixes(side)
		_big_moves_need_an_opening(side)
		_a_parry_only_staggers_him(side)
		_only_a_parry_stops_the_spikes(side)
		_his_fist_gets_stuck(side)
		_he_finishes_a_punch_up_close(side)
	_the_gym_can_be_won()
	_level_one_leads_to_the_gym()
	_the_test_key_leads_to_daniel()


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


func _the_rival_parries_a_move_he_knows(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	for i in Rival.KNOWN_AFTER:
		_check.call(_land(arena, "jab", rival, side), "the first jabs hit him")
	_check.call(", ".join(rival.known_moves()) == "Jab", "he knows the jab now")
	var health := rival.health
	_check.call(not _land(arena, "jab", rival, side), "he parries the next jab")
	_check.call(rival.health == health and rival.state == Zombie.State.SWAT, "the parried jab does nothing")
	_check.call(arena.hero.state == Hero.State.RECOIL and arena.hero.health == Hero.MAX_HEALTH, "the hero is thrown back, unhurt")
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


func _a_parry_only_staggers_him(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	for i in Rival.KNOWN_AFTER + 1:
		_land(arena, "jab", rival, side)
	for i in Rival.SWAT_TICKS + 40:
		var presses: Array[String] = []
		if rival.state == Zombie.State.COUNTER and rival._windup_ticks() - rival._state_tick == 3:
			presses.append("parry")
		arena.step(InputFrame.create(Vector2i.ZERO, presses))
	_check.call(not rival.is_open and arena.hero.health == Hero.MAX_HEALTH, "a parried counter doesn't leave him open")
	_check.call(rival.known_moves().is_empty(), "and he forgets what he knew")
	arena.free()
	arena = _arena(side)
	rival = _rival(arena, side)
	rival.get_parried(side)
	_check.call(rival.state == Zombie.State.STUNNED, "he staggers")
	for i in Rival.KNOWN_AFTER + 1:
		_check.call(_land(arena, "jab", rival, side), "he can't parry while he staggers")
	arena.free()
	arena = _arena(side)
	rival = _rival(arena, side)
	rival.get_parried(side)
	_wait(arena, Rival.STAGGER + Hero.PARRY_FREEZE + 3)
	_check.call(rival.state != Zombie.State.STUNNED, "and it's over soon")
	arena.free()


## Jumping, standing off and standing close all get him hurt. A parry doesn't.
func _only_a_parry_stops_the_spikes(side: int) -> void:
	for gap: float in [20.0, 60.0, 150.0]:
		for answer: String in ["", "jump", "parry"]:
			var arena := _arena(side)
			var rival := _rival(arena, side)
			rival.position.x = arena.hero.position.x + gap * side
			rival._enter(Zombie.State.QUAKE)
			var has_answered := false
			for i in Rival.QUAKE_WARNING + 90:
				var presses: Array[String] = []
				var near := not arena.spikes.is_empty() and absf(arena.spikes[0].front - arena.hero.position.x) < 24.0 if gap > 50.0 else rival._state_tick == Rival.QUAKE_WARNING + Rival.QUAKE_FALL - 4
				if answer == "jump":
					near = rival._state_tick == Rival.QUAKE_WARNING + Rival.QUAKE_FALL - 14 + int(maxf(gap - 30.0, 0.0) / SpikeWave.SPEED)
				if near and answer != "" and not has_answered:
					presses.append(answer)
					has_answered = true
				arena.step(InputFrame.create(Vector2i.ZERO, presses))
			_check.call((arena.hero.health == Hero.MAX_HEALTH) == (answer == "parry"), "spikes from %d away against '%s'" % [gap, answer])
			arena.free()


func _his_fist_gets_stuck(side: int) -> void:
	var arena := _arena(side)
	var rival := _rival(arena, side)
	rival._enter(Zombie.State.QUAKE)
	_land(arena, "jab", rival, side)
	_check.call(rival.state == Zombie.State.QUAKE, "a hit doesn't stop the earthquake")
	_wait(arena, Rival.QUAKE_WARNING + Rival.QUAKE_FALL + 12)
	_check.call(rival.is_open, "his fist is stuck and he is open")
	_wait(arena, Rival.OPEN_TICKS + Rival.QUAKE_RETURN + 30)
	_check.call(not rival.is_open and rival.state != Zombie.State.QUAKE, "he pulls it out")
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
	var scenes: Array[RivalEntrance] = []
	run.rival_entrance_started.connect(scenes.append)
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
	_check.call(scenes.size() == 1, "Daniel talks before the fight")
	for wave in run.waves:
		_check.call(wave.arrivals.any(func(one: Wave.Arrival) -> bool: return one.spits) and wave.arrivals.any(func(one: Wave.Arrival) -> bool: return not one.spits and not one.boxes), "every wave has Spitters and common zombies too")
	run.arena.free()


func _level_one_leads_to_the_gym() -> void:
	var street: Node2D = load("res://scenes/street.tscn").instantiate()
	street._ready()
	street._lessons.clear()
	var brought: Array = []
	street.went_on.connect(func(gear: Gear, points: int) -> void: brought.append_array([gear, points]))
	street.run.arena.hero.wear(Hero.JACKET)
	street.run.arena.hero.bag_bullets = 7
	street.run.arena.hero.skills.learn("shove")
	street.run.pot.points = 1234
	street.run._end(StreetRun.State.WON)
	street._ended_for = street.RESTART_DELAY
	street._button_pressed = true
	street._physics_process(0.0)
	_check.call(brought.size() == 2, "winning level 1 goes on")
	street.free()
	var gym: Node2D = load("res://scenes/street.tscn").instantiate()
	gym.make_level = Level.old_gym
	gym.start_gear = brought[0]
	gym.start_points = brought[1]
	gym._ready()
	for again: bool in [false, true]:
		if again:
			gym._start_run()
		var hero: Hero = gym.run.arena.hero
		_check.call(hero.armor == [Hero.JACKET] and hero.bag_bullets == 7 and gym.run.pot.points == 1234, "he brings his things and points")
		_check.call("shove" in hero.skills.specials and hero.health == Hero.MAX_HEALTH, "he still knows his specials, and is well again")
	_check.call(not gym._move_list.visible, "the gym starts without the move list")
	gym.free()


func _the_test_key_leads_to_daniel() -> void:
	var gym: Node2D = load("res://scenes/street.tscn").instantiate()
	gym.make_level = Level.old_gym
	gym.starts_at_boss = true
	gym._ready()
	var run: StreetRun = gym.run
	for i in 240:
		run.step(InputFrame.create(Vector2i.RIGHT, []))
	_check.call(run.rival_entrance != null, "the test key leads to Daniel's scene")
	gym.free()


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
