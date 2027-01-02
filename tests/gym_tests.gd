class_name GymTests
extends RefCounted
## The boxer zombie, the rival and the boxing moves of the Old Gym. Called by run_tests.gd.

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
		_a_weave_gets_behind_and_counters(side)
		_boxing_has_to_be_learned(side)
		_boxing_needs_bare_hands(side)
		_a_longer_charge_hits_harder(side)
	_the_chart_is_hidden_well()
	_every_spot_can_be_searched()
	_the_chart_opens_when_he_finds_it()
	_the_right_plates_lift_the_gate()
	_wrong_plates_fall_off()
	_he_lets_go_of_a_plate()
	_he_is_drawn_with_the_plate()
	_the_gate_stays_open_on_another_try()
	_the_gym_teaches_his_boxing()
	_the_gym_can_be_won()
	_the_doc_calls_after_daniel()
	_mashing_does_not_rush_a_scene()
	_level_one_leads_to_the_gym()
	_the_test_key_leads_to_daniel()
	_the_other_test_key_leads_to_the_gate()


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
		if run._waves_are_done and not run.gate.is_solved:
			_solve(run)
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


## The directions and buttons of each boxing move, one entry per tick.
func _box(arena: Arena, special: String, side: int, hold := 50) -> Array[String]:
	var started: Array[String] = []
	var note := func(move: Move) -> void: started.append(move.id)
	arena.hero.move_started.connect(note)
	var down := Vector2i(0, 1)
	match special:
		"slip":
			arena.step(InputFrame.create(down, ["parry"]))
		"body_hook":
			for direction: Vector2i in [down, down, Vector2i.ZERO, Vector2i.ZERO]:
				arena.step(InputFrame.create(direction))
			arena.step(InputFrame.create(down, ["attack_a"]))
		"haymaker":
			arena.step(InputFrame.create(Vector2i.ZERO, ["attack_a"]))
			for i in hold:
				arena.step(InputFrame.create(Vector2i.ZERO, [], ["attack_a"]))
	_wait(arena, 30)
	arena.hero.move_started.disconnect(note)
	return started


func _a_weave_gets_behind_and_counters(side: int) -> void:
	var arena := _arena(side)
	var boxer := arena.add_boxer(300.0 + 24.0 * side)
	boxer.facing = -side
	boxer._begin_attack(Zombie.State.GRAB_WINDUP)
	_wait(arena, Boxer.WINDUP_TICKS - 4)
	var slips := [0]
	arena.hero.slipped.connect(func(_at: Vector2) -> void: slips[0] += 1)
	arena.step(InputFrame.create(Vector2i(0, 1), ["parry"]))
	for i in 40:
		var pressed: Array[String] = []
		if i % 8 == 7:
			pressed.append("attack_a")
		arena.step(InputFrame.create(Vector2i.ZERO, pressed))
	_check.call(slips[0] == 1 and arena.hero.health == Hero.MAX_HEALTH, "the weave lets a punch go past (side %d)" % side)
	_check.call((arena.hero.position.x - boxer.position.x) * side > 0.0, "he comes up behind the boxer (side %d)" % side)
	_check.call(boxer.health < boxer.full_health, "the counter gets past the gloves (side %d)" % side)
	arena.free()


func _boxing_has_to_be_learned(side: int) -> void:
	for special: String in Skills.BOXING:
		for knows: bool in [false, true]:
			var arena := _arena(side)
			arena.hero.skills = Skills.new()
			if knows:
				arena.hero.skills.learn(special)
			_check.call((special in _box(arena, special, side)) == knows, "%s works only once it is learned (%s, side %d)" % [special, knows, side])
			arena.free()


func _boxing_needs_bare_hands(side: int) -> void:
	for special: String in Skills.BOXING:
		var arena := _arena(side)
		arena.hero.has_axe = true
		_check.call(special not in _box(arena, special, side), "no %s with the axe in his hands (side %d)" % [special, side])
		arena.free()


func _a_longer_charge_hits_harder(side: int) -> void:
	var damage: Array[int] = []
	for hold: int in [30, 60, 100]:
		var arena := _arena(side)
		damage.append(HeroMoves.named(_box(arena, "haymaker", side, hold)[-1]).hit.damage)
		arena.free()
	_check.call(damage[0] < damage[1] and damage[1] < damage[2], "holding longer hits harder (side %d), got %s" % [side, damage])


func _the_chart_is_hidden_well() -> void:
	var places := {}
	for luck in 80:
		var run := StreetRun.new(luck, Level.old_gym())
		var gate := run.gate
		var halves := gate.spots.filter(func(spot: GatePuzzle.Spot) -> bool: return spot.half != null)
		var asked := gate.hooks[0].answer + gate.hooks[1].answer
		if halves.size() != 2 or halves[0].half == halves[1].half or halves[1].x - halves[0].x < 250.0 or asked.size() != 4 or asked.any(func(plate: GatePuzzle.Plate) -> bool: return plate not in gate.plates or asked.count(plate) > 1):
			_check.call(false, "chart %d has two halves and asks for four plates" % luck)
		for spot in halves:
			places[spot.x] = true
		run.arena.free()
	_check.call(places.size() == GatePuzzle.FAR_SPOTS.size() + GatePuzzle.NEAR_SPOTS.size(), "the halves can be in every spot")


## In front of the gate, with every wave beaten.
func _at_the_gate() -> StreetRun:
	var run := StreetRun.new(5, Level.old_gym())
	_root.add_child(run.arena)
	run._waves_are_done = true
	run._has_thought = true
	run.wave_index = run.waves.size() - 1
	run._put_hero(900.0)
	run.step(InputFrame.new())
	return run


func _walk_to(run: StreetRun, x: float) -> void:
	for i in 1200:
		var gap := x - run.arena.hero.position.x
		if absf(gap) < 2.0:
			break
		run.step(InputFrame.create(Vector2i(int(signf(gap)), 0)))
	run.step(InputFrame.new())


func _press_take(run: StreetRun) -> void:
	run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
	run.step(InputFrame.new())


func _search(run: StreetRun, spot: GatePuzzle.Spot) -> void:
	_walk_to(run, spot.x)
	for i in GatePuzzle.SEARCH_TICKS:
		run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
	run.step(InputFrame.new())


func _hang_up(run: StreetRun, plate: GatePuzzle.Plate, hook: GatePuzzle.Hook) -> void:
	_walk_to(run, plate.x)
	_press_take(run)
	_walk_to(run, hook.x)
	_press_take(run)


func _without_zombies(run: StreetRun) -> void:
	for zombie in run.arena.zombies:
		zombie.free()
	run.arena.zombies.clear()


func _solve(run: StreetRun) -> void:
	for hook in run.gate.hooks:
		for plate in hook.answer:
			_hang_up(run, plate, hook)


func _every_spot_can_be_searched() -> void:
	var run := _at_the_gate()
	var gate := run.gate
	var found: Array[String] = []
	gate.found_half.connect(func(hook: GatePuzzle.Hook) -> void: found.append(hook.who))
	_check.call(gate.hint() == null and gate.clue() == "", "no hint at first")
	for i in GatePuzzle.HINT_TICKS:
		run.step(InputFrame.new())
	_check.call(gate.hint() != null and gate.hint().half != null, "after a while a missing half glints")
	for spot in gate.spots:
		_walk_to(run, spot.x)
		_check.call(gate.spot_in_reach() == spot, "he can reach the spot at %d" % spot.x)
		_search(run, spot)
		_check.call(spot.is_searched and gate.spot_in_reach() == null, "holding the button searches it, once")
		if found.size() == 1 and spot.half:
			var other: GatePuzzle.Spot = gate.spots.filter(func(one: GatePuzzle.Spot) -> bool: return one.half != null and one != spot)[0]
			_check.call(gate.clue() == other.clue, "the first half says where the other one is")
		_check.call(run.arena.zombies.size() == int(spot.hides_zombie), "only the two traps bring a zombie")
		_without_zombies(run)
	_check.call(found.size() == 2 and "ROOKIE" in found and "DANIEL" in found, "he finds both halves, got %s" % [found])
	_check.call(gate.hint() == null, "nothing is left to hint at")
	_check.call(gate.clue() == "", "no clue once he has both")
	run.arena.free()


func _the_right_plates_lift_the_gate() -> void:
	var run := _at_the_gate()
	for i in 400:
		run.step(InputFrame.create(Vector2i.RIGHT))
	_check.call(run.state == StreetRun.State.WALKING and run.arena.hero.position.x <= GatePuzzle.WALL, "the closed gate stops him")
	_solve(run)
	_check.call(run.gate.is_solved and run.gate.slips == 0 and run.arena.zombies.is_empty(), "the plates on the chart open it, and call nobody")
	for i in 300:
		run.step(InputFrame.create(Vector2i.RIGHT))
	_check.call(run.rival_entrance != null, "then he can walk to Daniel")
	run.arena.free()


func _wrong_plates_fall_off() -> void:
	var run := _at_the_gate()
	var gate := run.gate
	var mine := gate.hooks[0]
	var his := gate.hooks[1]
	_hang_up(run, his.answer[0], mine)
	_press_take(run)
	_check.call(gate.carried == his.answer[0] and mine.plates.is_empty(), "he can take a plate off the hook again")
	_press_take(run)
	_hang_up(run, mine.answer[0], mine)
	_check.call(gate.slips == 1 and mine.plates.is_empty() and gate.plates.size() == GatePuzzle.PLACES.size(), "the wrong plates fall off, and none is lost")
	_check.call(gate.plates.all(func(plate: GatePuzzle.Plate) -> bool: return plate.x == plate.home), "they are back where they were")
	_check.call(run.arena.zombies.size() == 2, "the noise brings two zombies, got %d" % run.arena.zombies.size())
	_without_zombies(run)
	_solve(run)
	_check.call(gate.is_solved, "it can still be solved after a mistake")
	run.arena.free()


func _he_lets_go_of_a_plate() -> void:
	for how: String in ["attack_a", "jump", "parry", "hurt"]:
		var run := _at_the_gate()
		_walk_to(run, run.gate.plates[0].x)
		_press_take(run)
		var from := run.arena.hero.position.x
		for i in 20:
			run.step(InputFrame.create(Vector2i.RIGHT))
		var carried := run.gate.carried
		_check.call(carried != null and run.arena.hero.position.x - from < 20 * Hero.WALK_SPEED * 0.8, "he walks slower with a plate")
		_check.call(run.arena.hero._cel in HeroMoves.carry_walk and run.arena.hero.carried_weight == carried.weight, "and not as if his arms were free")
		if how == "hurt":
			run.arena.hero.take_hit(5, -1, 2)
		else:
			run.step(InputFrame.create(Vector2i.ZERO, [how]))
		run.step(InputFrame.new())
		_check.call(run.gate.carried == null and carried in run.gate.plates and run.arena.hero.walk_share == 1.0, "%s makes him let go" % how)
		_check.call(run.arena.hero.carried_weight == 0 and run.arena.hero._cel.sheet != HeroMoves.CARRYING, "%s shows him without the plate" % how)
		run.arena.free()


## The fight waits while he reads it.
func _the_chart_opens_when_he_finds_it() -> void:
	var gym: Node2D = load("res://scenes/street.tscn").instantiate()
	gym.make_level = Level.old_gym
	gym._ready()
	var gate: GatePuzzle = gym.run.gate
	gate.hooks[1].has_chart = true
	gate.found_half.emit(gate.hooks[1])
	_check.call(gym._chart.visible, "the chart opens")
	var ticks: int = gym.run.ticks
	gym._physics_process(0.0)
	_check.call(gym.run.ticks == ticks, "the fight waits while he reads")
	gym.free()


func _the_gate_stays_open_on_another_try() -> void:
	var run := _at_the_gate()
	run.gate.open_now()
	run.retry_gear = Gear.of(run.arena.hero)
	var again := StreetRun.new(6, Level.old_gym())
	_root.add_child(again.arena)
	again.retry(run)
	_check.call(again.gate.is_open() and again.arena.right_wall > GatePuzzle.WALL, "losing to Daniel doesn't bring the puzzle back")
	again.arena.free()
	run.arena.free()


func _the_doc_calls_after_daniel() -> void:
	for skips: bool in [false, true]:
		var run := StreetRun.new(2, Level.old_gym())
		_root.add_child(run.arena)
		run.skip_to_chief()
		run._lock_in(run.level.length() - StreetRun.VIEW / 2.0)
		run._end_rival_entrance()
		run.rival.free()
		run.arena.zombies.clear()
		run.step(InputFrame.new())
		_check.call(run.phone_call != null and run.is_in_scene(), "the phone rings once Daniel is gone")
		var said: Array[String] = []
		run.phone_call.beat_started.connect(func(beat: String) -> void: said.append(beat))
		var ticks := 0
		while run.state == StreetRun.State.ENDING and ticks < PhoneCall.total_ticks() + 60:
			run.step(InputFrame.create(Vector2i.ZERO, [], ["jump"]) if skips and ticks > 0 else InputFrame.new())
			ticks += 1
		_check.call(run.state == StreetRun.State.WON and run.arena.hero.is_at_rest(), "the level ends after the call")
		if skips:
			_check.call(ticks < PhoneCall.total_ticks() / 2, "holding the button skips it, took %d" % ticks)
		else:
			_check.call(said.has("hospital") and said.has("book"), "the Doc says where he is, and the hero answers")
		run.arena.free()


## Buttons mashed on from the fight change nothing. A tap by itself goes on.
func _mashing_does_not_rush_a_scene() -> void:
	for gap: int in [3, 8, 15, 25, 0]:
		var run := StreetRun.new(2, Level.old_gym())
		_root.add_child(run.arena)
		var call := PhoneCall.new(run.arena.hero, 0.0)
		var ticks := 0
		var is_over := false
		while not is_over and ticks < PhoneCall.total_ticks() + 60:
			var presses: Array[String] = []
			if gap > 0 and ticks % gap == 0:
				presses.append("attack_a" if ticks % 2 == 0 else "jump")
			elif gap == 0 and call.beat_tick == StreetScene.READ_TICKS + 20:
				presses.append("attack_a")
			is_over = call.step(InputFrame.create(Vector2i.ZERO, presses))
			ticks += 1
		if gap > 0:
			_check.call(ticks >= PhoneCall.total_ticks(), "mashing every %d ticks doesn't rush the call, took %d" % [gap, ticks])
		else:
			_check.call(ticks < PhoneCall.total_ticks() - 400, "single taps go to the next line, took %d" % ticks)
		run.arena.free()


func _the_gym_teaches_his_boxing() -> void:
	var level := Level.old_gym()
	_check.call(level.lessons.values() == Skills.BOXING, "the gym teaches every boxing move")
	_check.call(not Skills.BOXING.any(func(special: String) -> bool: return special in level.skills.specials), "he starts the gym without them")
	var learned: Array[String] = []
	var run := StreetRun.new(3, level)
	_root.add_child(run.arena)
	run.lesson_learned.connect(learned.append)
	for wave in run.waves.size():
		run.arena.hero.position.x = run.waves[wave].center
		for i in 60 * 30:
			run.step(InputFrame.new())
			for zombie in run.arena.zombies:
				if zombie.can_be_hit() and zombie.is_alive():
					zombie.take_hit(HeroMoves.thrown_axe_hit, Zombie.MAX_HEALTH, 1)
			run.arena.hero.health = Hero.MAX_HEALTH
			if run.state != StreetRun.State.FIGHTING:
				break
	_check.call(learned == Skills.BOXING, "the first three waves teach one each, got %s" % [learned])
	var next := Hero.new()
	Gear.of(run.arena.hero).give_to(next)
	_check.call(Skills.BOXING.all(func(special: String) -> bool: return special in next.skills.specials), "he keeps them on another try and in the next level")
	next.free()
	run.arena.free()
	# The cards and the move list can show all of them.
	var gym: Node2D = load("res://scenes/street.tscn").instantiate()
	gym.make_level = Level.old_gym
	gym._ready()
	_check.call(gym._lessons.is_empty(), "the gym doesn't teach the basics again")
	gym._move_list.open(false, gym.run.arena.hero.skills, gym.run.level)
	for id: String in ["slip", "ghost_counter", "knockout"]:
		_check.call(gym._move_list._missing(id) != "", "the move list covers %s until he learns it" % id)
	_check.call(gym._move_list._wave_for("haymaker") == "Learn it after wave 3", "the cover says when he learns it")
	gym.free()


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


func _the_other_test_key_leads_to_the_gate() -> void:
	var gym: Node2D = load("res://scenes/street.tscn").instantiate()
	gym.make_level = Level.old_gym
	gym.starts_at_gate = true
	gym._ready()
	var run: StreetRun = gym.run
	for i in 120:
		run.step(InputFrame.create(Vector2i.RIGHT, []))
	_check.call(run.gate.is_on and not run.gate.is_solved and run.state == StreetRun.State.WALKING, "the test key leads to the closed gate")
	_check.call("haymaker" in run.arena.hero.skills.specials, "he knows what the waves taught him")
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


func _he_is_drawn_with_the_plate() -> void:
	var run := _at_the_gate()
	var hero := run.arena.hero
	_walk_to(run, run.gate.plates[0].x)
	_press_take(run)
	_check.call(hero._cel in HeroMoves.lift_plate or hero._cel in HeroMoves.carry_idle, "he bends down for it")
	for i in 40:
		run.step(InputFrame.new())
	_check.call(hero._cel in HeroMoves.carry_idle, "then stands with it in his arms")
	for cel: Cel in HeroMoves.carry_walk + HeroMoves.carry_idle + HeroMoves.carry_low + HeroMoves.lift_plate + HeroMoves.unhang_plate + HeroMoves.hang_plate:
		_check.call(HeroMoves.PLATE_AT.has(Vector2i(cel.row, cel.column)), "the plate has a place in drawing %d, %d" % [cel.row, cel.column])
	hero.put_down(true)
	run.step(InputFrame.new())
	_check.call(hero._cel in HeroMoves.hang_plate, "he reaches up to the hook")
	run.step(InputFrame.create(Vector2i.RIGHT))
	_check.call(hero._cel in HeroMoves.run, "and can run off at once")
	run.arena.free()
