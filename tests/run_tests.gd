extends SceneTree
## Plays exact inputs, tick by tick, and checks what the fight does.
## Run: godot --headless --path . --script tests/run_tests.gd
##
## Scripts are written as if facing right, one token per tick:
##   digits 1-9  stick direction (numpad notation), "6*4" holds it for 4 ticks
##   a, b, j     button pressed on that tick, e.g. "6a"

var _failures := 0
var _checks := 0
var _started: Array[String] = []


func _init() -> void:
	for side: int in [1, -1]:
		_every_input_gives_its_move(side)
		_chains_are_real_combos(side)
		_motions_forgive_human_timing(side)
		_plain_inputs_do_not_misfire(side)
		_shove_bowls_over_the_crowd(side)
		_spin_hits_both_sides(side)
		_flying_kick_goes_through_a_crowd(side)
	_controls_respond_at_once()
	_extra_presses_do_not_block_later_ones()
	_the_hero_attacks_where_the_player_points()
	_bodies_stay_solid()
	_air_hits_do_not_give_extra_jumps()
	_mashing_never_locks_up()
	_combos_end_and_zombies_recover()
	_same_inputs_give_same_fight()
	print("%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _every_input_gives_its_move(side: int) -> void:
	var expected: Dictionary[String, String] = {
		"5a": "jab", "5b": "front_kick", "2 2a": "sweep", "2 2b": "low_kick",
		"2 2 3 3 6a": "shove", "2 2 3 3 6b": "flying_kick", "2 2 1 1 4b": "spin_sweep",
		"6 6 5 2 2 3a": "uppercut", "5j 5*8 5a": "drop_kick", "5j 5*8 5b": "drop_kick",
	}
	for script in expected:
		var arena := _arena(side, 300.0)
		_play(arena, script + " 5*50", side)
		_check(_started == [expected[script]], "%s (side %d) gives %s, got %s" % [script, side, expected[script], _started])


func _chains_are_real_combos(side: int) -> void:
	_expect_combo("5a 5*6 5a 5*6 5b", side, ["jab", "cross", "front_kick"])
	_expect_combo("5a 5*6 5a 5*6 5a 5*8 5b", side, ["jab", "cross", "low_kick", "front_kick"])
	_expect_combo("5a 5*6 5a 2*6 2a", side, ["jab", "cross", "sweep"])
	_expect_combo("5a 5*6 5a 5*4 2 2 3 3 6a", side, ["jab", "cross", "shove"])
	_expect_combo("5a 5*6 5a 5*4 2 2 3 3 6b", side, ["jab", "cross", "flying_kick"])
	_expect_combo("5a 5*6 5a 5*4 2 2 1 1 4b", side, ["jab", "cross", "spin_sweep"])
	_expect_combo("5a 5*6 5a 5*4 6 6 2 2 3a", side, ["jab", "cross", "uppercut"])
	_expect_combo("5a 5*6 5a 5*6 5b 5*6 2 2 3 3 6b", side, ["jab", "cross", "front_kick", "flying_kick"])
	_expect_combo("5a 5*6 5b", side, ["jab", "front_kick"])
	_expect_combo("5a 2*6 2a", side, ["jab", "sweep"])
	_expect_combo("5a 2*6 2b", side, ["jab", "low_kick"])
	_expect_combo("5a 5*6 5a 2*6 2b", side, ["jab", "cross", "low_kick"])
	_expect_combo("5a 5*6 5a 5*6 5a 2*8 2a", side, ["jab", "cross", "low_kick", "sweep"])
	# Launch, jump after it, and kick it out of the air.
	_expect_combo("6 6 2 2 3a 5*8 6j 6*18 6a", side, ["uppercut", "drop_kick"])


func _motions_forgive_human_timing(side: int) -> void:
	_expect_first("2*20 3*3 6*2 6a", side, "shove", "holding down first")
	_expect_first("2*4 3*8 6*8 6a", side, "shove", "slow motion")
	_expect_first("2 3 6 5*4 5a", side, "shove", "late button")
	_expect_first("2 2 3a 3 6 6", side, "shove", "early button", true)
	_expect_first("6*30 2*2 3*2 6a", side, "shove", "walking into it")
	_expect_first("6*30 5*2 2*3 3a", side, "uppercut", "walking into an uppercut")
	_expect_first("6 3 2 3a", side, "uppercut", "keyboard uppercut without letting go")
	_expect_first("2 2 1 1 4a", side, "shove", "quarter circle to the other side")


func _plain_inputs_do_not_misfire(side: int) -> void:
	_expect_first("6*20 6a", side, "jab", "walking forward")
	_expect_first("2*20 5*3 6*6 6a", side, "jab", "standing up, then walking")
	_expect_first("2 3 6 5*30 5a", side, "jab", "motion long ago")
	_expect_first("4*10 4a", side, "jab", "walking back")
	_expect_first("2*10 2a", side, "sweep", "crouching")
	_expect_first("6*20 5b", side, "front_kick", "kick after walking")


func _shove_bowls_over_the_crowd(side: int) -> void:
	var arena := _arena(side, 18.0)
	var behind := arena.add_zombie(300.0 + 50.0 * side)
	var hits := [0]
	arena.hit_landed.connect(func(_at: Vector2, _hit: Hit) -> void: hits[0] += 1)
	_play(arena, "2 2 3 3 6a 5*40", side)
	_check(hits[0] == 2, "a shoved zombie hits each other zombie once (side %d), got %d hits" % [side, hits[0]])
	_check(behind.is_reeling(), "shoved zombie knocks over the one behind (side %d)" % side)


func _spin_hits_both_sides(side: int) -> void:
	var arena := _arena(side, 18.0)
	var other := arena.add_zombie(300.0 - 18.0 * side)
	_play(arena, "2 2 1 1 4b 5*20", side)
	_check(arena.zombies[0].is_reeling() and other.is_reeling(), "spin hits both sides (side %d)" % side)
	_check(signf(other.position.x - 300.0) == -side, "spin throws outward (side %d)" % side)


func _flying_kick_goes_through_a_crowd(side: int) -> void:
	var arena := _arena(side, 22.0)
	arena.add_zombie(300.0 + 36.0 * side)
	arena.add_zombie(300.0 + 50.0 * side)
	_play(arena, "2 2 3 3 6b 5*36", side)
	_check(arena.combo_hits == 3, "flying kick hits 3 in a line (side %d), got %d" % [side, arena.combo_hits])


func _controls_respond_at_once() -> void:
	var arena := _arena(1, 300.0)
	_play(arena, "5*5 5a", 1)
	_check(arena.hero.state == Hero.State.ATTACK, "attack starts on the tick it is pressed")
	arena = _arena(1, 300.0)
	var before := arena.hero.position.x
	_play(arena, "6", 1)
	_check(arena.hero.position.x > before, "walking starts on the tick it is pressed")
	arena = _arena(1, 300.0)
	_play(arena, "5j 5*3", 1)
	_check(not arena.hero.on_ground(), "jump leaves the ground within 4 ticks")
	_check(HeroMoves.named("jab").startup_ticks() <= 4, "jab hits within 4 ticks")
	for move in HeroMoves.all():
		_check(move.startup_ticks() <= 8, "%s starts within 8 ticks" % move.id)
	# A press just before landing or before a move ends must not be lost.
	arena = _arena(1, 300.0)
	_play(arena, "5b 5*18 5a 5*8", 1)
	_check(_started == ["front_kick", "jab"], "early press comes out after a miss, got %s" % [_started])


func _extra_presses_do_not_block_later_ones() -> void:
	var arena := _arena(1, 18.0)
	_play(arena, "5a 5*6 5a 5*6 5a 5*4 5a 5*2 2 2 3 3 6b 5*20", 1)
	_check(_started.back() == "flying_kick", "an extra press does not eat a special, got %s" % [_started])
	arena = _arena(1, 18.0)
	_play(arena, "5a 5*5 5j 5a 5*20", 1)
	_check(_started.slice(0, 2) == ["jab", "cross"], "a stray jump does not stop a chain, got %s" % [_started])
	arena = _arena(1, 300.0)
	_play(arena, "5a 5*20 5a 5*5", 1)
	_check(_started == ["jab", "jab"], "a miss does not chain, got %s" % [_started])


func _the_hero_attacks_where_the_player_points() -> void:
	for script: String in ["4a", "4b", "1a", "4j 5*8 5a", "5j 5*8 4a"]:
		var arena := _arena(1, 300.0)
		_play(arena, script + " 5", 1)
		_check(arena.hero.facing == -1, "%s faces the held direction" % script)


func _bodies_stay_solid() -> void:
	for side: int in [1, -1]:
		var arena := _arena(side, 30.0)
		_play(arena, "6*120", side)
		_check((arena.zombies[0].position.x - arena.hero.position.x) * side > 8.0, "hero can't walk through a zombie")
	var arena := _arena(1, 30.0)
	arena.right_wall = 340.0
	_play(arena, "6*120", 1)
	_check(arena.hero.position.x < 332.0, "hero can't walk through a zombie at the wall")


func _air_hits_do_not_give_extra_jumps() -> void:
	var arena := _arena(1, 40.0)
	var highest := [0.0]
	for script: String in ["6j 6*20 6a 6 6 2 2 3a 3*8 3j 5*50", "6 6 2 2 3a 5*8 6j 6*18 6a 6 6 2 2 3a 5j 5*60"]:
		arena = _arena(1, 26.0)
		for token in script.split(" "):
			for i in (int(token.split("*")[1]) if "*" in token else 1):
				_play(arena, token.split("*")[0], 1)
				highest[0] = minf(highest[0], arena.hero.position.y)
	_check(highest[0] > -46.0, "no second jump in the air, reached %.1f" % highest[0])


func _mashing_never_locks_up() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var arena := _arena(1, 40.0)
	for x: float in [340.0, 346.0, 352.0, 260.0]:
		arena.add_zombie(x)
	var biggest_step := 0.0
	for i in 20000:
		var pressed: Array[String] = []
		for button in InputFrame.BUTTONS:
			if random.randf() < 0.12:
				pressed.append(button)
		var before := arena.hero.position.x
		arena.step(InputFrame.create(Vector2i(random.randi_range(-1, 1), random.randi_range(0, 1)), pressed))
		biggest_step = maxf(biggest_step, absf(arena.hero.position.x - before))
	_check(biggest_step < 7.0, "hero never jumps to a new spot, moved %.1f in one tick" % biggest_step)
	_play(arena, "5*120", 1)
	_check(arena.hero.state == Hero.State.FREE and arena.hero.on_ground(), "hero is free after mashing")


func _combos_end_and_zombies_recover() -> void:
	var arena := _arena(1, 18.0)
	_play(arena, "5a 5*6 5a 5*6 5b 5*120", 1)
	_check(arena.combo_hits == 0, "combo counter resets")
	_check(arena.zombies[0].state == Zombie.State.IDLE, "zombie recovers")
	_check(arena.zombies[0].health == Zombie.MAX_HEALTH, "training zombie heals")


func _same_inputs_give_same_fight() -> void:
	var ends: Array[Vector2] = []
	for run in 2:
		var arena := _arena(1, 18.0)
		_play(arena, "5a 5*6 5a 5*4 2 2 3 3 6a 6*60 5b 5*20", 1)
		ends.append(Vector2(arena.hero.position.x, arena.zombies[0].position.x))
	_check(ends[0] == ends[1], "same inputs give the same result")


func _expect_combo(script: String, side: int, moves: Array[String]) -> void:
	var arena := _arena(side, 18.0)
	var best := [0]
	arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
	_play(arena, script + " 5*60", side)
	_check(_started == moves, "%s (side %d) plays %s, got %s" % [script, side, moves, _started])
	_check(best[0] == moves.size(), "%s (side %d) is a %d hit combo, got %d" % [script, side, moves.size(), best[0]])


func _expect_first(script: String, side: int, move: String, why: String, upgraded := false) -> void:
	var arena := _arena(side, 300.0)
	_play(arena, script + " 5*3", side)
	var got := "nothing" if _started.is_empty() else (_started[-1] if upgraded else _started[0])
	_check(got == move, "%s (side %d): expected %s, got %s" % [why, side, move, got])


## A hero in the middle of a wide street with one zombie in front.
func _arena(side: int, distance: float) -> Arena:
	var arena := Arena.new()
	arena.left_wall = -1000.0
	arena.right_wall = 2000.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	arena.add_zombie(300.0 + distance * side)
	_started = []
	arena.hero.move_started.connect(func(move: Move) -> void: _started.append(move.id))
	root.add_child(arena)
	return arena


func _play(arena: Arena, script: String, side: int) -> void:
	for token in script.split(" ", false):
		var parts := token.split("*")
		var digit := int(parts[0].left(1)) - 1
		var direction := Vector2i((digit % 3 - 1) * side, 1 - floori(digit / 3.0))
		var pressed: Array[String] = []
		for letter in parts[0].substr(1):
			pressed.append({"a": "attack_a", "b": "attack_b", "j": "jump"}[letter])
		for i in (int(parts[1]) if parts.size() > 1 else 1):
			arena.step(InputFrame.create(direction, pressed))


func _check(passed: bool, what: String) -> void:
	_checks += 1
	if not passed:
		_failures += 1
		printerr("FAIL: " + what)
