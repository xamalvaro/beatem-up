class_name GymRoomsTests
extends RefCounted
## The rooms of the Old Gym, the boxing gloves in them, and what he says at the gate.

var _root: Node
var _check: Callable


func _init(root: Node, check: Callable) -> void:
	_root = root
	_check = check


func run() -> void:
	for side: int in [-1, 1]:
		_gloves_make_a_parry_easier(side)
		_a_parry_with_gloves_hits_back(side)
		_they_tear_after_seven(side)
		_bosses_feel_it_too(side)
	_acid_wears_them_too()
	_gear_keeps_them()
	_every_room_opens_and_lets_him_out()
	_gloves_lie_in_one_room()
	_another_try_still_has_them()
	_hands_full_of_plate_open_no_door()
	_he_says_what_to_look_for()
	_the_test_keys_keep_his_things()


func _arena(side: int) -> Arena:
	var arena := Arena.new()
	_root.add_child(arena)
	arena.left_wall = 0.0
	arena.right_wall = 600.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	return arena


## One lunge at him, parried `early` ticks before it lands. Returns the zombie.
func _parry(arena: Arena, side: int, early: int, zombie: Zombie = null) -> Zombie:
	if zombie == null:
		zombie = arena.add_zombie(300.0 + 12.0 * side)
	zombie.on_street = true
	zombie.facing = -side
	arena.step(InputFrame.create(Vector2i.ZERO, ["parry"]))
	for i in early - 1:
		arena.step(InputFrame.new())
		zombie.position.x = arena.hero.position.x + 12.0 * side
	zombie._enter(Zombie.State.LUNGE)
	zombie.hitstop = 0
	arena.step(InputFrame.new())
	return zombie


func _gloves_make_a_parry_easier(side: int) -> void:
	for wears: bool in [false, true]:
		for early: int in [4, 13]:
			var arena := _arena(side)
			if wears:
				arena.hero.wear(Hero.GLOVES)
			_parry(arena, side, early)
			var worked := arena.hero.state == Hero.State.PARRIED
			_check.call(worked == (wears or early == 4), "a parry %d ticks early, gloves %s: %s (side %d)" % [early, wears, worked, side])
			arena.free()


func _a_parry_with_gloves_hits_back(side: int) -> void:
	for wears: bool in [false, true]:
		var arena := _arena(side)
		if wears:
			arena.hero.wear(Hero.GLOVES)
		var zombie := _parry(arena, side, 4)
		_check.call((zombie.health < zombie.full_health) == wears, "only a parry with gloves hurts him (side %d)" % side)
		_check.call(zombie.state == Zombie.State.STUNNED and arena.hero.health == Hero.MAX_HEALTH, "he reels, the hero is fine")
		arena.free()


func _they_tear_after_seven(side: int) -> void:
	var arena := _arena(side)
	var hero := arena.hero
	hero.wear(Hero.GLOVES)
	var tore := [0]
	hero.gloves_torn.connect(func() -> void: tore[0] += 1)
	for i in Hero.GLOVE_LIFE:
		_check.call(Hero.GLOVES in hero.armor and hero.glove_uses == Hero.GLOVE_LIFE - i, "gloves before parry %d" % (i + 1))
		for old in arena.zombies:
			old.free()
		arena.zombies.clear()
		for wait in 90:
			arena.step(InputFrame.new())
		_parry(arena, side, 4)
	_check.call(Hero.GLOVES not in hero.armor and tore[0] == 1, "they tear after the seventh")
	_check.call(arena.zombies[0].health < arena.zombies[0].full_health, "the seventh still hits back")
	hero.wear(Hero.GLOVES)
	_check.call(hero.glove_uses == Hero.GLOVE_LIFE, "a new pair is whole")
	arena.free()


func _bosses_feel_it_too(side: int) -> void:
	var arena := _arena(side)
	arena.hero.wear(Hero.GLOVES)
	var rival := arena.add_rival(300.0 + 30.0 * side)
	rival.get_parried(side)
	arena.hero.strikes_back = true
	arena._strike_back()
	_check.call(rival.health == rival.full_health - HeroMoves.glove_hit.damage, "Daniel is hurt by it, %d" % rival.health)
	_check.call(rival.state == Zombie.State.STUNNED and not rival.is_open, "but he only staggers")
	rival._memory.assign(["Jab", "Jab"])
	for i in Hero.GLOVE_LIFE:
		rival.is_open = false
		rival.take_hit(HeroMoves.glove_hit, 1, side)
	_check.call(rival.known_moves() == ["Jab"], "he reads %s, never the gloves" % [rival.known_moves()])
	_check.call(rival._memory.count("") == 0, "and no hit without a name is learned")
	arena.free()


func _acid_wears_them_too() -> void:
	var arena := _arena(1)
	arena.hero.wear(Hero.GLOVES)
	arena.hero._enter(Hero.State.PARRY)
	_check.call(arena.hero.try_parry(320.0) and arena.hero.try_parry(320.0), "one parry stops two things")
	_check.call(arena.hero.glove_uses == Hero.GLOVE_LIFE - 1, "and wears the gloves once")
	arena.free()


func _gear_keeps_them() -> void:
	var arena := _arena(1)
	arena.hero.wear(Hero.GLOVES)
	arena.hero.glove_uses = 3
	var gear := Gear.of(arena.hero)
	var other := _arena(1)
	gear.give_to(other.hero)
	_check.call(Hero.GLOVES in other.hero.armor and other.hero.glove_uses == 3, "worn gloves go along as they are")
	arena.free()
	other.free()


func _gym(luck: int) -> StreetRun:
	var run := StreetRun.new(luck, Level.old_gym())
	_root.add_child(run.arena)
	return run


func _hold(run: StreetRun, way: Vector2i, held: Array[String], ticks: int) -> void:
	for i in ticks:
		run.step(InputFrame.create(way, [], held))
	run.step(InputFrame.new())


func _every_room_opens_and_lets_him_out() -> void:
	var machines := 0
	for i in 3:
		# Nobody special is in the rooms of this one.
		var run := _gym(8)
		var room := run.rooms[i]
		room.has_ambush = false
		room.has_trader = false
		run._waves_are_done = true
		run._has_thought = true
		run._put_hero(room.door)
		run.step(InputFrame.new())
		_hold(run, Vector2i.UP, [], StreetRun.DOOR_TICKS + 2)
		_check.call(run.visit != null and run.visit.room == room, "the door to the %s opens" % room.id)
		for piece in room.pieces:
			run._put_hero(room.left + piece.center())
			run.step(InputFrame.new())
			_hold(run, Vector2i.ZERO, ["pickup"], RoomVisit.SEARCH_TICKS + 2)
			_check.call(piece.is_searched, "he can search all of the %s" % room.id)
			if room.has_slots:
				_check.call(absf(piece.center() - room.slots_at()) > RoomVisit.SLOTS_REACH + 8.0, "the machine leaves the furniture free in the %s" % room.id)
		if room.has_slots:
			machines += 1
			run._put_hero(run.visit.slots_x())
			run.step(InputFrame.new())
			_hold(run, Vector2i.UP, [], StreetRun.DOOR_TICKS + 2)
			_check.call(run.visit.slots != null, "he can play in the %s" % room.id)
			run.step(InputFrame.create(Vector2i.ZERO, ["jump"]))
		run._put_hero(room.left + Room.EXIT)
		run.step(InputFrame.new())
		_hold(run, Vector2i.UP, [], StreetRun.DOOR_TICKS + 2)
		_check.call(run.visit == null and absf(run.arena.hero.position.x - room.door) < 2.0, "and he comes out at the door of the %s" % room.id)
		run.arena.free()
	_check.call(machines == 2, "two rooms have a slot machine")


func _pairs(run: StreetRun) -> Array[Room]:
	return run.rooms.filter(func(room: Room) -> bool: return room.pieces.any(func(piece: Room.Piece) -> bool: return piece.loot == Room.Loot.GLOVES))


func _gloves_lie_in_one_room() -> void:
	var seen := {}
	for luck in 40:
		var run := _gym(luck)
		var found := _pairs(run)
		if found.size() != 1:
			_check.call(false, "gym %d hides one pair of gloves" % luck)
		else:
			seen[found[0].id] = true
		run.arena.free()
	_check.call(seen.size() == 3, "they can be in every room")
	var gym := _gym(3)
	var room: Room = _pairs(gym)[0]
	gym._go_inside(room)
	for piece in room.pieces:
		if piece.loot == Room.Loot.GLOVES:
			gym._put_hero(room.left + piece.center())
			gym.visit._open(piece)
	for i in 5:
		gym.step(InputFrame.new())
	_check.call(Hero.GLOVES in gym.arena.hero.armor, "he puts them on when he finds them")
	gym.arena.free()


func _another_try_still_has_them() -> void:
	for had: bool in [false, true]:
		var lost := _gym(4)
		if had:
			lost.arena.hero.wear(Hero.GLOVES)
		lost.retry_gear = Gear.of(lost.arena.hero)
		lost.retry_points = 900
		var run := _gym(5)
		run.retry(lost)
		var left := _pairs(run)
		_check.call(run.pot.points == 900 and (Hero.GLOVES in run.arena.hero.armor) == had, "another try keeps his points and gloves")
		_check.call(left.is_empty() if had else left.size() == 1 and left[0].door > run.level.last_block(), "missing gloves wait in the room he can reach")
		lost.arena.free()
		run.arena.free()


func _hands_full_of_plate_open_no_door() -> void:
	var run := _gym(5)
	run._waves_are_done = true
	run._has_thought = true
	run.gate.carried = run.gate.plates.pop_back()
	run._put_hero(run.rooms[2].door)
	_check.call(not run.door_in_reach(), "no door while he carries a plate")
	run.arena.free()


func _he_says_what_to_look_for() -> void:
	var run := _gym(5)
	run._skip_waves()
	run._put_hero(1060.0)
	var said: Array[String] = []
	run.thought_started.connect(func(thought: GateThought) -> void:
		thought.beat_started.connect(func(beat: String) -> void: said.append(beat)))
	for i in GateThought.total_ticks() + 30:
		run.step(InputFrame.new())
	_check.call(said == ["turn", "locked", "notes"] and not run.is_in_scene(), "he says to look for the notes, got %s" % [said])
	_check.call("notes" in GateThought.LINES["notes"][1], "the notes are in his line")
	for i in 60:
		run.step(InputFrame.new())
	_check.call(said.size() == 3 and run.gate.is_on and run.arena.hero.is_at_rest(), "only once, and then he can search")
	run.arena.free()
	var open := _gym(5)
	open.skip_to_chief()
	open.step(InputFrame.new())
	_check.call(open.thought == null, "nothing to say when the gate is open")
	open.arena.free()


func _the_test_keys_keep_his_things() -> void:
	var game: Node = load("res://scripts/game.gd").new()
	game._screen = Node.new()
	game._test_gym(true, false)
	game._screen._ready()
	_check.call(game._screen.run.arena.hero.armor.is_empty(), "from the start screen he has nothing")
	var hero: Hero = game._screen.run.arena.hero
	hero.wear(Hero.JACKET)
	hero.skills.specials.clear()
	game._screen.run.pot.points = 777
	game._test_gym(true, false)
	game._screen._ready()
	var now: StreetRun = game._screen.run
	_check.call(Hero.JACKET in now.arena.hero.armor and now.pot.points == 777, "the test key keeps his armor and points")
	_check.call("uppercut" in now.arena.hero.skills.specials and "haymaker" in now.arena.hero.skills.specials, "and he knows all his moves")
	game.free()
