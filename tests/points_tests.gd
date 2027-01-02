class_name PointsTests
extends RefCounted
## The combo pot, the slot machine and the Hydro ray. Called by run_tests.gd.

var _root: Node
var _check: Callable


func _init(root: Node, check: Callable) -> void:
	_root = root
	_check = check


func run() -> void:
	for side: int in [1, -1]:
		_a_combo_fills_the_pot(side)
		_a_finisher_doubles_the_pot(side)
		_getting_hit_loses_the_pot(side)
		_the_ray_washes_a_line_away(side)
		_the_ray_works_at_every_angle(side)
		_the_ray_is_thrown_away_empty(side)
		_the_ray_does_not_kill_the_chief(side)
	_the_ray_lies_in_his_bag()
	_one_slot_machine_per_block()
	_the_chances_are_the_real_ones()
	_the_reels_show_what_he_won()
	_every_prize_arrives()
	_armor_he_has_is_paid_back()
	_three_heads_bring_an_ambush()
	_spins_cost_points()
	_the_machine_opens_and_closes()
	_dante_cannot_play()
	_mashing_at_the_machine_never_locks_up()
	_another_try_gives_the_points_back()


func _a_combo_fills_the_pot(side: int) -> void:
	var arena := _arena(side, [22.0])
	arena.zombies[0].fights_back = false
	var pot := ComboPot.new(arena)
	var filled := 0
	for i in 200:
		_step(arena, pot, side, "a" if i in [0, 20] else "")
		filled = maxi(filled, pot.pot)
	_check.call(filled == 30, "two hits put 10 and 20 in the pot (side %d), %d" % [side, filled])
	_check.call(pot.points == 15 and pot.pot == 0, "a dropped combo pays half (side %d), %d" % [side, pot.points])


func _a_finisher_doubles_the_pot(side: int) -> void:
	var arena := _arena(side, [22.0])
	arena.zombies[0].fights_back = false
	var pot := ComboPot.new(arena)
	var ends: Array = []
	pot.banked.connect(func(was: int, points: int, how: ComboPot.Ending) -> void: ends.append([was, points, how]))
	var script := {0: "a", 14: "a", 40: "a"}
	for i in 260:
		var direction := Vector2i.ZERO
		if i in range(30, 33):
			direction = Vector2i(side, 0)
		elif i in range(33, 36):
			direction = Vector2i(0, 1)
		elif i in range(36, 41):
			direction = Vector2i(side, 1)
		_step(arena, pot, side, script.get(i, ""), direction)
	var paid: bool = ends.size() == 1 and ends[0][2] == ComboPot.Ending.FINISHER and ends[0][1] == ends[0][0] * 2
	_check.call(paid and pot.points == ends[0][1], "a finisher pays double (side %d), %s" % [side, ends])


func _getting_hit_loses_the_pot(side: int) -> void:
	var arena := _arena(side, [22.0])
	arena.zombies[0].fights_back = false
	var pot := ComboPot.new(arena)
	for i in 12:
		_step(arena, pot, side, "a" if i == 0 else "")
	var was := pot.pot
	arena.hero_hurt.emit(arena.hero.position)
	_check.call(was > 0 and pot.pot == 0 and pot.points == 0, "getting hit loses the pot (side %d)" % side)


func _the_ray_washes_a_line_away(side: int) -> void:
	for gap: float in [14.0, 60.0]:
		var arena := _arena(side, [gap, gap + 40.0, gap + 80.0])
		var behind := arena.add_zombie(300.0 - 60.0 * side)
		behind.fights_back = false
		var pot := ComboPot.new(arena)
		_give_ray(arena)
		_shoot(arena, side, 0, pot)
		for i in 120:
			_step(arena, pot, side, "")
		_check.call(arena.zombies == [behind] and behind.health == Zombie.MAX_HEALTH, "one shot washes away the line in front, from %.0f (side %d)" % [gap, side])
		_check.call(arena.is_quiet() == false and arena.water_shots.is_empty(), "the rings end (side %d)" % side)
		_check.call(pot.points == 30, "three kills with one shot are one combo (side %d), %d" % [side, pot.points])
		arena.free()


func _the_ray_works_at_every_angle(side: int) -> void:
	for step in range(Gun.LOWEST, Gun.HIGHEST + 1):
		var arena := _arena(side, [])
		_give_ray(arena)
		_shoot(arena, side, step)
		_check.call(arena.water_shots.size() == 1 and arena.hero.gun.bullets == 9, "the ray shoots at step %d (side %d)" % [step, side])
		for i in 120:
			arena.step(InputFrame.new())
		_check.call(arena.water_shots.is_empty(), "and its rings end at step %d (side %d)" % [step, side])
		arena.free()
	var walled := _arena(side, [70.0])
	walled.left_wall = 288.0
	walled.right_wall = 312.0 + 100.0 * maxi(side, 0)
	walled.left_wall -= 100.0 * maxi(-side, 0)
	_give_ray(walled)
	_shoot(walled, side, 0)
	for i in 120:
		walled.step(InputFrame.new())
	_check.call(walled.zombies.is_empty(), "the ray works with his back to the wall (side %d)" % side)


func _the_ray_is_thrown_away_empty(side: int) -> void:
	var arena := _arena(side, [])
	_give_ray(arena)
	arena.hero.bag_bullets = 20
	arena.hero.gun.bullets = 1
	_shoot(arena, side, 0)
	for i in 60:
		arena.step(InputFrame.create(Vector2i.ZERO, [], ["shoot"]))
	_check.call(arena.hero.gun == null and arena.hero.bag_bullets == 20 and arena.hero.state == Hero.State.FREE, "an empty ray is gone, and takes no bullets (side %d)" % side)


func _the_ray_does_not_kill_the_chief(side: int) -> void:
	var arena := _arena(side, [])
	arena.left_wall = 0.0
	arena.right_wall = 600.0
	var chief := arena.add_chief(300.0 + 60.0 * side)
	var full := chief.health
	_give_ray(arena)
	_shoot(arena, side, 0)
	for i in 30:
		arena.step(InputFrame.new())
	_check.call(chief.health == full and not chief.is_washed, "the ray bounces off the Chief (side %d)" % side)
	chief._enter(Zombie.State.STUNNED)
	chief.health = 1
	arena._apply(Gun.ray().hit, chief, side)
	_check.call(not chief.is_washed and not chief.is_gone(), "and never washes him away (side %d)" % side)


func _the_ray_lies_in_his_bag() -> void:
	var hero := Hero.new()
	hero._take(CarriedWeapon.of_gun(Gun.handgun()))
	hero._take(CarriedWeapon.of_gun(Gun.ray()))
	_check.call(hero.weapons().size() == 2 and not hero.weapons()[0].is_big(), "the ray is a small weapon")
	_check.call(HeroMoves.drawing_steps(hero.weapons()[0]).size() == 4, "the ray has its own drawing steps")
	_check.call("ray" in BagScreen.HELP, "the bag explains the ray")
	hero.free()


func _one_slot_machine_per_block() -> void:
	var seen: Dictionary = {}
	for luck in 200:
		var run := StreetRun.new(luck, Level.first() if luck % 2 else Level.long_night())
		for block in run.level.blocks:
			var open := run.rooms.slice(block * 3, block * 3 + 3).filter(func(room: Room) -> bool: return room.has_slots)
			if open.size() != 1 or open[0].has_trader:
				_check.call(false, "block %d of run %d has one slot machine away from the trader" % [block, luck])
			else:
				seen[open[0].id] = true
		run.arena.free()
	_check.call(seen.size() == Room.SLOTS_AT.size(), "every kind of room can have it, got %s" % [seen.keys()])
	for group: Dictionary in Room.GROUPS:
		for id: String in group:
			for place: Rect2 in group[id][2]:
				var gap := absf(place.get_center().x - Room.SLOTS_AT[id])
				_check.call(gap > RoomVisit.SLOTS_REACH + 8.0, "the machine leaves the furniture free in the %s, %.0f" % [id, gap])


func _the_chances_are_the_real_ones() -> void:
	var luck := RandomNumberGenerator.new()
	luck.seed = 5
	var counts: Array[int] = []
	counts.resize(SlotMachine.Prize.size())
	var spins := 40000
	for i in spins:
		counts[SlotMachine.roll(luck)] += 1
	for prize: int in SlotMachine.Prize.values():
		var share := counts[prize] * 100.0 / spins
		var chance := SlotMachine.chance_of(prize)
		_check.call(absf(share - chance) < 1.0, "%s comes up %d in 100, got %.1f" % [SlotMachine.TITLES[prize], chance, share])
	_check.call(SlotMachine.chance_of(SlotMachine.Prize.RAY) == 2, "the ray is 2 in 100")


func _the_reels_show_what_he_won() -> void:
	var run := _at_the_slots(1000000)
	var visit := run.visit
	var wrong := 0
	var spins := 0
	visit.slots = SlotMachine.new(run.pot, run._slot_luck)
	for i in 300:
		var machine := visit.slots
		machine.prize = SlotMachine.Prize.NOTHING
		machine.tick(_press("attack_a"))
		spins += int(machine.is_rolling())
		while machine.is_rolling():
			machine.tick(InputFrame.new())
		var faces := machine.strips.map(func(strip: Array) -> int: return strip[strip.size() - 2])
		var is_triple: bool = faces.count(faces[0]) == 3
		wrong += int(is_triple != machine.has_won() or is_triple and faces[0] != machine.prize)
	_check.call(spins == 300 and wrong == 0, "three of a kind shows exactly when he wins, %d wrong of %d" % [wrong, spins])


func _every_prize_arrives() -> void:
	for prize: int in range(SlotMachine.Prize.AMBUSH) + [SlotMachine.Prize.RAY]:
		for id: String in Room.SLOTS_AT:
			var run := _at_the_slots(500, id)
			_win(run, prize)
			var hero := run.arena.hero
			for i in 40:
				run.step(InputFrame.create(Vector2i.LEFT if hero.position.x > run.visit.slots_x() - RoomVisit.PRIZE_AT else Vector2i.ZERO))
			for i in 6:
				run.step(_press("pickup") if i == 2 else InputFrame.new())
			var got := false
			match prize:
				SlotMachine.Prize.BULLETS:
					got = hero.bag_bullets == 8
				SlotMachine.Prize.HANDGUN:
					got = hero.gun != null and hero.gun.id == "handgun"
				SlotMachine.Prize.AXE:
					got = hero.has_axe
				SlotMachine.Prize.RIFLE:
					got = hero.gun != null and hero.gun.id == "rifle"
				SlotMachine.Prize.JACKET:
					got = Hero.JACKET in hero.armor
				SlotMachine.Prize.RAY:
					got = hero.gun != null and hero.gun.is_ray and hero.gun.bullets == 10
			_check.call(got, "he can take the %s in the %s" % [SlotMachine.TITLES[prize], id])
			run.arena.free()


func _armor_he_has_is_paid_back() -> void:
	var run := _at_the_slots(500)
	run.arena.hero.wear(Hero.JACKET)
	_win(run, SlotMachine.Prize.JACKET)
	_check.call(run.arena.armor.any(func(pickup: ArmorPickup) -> bool: return pickup.id == Hero.PANTS and pickup.position.x > Room.FIRST_LEFT), "with a jacket on he gets pants")
	run = _at_the_slots(500)
	run.arena.hero.wear(Hero.JACKET)
	run.arena.hero.wear(Hero.PANTS)
	_win(run, SlotMachine.Prize.JACKET)
	_check.call(run.pot.points == 500, "with both on he gets his points back")


func _three_heads_bring_an_ambush() -> void:
	for waits: bool in [false, true]:
		# In the cinema the machine stands before the spot that springs the trap.
		var run := _at_the_slots(500, "cinema")
		run.visit.room.has_ambush = waits
		var alarms := [0]
		run.visit.ambushed.connect(func() -> void: alarms[0] += 1)
		_win(run, SlotMachine.Prize.AMBUSH)
		run.arena.hero.safe_ticks = 999
		for i in 90:
			run.step(InputFrame.new())
		_check.call(alarms[0] == 1 and run.arena.zombies.size() == 2, "three heads bring two zombies (one already waiting: %s), %d" % [waits, run.arena.zombies.size()])
		_check.call(not run.visit.can_play() and not run.door_in_reach(), "he can't play or leave until they are dead")
		for zombie: Zombie in run.arena.zombies.duplicate():
			run.arena.zombies.erase(zombie)
			zombie.free()
		run.step(InputFrame.new())
		_check.call(run.visit.can_play(), "then he can play again")
		run.step(InputFrame.new())
		_check.call(run.arena.zombies.is_empty(), "and nobody else comes")


func _spins_cost_points() -> void:
	var run := _at_the_slots(999)
	var machine := SlotMachine.new(run.pot, run._slot_luck)
	machine.tick(_press("attack_a"))
	_check.call(run.pot.points == 499 and machine.is_rolling(), "a spin costs 500")
	machine.tick(_press("attack_a"))
	_check.call(run.pot.points == 499, "pressing again while it rolls costs nothing")
	machine = SlotMachine.new(run.pot, run._slot_luck)
	machine.tick(_press("attack_a"))
	_check.call(run.pot.points == 499 and not machine.is_rolling(), "without enough points nothing happens")


func _the_machine_opens_and_closes() -> void:
	var run := _at_the_slots(500)
	_check.call(run.visit.can_play(), "he can play next to the machine")
	for i in StreetRun.DOOR_TICKS * 2:
		run.step(InputFrame.create(Vector2i.UP))
	_check.call(run.visit.slots != null and run.visit.is_busy(), "holding up opens the machine")
	run.step(_press("attack_b"))
	_check.call(run.visit.slots == null and run.arena.hero.is_at_rest(), "D steps back without a kick")
	for i in StreetRun.DOOR_TICKS * 2:
		run.step(InputFrame.create(Vector2i.UP))
	_check.call(run.visit.slots != null, "and he can come back")


func _dante_cannot_play() -> void:
	var run := _at_the_slots(500)
	run.arena.hero.take_sparda()
	_check.call(not run.visit.can_play(), "the machine has nothing for Dante")


func _mashing_at_the_machine_never_locks_up() -> void:
	for luck in 12:
		var random := RandomNumberGenerator.new()
		random.seed = luck
		var run := _at_the_slots(20000)
		for i in 6000:
			var pressed: Array[String] = []
			for button in InputFrame.BUTTONS:
				if random.randf() < 0.05:
					pressed.append(button)
			run.step(InputFrame.create(Vector2i(random.randi_range(-1, 1), random.randi_range(-1, 1)), pressed))
			run.arena.hero.health = Hero.MAX_HEALTH
		for i in 400:
			run.step(InputFrame.new())
			run.arena.hero.health = Hero.MAX_HEALTH
		for i in 3:
			run.step(_press("attack_b"))
		_check.call(run.pot.points >= 0 and (run.visit == null or run.visit.slots == null), "random pressing around the machine ends well, run %d" % luck)
		run.arena.free()


func _another_try_gives_the_points_back() -> void:
	var lost := StreetRun.new()
	_root.add_child(lost.arena)
	lost.pot.points = 1700
	lost.wave_index = lost.level.retry_wave - 1
	lost._put_hero(lost.level.last_block() + 1.0)
	lost.step(InputFrame.new())
	lost.pot.points = 200
	var again := StreetRun.new()
	_root.add_child(again.arena)
	again.retry(lost)
	_check.call(again.pot.points == 1700, "another try has the points he brought to wave 10, %d" % again.pot.points)


func _arena(side: int, gaps: Array) -> Arena:
	var arena := Arena.new()
	arena.left_wall = -1000.0
	arena.right_wall = 2000.0
	arena.view_left = 0.0
	arena.view_right = 600.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	for gap: float in gaps:
		var zombie := arena.add_zombie(300.0 + gap * side)
		zombie.facing = -side
		zombie.attack_delay = 999
	_root.add_child(arena)
	return arena


func _step(arena: Arena, pot: ComboPot, _side: int, button: String, direction := Vector2i.ZERO) -> void:
	var pressed: Array[String] = []
	if button == "a":
		pressed.append("attack_a")
	arena.step(InputFrame.create(direction, pressed))
	pot.tick()


func _give_ray(arena: Arena) -> void:
	arena.hero._take(CarriedWeapon.of_gun(Gun.ray()))


func _shoot(arena: Arena, side: int, step: int, pot: ComboPot = null) -> void:
	arena.hero.facing = side
	for i in 14:
		arena.step(InputFrame.create(Vector2i.ZERO, [], ["shoot"]))
	arena.hero.aim_step = step
	arena.step(InputFrame.create(Vector2i.ZERO, ["attack_a"], ["shoot", "attack_a"]))
	if pot:
		pot.tick()


func _press(button: String) -> InputFrame:
	return InputFrame.create(Vector2i.ZERO, [button])


func _at_the_slots(points: int, id := "") -> StreetRun:
	for luck in 400:
		var run := StreetRun.new(luck)
		_root.add_child(run.arena)
		run.skip_to_slots(points)
		if id == "" or run.visit.room.id == id:
			return run
		run.arena.free()
	return null


## Spins, and bends luck to one prize.
func _win(run: StreetRun, prize: SlotMachine.Prize) -> void:
	for i in StreetRun.DOOR_TICKS:
		run.step(InputFrame.create(Vector2i.UP))
	run.step(_press("attack_a"))
	run.visit.slots.prize = prize
	for i in 400:
		if run.visit.slots == null:
			return
		run.step(InputFrame.new())
