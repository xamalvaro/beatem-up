extends SceneTree
## Plays exact inputs, tick by tick, and checks what the fight does.
## Run: godot --headless --path . --script tests/run_tests.gd
##
## Scripts are written as if facing right, one token per tick:
##   digits 1-9  stick direction (numpad notation), "6*4" holds it for 4 ticks
##   a, b, j     button pressed on that tick (e picks up, t throws, p parries), e.g. "6a"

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
		_the_flying_kick_bounces_off_and_falls(side)
		_the_rocket_kick_goes_through_a_crowd(side)
		_drop_kicks_always_kill(side)
		_unknown_specials_stay_normals(side)
		_a_weapon_brings_its_own_finishers(side)
		_the_drop_kick_flies_far(side)
	_controls_respond_at_once()
	_extra_presses_do_not_block_later_ones()
	_the_hero_attacks_where_the_player_points()
	_bodies_stay_solid()
	_air_hits_do_not_give_extra_jumps()
	_mashing_never_locks_up()
	_combos_end_and_zombies_recover()
	_same_inputs_give_same_fight()
	for side: int in [1, -1]:
		_zombie_walks_up_and_attacks(side)
		_lunge_can_be_dodged_and_interrupted(side)
		_grab_is_broken_by_mashing(side)
		_axe_moves_and_chains(side)
		_thrown_axe_kills_one_zombie(side)
	_axe_is_picked_up_only_when_close()
	_the_drop_kick_kills_and_leaves_the_hero_down(1)
	_the_drop_kick_kills_and_leaves_the_hero_down(-1)
	_a_missed_drop_kick_is_open_to_attack()
	_the_fourth_axe_hit_sticks(1)
	_the_fourth_axe_hit_sticks(-1)
	_the_axe_comes_free_alone_or_when_hurt()
	_other_hits_wipe_the_axe()
	_the_kick_is_never_lost()
	_a_quick_kick_beats_the_crowd()
	_late_and_wasted_drop_kicks()
	_a_blow_does_not_help_the_hero_up()
	for side: int in [1, -1]:
		_repeats_are_shrugged_off(side)
		_a_timed_parry_stops_every_attack(side)
		_a_late_or_early_parry_fails(side)
		_a_parry_gives_a_free_combo(side)
		_shots(side)
		_a_shot_carries_the_combo(side)
		_an_empty_gun_is_a_club(side)
		_a_good_parry_covers_every_side(side)
		_a_good_parry_has_no_cooldown(side)
		_he_can_parry_in_the_air(side)
		_spitters_keep_away_and_spit(side)
		_acid_can_be_jumped_and_parried(side)
		_loose_hits_stop_working_until_a_combo(side)
		_the_axe_breaks_after_its_last_hit(side)
		_every_chain_has_four_endings(side)
		_the_move_list_is_right(side)
		_the_gun_page_is_right(side)
		_he_cycles_through_his_weapons(side)
		_combos_make_zombies_glow(side)
		_special_kills_earn_bandages(side)
		_special_kills_need_a_glow(side)
		_glow_rules(side)
		_special_kills_fit_between_the_walls(side)
		_reloading_takes_time(side)
		_a_swap_ends_the_combo(side)
		_a_club_hit_leads_to_a_kick(side)
		_a_shot_cannot_revive_an_old_chain(side)
		_an_axe_after_a_shot_works(side)
		_the_rising_axe_keeps_the_combo_going(side)
		_the_falling_chop_cuts_one_zombie(side)
		_whirlwinds_reach_behind_later(side)
		_the_axe_whirlwind_lets_go(side)
		_specials_cannot_be_cut_short(side)
		_chops_work_in_the_air_and_can_be_interrupted(side)
	for side: int in [1, -1]:
		_sparda_changes_form_with_the_combo(side)
		_sparda_has_three_finishers(side)
		_the_whip_brings_them_close(side)
		_the_leash_throws_them_behind(side)
		_the_scythe_reaches_behind(side)
		_the_splitter_cuts_in_half(side)
		_dante_can_be_grabbed_and_break_free(side)
		_the_hose_can_grab_dante(side)
		_a_sword_hit_stops_everyone(side)
		_sword_effects_come_and_go(side)
		_the_sword_page_is_right(side)
	_sparda_costs_everything_he_carries()
	_sparda_is_strong_but_heavy()
	_sparda_hits_get_heavier()
	_dante_has_every_drawing()
	_the_trader_is_rare()
	_he_can_trade_all_around_the_trader()
	_the_trade_gives_the_sword(SwordScene.Kind.AMULET)
	_the_trade_gives_the_sword(SwordScene.Kind.DELIVERY)
	_the_fake_end_is_not_the_end()
	_repeating_one_sparda_button_fails()
	_the_axe_stays_with_him_when_knocked_out()
	_axe_finishers_stay_clean_and_get_stale()
	_falling_chop_edge_cases()
	_inputs_are_shown_as_pressed()
	_the_fight_waits_for_the_move_list()
	_drawing_the_axe_costs_no_time()
	_the_axe_goes_back_on_his_back()
	_finishers_need_a_landed_chain()
	_longer_chains_hit_harder()
	_finisher_chains_start_over()
	_acid_details()
	_the_restart_button_needs_a_hold()
	_he_carries_one_big_weapon()
	_the_secret_bazooka()
	_a_worn_out_axe_is_not_dropped()
	_a_rocket_blows_up_in_view()
	_ten_real_hits_break_the_axe()
	_pressing_early_does_not_break_the_axe_mid_swing()
	_loose_rule_corner_cases()
	_finishers_get_stale_with_their_special()
	_a_stuck_axe_is_not_variety()
	_mixing_keeps_hits_fresh()
	_only_one_zombie_answers_a_shrug()
	_mashing_one_command_loses_the_street()
	_rooms_open_and_close()
	_the_drugstore_has_bandages()
	_ambushes()
	_patient_chops_lose_the_street()
	_he_carries_two_small_weapons()
	_weapons_keep_their_places()
	_supplies_go_in_the_bag()
	_bandaging_takes_a_moment()
	_the_jacket_softens_hits()
	_the_bag_screen_works()
	_bag_choices_can_go_stale()
	_the_street_locks_and_opens()
	_the_locked_screen_holds()
	_pickups_are_reachable()
	_a_zombie_at_the_edge_can_be_hit()
	_the_street_can_be_won()
	_the_street_can_be_lost()
	_attacks_give_warning()
	_a_grab_during_a_hit_freeze_can_be_mashed()
	_long_fights_never_lock_up()
	_a_crowd_takes_turns()
	_hero_gets_a_break_after_being_hurt()
	_hero_can_be_knocked_out()
	_zombies_die_and_are_cleared()
	_a_zombie_can_walk_in_from_outside()
	for side: int in [1, -1]:
		_the_chief_does_not_flinch(side)
		_the_chief_warns_before_he_hits(side)
		_the_chief_can_be_dodged(side)
		_a_parry_staggers_the_chief(side)
		_a_missed_charge_ends_at_the_wall(side)
		_one_hit_kills_need_a_stunned_chief(side)
		_the_chief_catches_fire_at_half_health(side)
		_the_chief_fetches_the_hose(side)
		_the_lashes_can_be_answered(side)
		_the_hose_grabs(side)
		_the_chief_kneels_and_gets_his_own_kill(side)
	_flames_burn_and_die_down()
	_the_axe_sticks_in_the_chief()
	_the_chief_comes_after_the_last_wave()
	_only_good_play_beats_the_chief()
	_the_first_level_has_four_waves()
	_each_wave_teaches_a_combo()
	_the_first_level_can_be_won()
	_the_chief_makes_an_entrance()
	_the_entrance_can_be_skipped()
	_the_entrance_waits_for_the_last_card()
	_the_vial_ends_the_level()
	_the_next_try_plays_the_scene_too()
	_the_intro_plays_and_can_be_skipped()
	_the_pause_stops_everything()
	_lessons_wait_for_a_quiet_moment()
	_choices_go_around()
	_another_try_starts_at_wave_ten()
	_another_try_keeps_the_sword()
	PointsTests.new(root, _check).run()
	GymTests.new(root, _check).run()
	GymRoomsTests.new(root, _check).run()
	CoachTests.new(root, _check).run()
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
	_expect_combo("5a 5*6 5a 5*4 2 2 3 3 6a", side, ["jab", "cross", "battering_ram"])
	_expect_combo("5a 5*6 5a 5*4 2 2 3 3 6b", side, ["jab", "cross", "rocket_kick"])
	_expect_combo("5a 5*6 5a 5*4 2 2 1 1 4b", side, ["jab", "cross", "whirlwind"])
	_expect_combo("5a 5*6 5a 5*4 6 6 2 2 3a", side, ["jab", "cross", "sky_breaker"])
	_expect_combo("5a 5*6 5a 5*6 5b 5*6 2 2 3 3 6b", side, ["jab", "cross", "front_kick", "rocket_kick"])
	_expect_combo("5a 5*6 5b", side, ["jab", "front_kick"])
	_expect_combo("5a 2*6 2a", side, ["jab", "sweep"])
	_expect_combo("5a 2*6 2b", side, ["jab", "low_kick"])
	_expect_combo("5a 5*6 5a 2*6 2b", side, ["jab", "cross", "low_kick"])
	_expect_combo("5a 5*6 5a 5*6 5a 2*8 2a", side, ["jab", "cross", "low_kick", "sweep"])
	_expect_combo("5a 5*6 5a 5*4 6 6 2 2 3a 5*30 5j 6*18 6a", side, ["jab", "cross", "sky_breaker", "drop_kick"])
	# Launch, jump after it, and kick it out of the air.
	_expect_combo("6 6 2 2 3a 5*8 6j 6*18 6a", side, ["uppercut", "drop_kick"])


func _motions_forgive_human_timing(side: int) -> void:
	_expect_first("2*20 3*3 6*2 6a", side, "shove", "holding down first")
	_expect_first("2*14 3*14 6*13 6a", side, "shove", "slow motion")
	_expect_first("6*14 2*14 3*13 3a", side, "uppercut", "slow uppercut")
	_expect_first("2*4 6*3 6a", side, "shove", "no diagonal")
	_expect_first("2*4 5*3 6*3 6b", side, "flying_kick", "letting go between the steps")
	_expect_first("2*4 4*3 4b", side, "spin_sweep", "no diagonal, backward")
	_expect_first("2 3 6 5*4 5a", side, "shove", "late button")
	_expect_first("2 2 3a 3 6 6", side, "shove", "early button", true)
	_expect_first("6*30 2*2 3*2 6a", side, "shove", "walking into it")
	_expect_first("6*30 5*2 2*3 3a", side, "uppercut", "walking into an uppercut")
	_expect_first("2*2 5*14 2*2 3*8 6*12 6a", side, "shove", "a slow motion after another tap of Down")
	_expect_first("6 3 2 3a", side, "uppercut", "keyboard uppercut without letting go")
	_expect_first("2 2 1 1 4a", side, "shove", "quarter circle to the other side")


func _plain_inputs_do_not_misfire(side: int) -> void:
	_expect_first("6*20 6a", side, "jab", "walking forward")
	_expect_first("2*20 5*3 6*6 6a", side, "jab", "standing up, then walking")
	_expect_first("2*4 6*10 6a", side, "jab", "standing up straight into a walk")
	_expect_first("2*20 3*2 6*13 6a", side, "jab", "rolling up from a long crouch into a walk")
	_expect_first("2*20 3*2 6*24 6a", side, "jab", "rolling up, then a longer walk")
	_expect_first("2 3 6 5*30 5a", side, "jab", "motion long ago")
	_expect_first("4*10 4a", side, "jab", "walking back")
	_expect_first("2*10 2a", side, "sweep", "crouching")
	_expect_combo("5a 5*6 2*5 2b 2*3 6*5 6b", side, ["jab", "low_kick", "front_kick"])
	_expect_first("6*20 5b", side, "front_kick", "kick after walking")


func _shove_bowls_over_the_crowd(side: int) -> void:
	var arena := _arena(side, 18.0)
	var behind := _add_partner(arena, 300.0 + 50.0 * side)
	var hits := [0]
	arena.hit_landed.connect(func(_at: Vector2, _hit: Hit) -> void: hits[0] += 1)
	_play(arena, "2 2 3 3 6a 5*40", side)
	_check(hits[0] == 2, "a shoved zombie hits each other zombie once (side %d), got %d hits" % [side, hits[0]])
	_check(behind.is_reeling(), "shoved zombie knocks over the one behind (side %d)" % side)


func _spin_hits_both_sides(side: int) -> void:
	var arena := _arena(side, 18.0)
	var other := _add_partner(arena, 300.0 - 18.0 * side)
	_play(arena, "2 2 1 1 4b 5*20", side)
	_check(arena.zombies[0].is_reeling() and other.is_reeling(), "spin hits both sides (side %d)" % side)
	_check(signf(other.position.x - 300.0) == -side, "spin throws outward (side %d)" % side)


func _the_flying_kick_bounces_off_and_falls(side: int) -> void:
	var arena := _arena(side, 40.0)
	_play(arena, "2 2 3 3 6b", side)
	var reached := _play_until_down(arena, side)
	_check(arena.combo_hits == 1, "flying kick lands (side %d), got %d hits" % [side, arena.combo_hits])
	_check(arena.hero.state == Hero.State.DOWN, "flying kick leaves the hero down after a hit (side %d)" % side)
	_check((arena.hero.position.x - reached) * side < 0.0, "flying kick bounces back off a zombie (side %d)" % side)
	var missed := _arena(side, 300.0)
	_play(missed, "2 2 3 3 6b", side)
	_play_until_down(missed, side)
	_check(missed.hero.state == Hero.State.DOWN, "flying kick leaves the hero down after a miss (side %d)" % side)
	_play(missed, "6a 6j 4b 5*20", side)
	_check(missed.hero.state == Hero.State.DOWN, "mashing doesn't cut the flying kick's fall short (side %d)" % side)
	_play(missed, "5*60", side)
	_check(missed.hero.state == Hero.State.FREE, "the hero gets up after a flying kick (side %d)" % side)


## However often he used them, however used to him the zombies are, and however
## long the combo is.
func _drop_kicks_always_kill(side: int) -> void:
	for id: String in ["drop_kick", "flying_kick", "rocket_kick"]:
		for spits: bool in [false, true]:
			var arena := _arena(side, 300.0)
			arena.zombies.pop_back().free()
			var target: Zombie = arena.add_spitter(300.0 + 44.0 * side) if spits else arena.add_zombie(300.0 + 44.0 * side)
			target.fights_back = true
			target.attack_delay = 9999
			target._enter(Zombie.State.STUNNED)
			target._stun_left = 90
			var second := arena.add_zombie(300.0 + 48.0 * side)
			second.attack_delay = 9999
			second._enter(Zombie.State.STUNNED)
			second._stun_left = 90
			var hero := arena.hero
			hero._command = "jab"
			hero._recent = ["flying_kick", "drop_kick", "flying_kick", "drop_kick"]
			hero._repeat_ticks = Hero.REPEAT_MEMORY
			hero._loose_hits = Hero.LOOSE_LIMIT
			arena.combo_hits = 12
			if id == "rocket_kick":
				hero._chain_hits = Hero.FINISHER_CHAIN
			_play(arena, "5j 6*8 6a" if id == "drop_kick" else "2 2 3 3 6b", side)
			_play_until_down(arena, side)
			var what := "%s on a %s (side %d)" % [id, "Spitter" if spits else "zombie", side]
			var dead := int(not target.is_alive()) + int(not second.is_alive())
			_check(_started.back() == id, "%s comes out, got %s" % [what, _started])
			_check(dead == (2 if id == "rocket_kick" else 1), "%s always kills, killed %d" % [what, dead])
			_check(hero.state == Hero.State.DOWN, "%s leaves him down" % what)


func _the_rocket_kick_goes_through_a_crowd(side: int) -> void:
	var arena := _arena(side, 22.0)
	_add_partner(arena, 300.0 + 50.0 * side)
	_add_partner(arena, 300.0 + 64.0 * side)
	_play(arena, "5a 5*6 5a 5*4 2 2 3 3 6b", side)
	_play_until_down(arena, side)
	_check(_started.back() == "rocket_kick", "the chain ends in a rocket kick (side %d)" % side)
	_check(arena.combo_hits == 5, "rocket kick hits 3 in a line (side %d), got %d" % [side, arena.combo_hits - 2])
	_check(arena.hero.state == Hero.State.DOWN, "a rocket kick leaves the hero down (side %d)" % side)


func _the_drop_kick_flies_far(side: int) -> void:
	var arena := _arena(side, 300.0)
	var from := arena.hero.position.x
	_play(arena, "5j 5*14 5b", side)
	_play_until_down(arena, side)
	var travel := (arena.hero.position.x - from) * side
	_check(travel > 40.0, "a drop kick carries the hero far (side %d), got %d" % [side, travel])


## Returns the farthest the hero got on the way.
func _play_until_down(arena: Arena, side: int) -> float:
	var farthest := arena.hero.position.x
	for i in 90:
		if arena.hero.state == Hero.State.DOWN:
			break
		_play(arena, "5", side)
		if (arena.hero.position.x - farthest) * side > 0.0:
			farthest = arena.hero.position.x
	return farthest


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
		# Big axe swings are slower on purpose.
		var limit := 15 if move.id == HeroMoves.AXE_HEAVY else 9 if move.id == "axe_swing" else 8
		# Sparda's Sword is heavy: strong, but every swing starts late.
		if SpardaMoves.uses_sword(move):
			limit = 16
		# The haymaker is slow on purpose, and the slip protects him from the start.
		if move.dodges != Vector2i.ZERO or move.id == HeroMoves.HAYMAKER or move.finishes == HeroMoves.HAYMAKER:
			limit = 37
		# The coach's big punches are slow too, and the haymaker can't be stopped.
		if move.id == "coach_hammer" or move.finishes in ["coach_uppercut", "coach_charge"]:
			limit = 10
		if move.is_armored:
			limit = 48
		_check(move.startup_ticks() <= limit, "%s starts quickly" % move.id)
	# A press just before landing or before a move ends must not be lost.
	arena = _arena(1, 300.0)
	_play(arena, "5b 5*18 5a 5*8", 1)
	_check(_started == ["front_kick", "jab"], "early press comes out after a miss, got %s" % [_started])


func _extra_presses_do_not_block_later_ones() -> void:
	var arena := _arena(1, 18.0)
	_play(arena, "5a 5*6 5a 5*6 5a 5*4 5a 5*2 2 2 3 3 6b 5*20", 1)
	_check(_started.back() == "rocket_kick", "an extra press does not eat a special, got %s" % [_started])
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
		_add_partner(arena, x)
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


func _zombie_walks_up_and_attacks(side: int) -> void:
	var arena := _arena(side, 120.0, true)
	var seen := _watch(arena, 400, side)
	_check(Zombie.State.LUNGE in seen, "zombie walks up and lunges (side %d)" % side)
	_check(arena.hero.health < Hero.MAX_HEALTH, "standing still gets the hero hurt (side %d)" % side)


func _lunge_can_be_dodged_and_interrupted(side: int) -> void:
	# Jump over it: the zombie flies past and lies on its face, open to a low kick.
	var arena := _lunging(side)
	_play(arena, "5*18 5j 5*36", side)
	_check(arena.hero.health == Hero.MAX_HEALTH, "a jump clears the lunge (side %d)" % side)
	_check(arena.zombies[0].state == Zombie.State.PRONE, "a missed lunge ends face down (side %d)" % side)
	arena = _arena(side, 20.0)
	arena.zombies[0].state = Zombie.State.PRONE
	_play(arena, "2 2b 2*10", side)
	_check(arena.combo_hits == 1, "a low kick reaches a zombie on the ground (side %d)" % side)
	arena = _arena(side, 20.0)
	arena.zombies[0].state = Zombie.State.PRONE
	_play(arena, "5a 5*10", side)
	_check(arena.combo_hits == 0, "a jab goes over a zombie on the ground (side %d)" % side)
	# Or hit it first.
	arena = _arena(side, 24.0, true)
	arena.zombies[0].attack_delay = 0
	_play(arena, "5*3 5b 5*50", side)
	_check(arena.hero.health == Hero.MAX_HEALTH, "a kick stops the wind-up (side %d)" % side)


func _grab_is_broken_by_mashing(side: int) -> void:
	var arena := _grabbed(side)
	_check(arena.hero.state == Hero.State.GRABBED, "zombie grabs up close (side %d)" % side)
	_play(arena, "5*60", side)
	_check(arena.hero.state == Hero.State.GRABBED, "the grab holds without mashing (side %d)" % side)
	_check(arena.hero.health < Hero.MAX_HEALTH, "a grab hurts (side %d)" % side)
	var hero_x := arena.hero.position.x
	for i in 7:
		_play(arena, "5a 5*5", side)
	_play(arena, "5*20", side)
	_check(arena.hero.position.x == hero_x, "breaking free does not move the hero (side %d)" % side)
	_check(arena.hero.state != Hero.State.GRABBED, "mashing breaks free (side %d)" % side)
	var zombie := arena.zombies[0]
	_check((zombie.position.x - arena.hero.position.x) * side > 20.0, "breaking free throws the zombie off (side %d)" % side)


func _long_fights_never_lock_up() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 11
	var arena := _arena(1, 60.0, true)
	var stuck := 0
	var longest := 0
	for i in 12000:
		if arena.axes.is_empty():
			arena.add_axe(arena.hero.position.x)
		if arena.zombies.size() < 4:
			arena.add_zombie(300.0 + random.randi_range(-200, 200))
		arena.hero.health = Hero.MAX_HEALTH
		var pressed: Array[String] = []
		for button in InputFrame.BUTTONS:
			if random.randf() < 0.06:
				pressed.append(button)
		arena.step(InputFrame.create(Vector2i(random.randi_range(-1, 1), random.randi_range(0, 1)), pressed))
		# Attacks and jumps are the player's own doing, so only count lost control.
		var helpless := arena.hero.state in [
			Hero.State.HURT, Hero.State.GRABBED, Hero.State.KNOCKED_OUT, Hero.State.STUCK, Hero.State.DOWN]
		stuck = stuck + 1 if helpless else 0
		longest = maxi(longest, stuck)
	_check(longest < 240, "the hero always gets control back, longest wait %d ticks" % longest)


func _a_grab_during_a_hit_freeze_can_be_mashed() -> void:
	var arena := _arena(1, 14.0, true)
	arena.hero.hitstop = 10
	arena.zombies[0].facing = -1
	arena.hero.get_grabbed(arena.zombies[0])
	_play(arena, "5a 5a 5a", 1)
	_check(arena.hero.struggle > 0.5, "presses count when a grab lands during a hit freeze, got %.2f" % arena.hero.struggle)


func _axe_moves_and_chains(side: int) -> void:
	var expected: Dictionary[String, Array] = {
		"5a": ["axe_chop"], "5b": ["axe_swing"], "2 2a": ["sweep"],
		"5ab": ["axe_heavy"], "5a 5b": ["axe_chop", "axe_heavy"],
		"5b 5 5 5a": ["axe_swing", "axe_heavy"],
		"5a 5*8 5a 5*8 5b": ["axe_chop", "axe_rise", "axe_swing"],
		"5a 5*8 5b": ["axe_chop", "axe_swing"],
		"5a 5*8 5a 5*8 5ab": ["axe_chop", "axe_rise", "axe_heavy"],
		"2b 5*8 5b": ["low_kick", "axe_swing"],
		"5a 5*8 2 2 3 3 6b": ["axe_chop", "flying_kick"],
	}
	for script in expected:
		var arena := _arena(side, 18.0)
		arena.hero.has_axe = true
		var best := [0]
		arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
		_play(arena, script + " 5*60", side)
		_check(_started == expected[script], "axe: %s (side %d) gives %s, got %s" % [script, side, expected[script], _started])
		var hits: int = expected[script].size()
		if script in ["5a 5b", "5b 5 5 5a"]:
			hits = 1
		_check(best[0] == hits, "axe: %s (side %d) is a %d hit combo, got %d" % [script, side, hits, best[0]])
		_check(arena.hero.has_axe, "swinging keeps the axe")
	for pair: Array in [["axe_chop", "cross"], ["axe_swing", "front_kick"], ["axe_heavy", "uppercut"]]:
		_check(HeroMoves.named(pair[0]).hit.damage > HeroMoves.named(pair[1]).hit.damage, "%s hits harder than %s" % pair)
	var bare := _arena(side, 300.0)
	_play(bare, "5ab 5*3", side)
	_check(_started == ["jab"], "both buttons do nothing special without the axe, got %s" % [_started])


func _thrown_axe_kills_one_zombie(side: int) -> void:
	var arena := _arena(side, 80.0, true)
	var behind := arena.add_zombie(300.0 + 110.0 * side)
	arena.hero.has_axe = true
	_play(arena, "5t 5*30", side)
	_check(not arena.zombies[0].is_alive(), "a thrown axe kills at full health (side %d)" % side)
	_check(behind.is_alive(), "a thrown axe stops at the first zombie (side %d)" % side)
	_check(not arena.hero.has_axe and arena.axes.is_empty() and arena.thrown_axes.is_empty(), "a thrown axe leaves nothing behind (side %d)" % side)
	arena = _arena(side, 1500.0)
	arena.hero.has_axe = true
	_play(arena, "5t 5*100 5t 5*10", side)
	_check(arena.thrown_axes.is_empty() and _started == ["axe_throw"], "a missed axe is gone too (side %d)" % side)
	# After a swing connects, at any moment.
	for wait: int in [2, 6, 9, 14, 20, 26]:
		arena = _arena(side, 18.0)
		arena.hero.has_axe = true
		_play(arena, "5b 5*%d 5t 5*30" % wait, side)
		_check(_started == ["axe_swing", "axe_throw"], "a throw %d ticks after a swing comes out (side %d), got %s" % [wait, side, _started])
	# A dead zombie in the air must not soak it up, and one on the ground must not dodge it.
	arena = _arena(side, 40.0, true)
	behind = arena.add_zombie(300.0 + 70.0 * side)
	arena.zombies[0].health = 0
	arena.zombies[0].state = Zombie.State.AIRBORNE
	arena.zombies[0].position.y = -8.0
	arena.zombies[0].velocity.y = -3.0
	arena.hero.has_axe = true
	_play(arena, "5t 5*30", side)
	_check(not behind.is_alive(), "a thrown axe passes a dead zombie (side %d)" % side)
	arena = _arena(side, 60.0, true)
	arena.zombies[0].state = Zombie.State.PRONE
	arena.hero.has_axe = true
	_play(arena, "5t 5*30", side)
	_check(not arena.zombies[0].is_alive(), "a thrown axe hits a zombie on the ground (side %d)" % side)
	# Point blank, with a zombie right in front.
	arena = _arena(side, 12.0, true)
	arena.hero.has_axe = true
	_play(arena, "5t 5*20", side)
	_check(not arena.zombies[0].is_alive(), "a thrown axe works point blank (side %d)" % side)


func _axe_is_picked_up_only_when_close() -> void:
	var arena := _arena(1, 1500.0)
	arena.add_axe(360.0)
	_play(arena, "5e 5*20", 1)
	_check(not arena.hero.has_axe, "an axe out of reach stays on the street")
	_play(arena, "6*30 5e 5", 1)
	_check(arena.hero.has_axe and arena.axes.is_empty(), "an axe in reach is picked up")
	arena.add_axe(arena.hero.position.x)
	_play(arena, "5e 5*5", 1)
	_check(arena.axes.size() == 1, "a second axe stays while one is held")


func _the_drop_kick_kills_and_leaves_the_hero_down(side: int) -> void:
	var arena := _arena(side, 54.0)
	arena.zombies[0].fights_back = true
	arena.zombies[0].attack_delay = 9999
	var second := arena.add_zombie(arena.zombies[0].position.x + 4.0 * side)
	second.attack_delay = 9999
	_play(arena, "5j 6*14 6a", side)
	var hero := arena.hero
	for i in 90:
		if hero.state != Hero.State.DOWN:
			_play(arena, "5", side)
	_check(hero.state == Hero.State.DOWN, "a drop kick leaves the hero down (side %d)" % side)
	var dead := 0
	for zombie in [arena.zombies[0], second]:
		dead += int(not zombie.is_alive())
	_check(dead == 1, "a drop kick kills one zombie, killed %d (side %d)" % [dead, side])
	_play(arena, "6a 6j 4b 5*20", side)
	_check(hero.state == Hero.State.DOWN and hero.can_be_attacked(), "mashing doesn't cut the fall short (side %d)" % side)
	for zombie in arena.zombies:
		zombie.position.x += 400.0 * side
	_play(arena, "5*60", side)
	_check(hero.state == Hero.State.FREE, "the hero gets back up (side %d)" % side)


func _the_fourth_axe_hit_sticks(side: int) -> void:
	var arena := _bloody_axe(side)
	var zombie := arena.zombies[0]
	var hero := arena.hero
	_play(arena, "5b 5*14", side)
	_check(hero.state == Hero.State.STUCK and zombie.state == Zombie.State.STUCK, "the fourth axe hit sticks (side %d)" % side)
	_play(arena, "5a 6j 4 5*8", side)
	_check(hero.state == Hero.State.STUCK, "nothing but a kick frees the axe (side %d)" % side)
	var launched := false
	_play(arena, "5b", side)
	for i in 40:
		_play(arena, "5", side)
		launched = launched or zombie.state == Zombie.State.AIRBORNE
	_check(launched, "the kick sends the zombie flying (side %d)" % side)
	_check(_started.back() == "axe_kick_free" and hero.state != Hero.State.STUCK, "kicking frees the axe (side %d)" % side)
	_check(zombie.state != Zombie.State.STUCK and hero.has_axe, "the zombie comes off and the hero keeps the axe (side %d)" % side)
	_play(arena, "5*60", side)
	_check(hero.state == Hero.State.FREE and not hero.axe_is_bloody(), "the count starts over (side %d)" % side)


func _the_axe_comes_free_alone_or_when_hurt() -> void:
	var arena := _bloody_axe(1)
	_play(arena, "5b 5*130", 1)
	_check(_started.back() == "axe_kick_free", "the hero frees the axe alone in the end")
	arena = _bloody_axe(1)
	_play(arena, "5b 5*14", 1)
	arena.hero.take_hit(10, -1, 0)
	_check(arena.zombies[0].state == Zombie.State.STUNNED and arena.hero.has_axe, "a hit on the hero lets the zombie go")
	arena = _bloody_axe(1)
	_play(arena, "5b 5*14", 1)
	arena.hero.lose_health(Hero.MAX_HEALTH)
	_play(arena, "5*60", 1)
	_check(arena.zombies[0].state != Zombie.State.STUCK, "a knockout lets the zombie go")
	arena = _bloody_axe(1)
	arena.zombies[0].fights_back = true
	arena.zombies[0].health = 1
	_play(arena, "5b 5*14", 1)
	_check(arena.zombies[0].state == Zombie.State.STUCK, "a dead zombie stays on the axe")
	_play(arena, "5b 5*300", 1)
	_check(arena.zombies.is_empty(), "a dead zombie is cleared after the kick")


func _the_kick_is_never_lost() -> void:
	var arena := _bloody_axe(1)
	_play(arena, "5b 5*14 5a 5a 5b 5a 5*25", 1)
	_check(_started.back() == "axe_kick_free", "other presses don't swallow the kick")


func _a_quick_kick_beats_the_crowd() -> void:
	for gap: float in [-52.0, -30.0, -20.0, 20.0, 30.0, 44.0, 52.0]:
		var arena := _bloody_axe(1)
		var other := arena.add_zombie(arena.hero.position.x + gap)
		other.attack_delay = 12
		_play(arena, "5b 5*24", 1)
		if arena.hero.state != Hero.State.STUCK and _started.back() != "axe_kick_free":
			_check(false, "the axe did not stick with a zombie at %d" % gap)
		_play(arena, "5b", 1)
		for i in 60:
			if arena.hero.state == Hero.State.FREE:
				break
			_play(arena, "5", 1)
		_check(arena.hero.health == Hero.MAX_HEALTH and arena.hero.state == Hero.State.FREE, "a quick kick gets out before a zombie at %d attacks" % gap)


func _late_and_wasted_drop_kicks() -> void:
	for wait in range(28, 40):
		var arena := _arena(1, 1500.0)
		_play(arena, "5j 5*%d 5a" % wait, 1)
		var kicked := false
		var fell := false
		for i in 60:
			_play(arena, "5", 1)
			kicked = kicked or arena.hero.is_hitting() and arena.hero.move.is_air
			fell = fell or arena.hero.state == Hero.State.DOWN
		_check(kicked == fell and not _started.is_empty(), "an attack %d ticks into a jump never falls without kicking" % wait)
	var arena := _arena(1, 60.0)
	var corpse := arena.zombies[0]
	corpse.fights_back = true
	var living := arena.add_zombie(corpse.position.x + 6.0)
	corpse.attack_delay = 9999
	living.attack_delay = 9999
	_play(arena, "5j 6*22", 1)
	corpse.take_hit(HeroMoves.thrown_axe_hit, Zombie.MAX_HEALTH, 1)
	corpse.hitstop = 0
	corpse.velocity = Vector2(0, -3)
	_play(arena, "6a 5*30", 1)
	_check(not living.is_alive(), "a drop kick goes past a dead zombie")


func _a_blow_does_not_help_the_hero_up() -> void:
	var arena := _arena(1, 1500.0)
	_play(arena, "5j 5*14 5a", 1)
	for i in 90:
		if arena.hero.state != Hero.State.DOWN:
			_play(arena, "5", 1)
	_check(arena.hero.take_hit(10, 1, 0), "the hero can be hurt while down")
	_play(arena, "5*40", 1)
	_check(arena.hero.state == Hero.State.DOWN and arena.hero.health == 84, "a blow keeps the hero down")
	_check(not arena.hero.take_hit(10, 1, 0), "but only lands once")
	_play(arena, "5*50", 1)
	_check(arena.hero.state == Hero.State.FREE, "and the hero still gets up")


func _other_hits_wipe_the_axe() -> void:
	var arena := _bloody_axe(1)
	_play(arena, "2b 5*50", 1)
	_check(not arena.hero.axe_is_bloody(), "a kick resets the count")


## An axe that has landed three hits in a row on a training partner.
func _bloody_axe(side: int) -> Arena:
	var arena := _arena(side, 18.0)
	arena.hero.has_axe = true
	for i in 3:
		arena.zombies[0].position.x = arena.hero.position.x + 18.0 * side
		_play(arena, "5a 5*60", side)
	arena.zombies[0].position.x = arena.hero.position.x + 18.0 * side
	_check(arena.hero.axe_is_bloody(), "three axe hits bloody the axe (side %d)" % side)
	return arena


func _a_missed_drop_kick_is_open_to_attack() -> void:
	var arena := _arena(1, 1500.0)
	_play(arena, "5j 5*14 5a", 1)
	for i in 90:
		if arena.hero.state != Hero.State.DOWN:
			_play(arena, "5", 1)
	_check(arena.hero.state == Hero.State.DOWN, "a missed drop kick leaves the hero down")
	var zombie := arena.add_zombie(arena.hero.position.x + 30.0)
	zombie.attack_delay = 0
	_play(arena, "5*50", 1)
	_check(arena.hero.health < Hero.MAX_HEALTH or arena.hero.state == Hero.State.GRABBED, "a zombie can punish it")


func _repeats_are_shrugged_off(side: int) -> void:
	var limits: Dictionary[String, int] = {
		"5b 5*45": 3, "2a 2*120": 3, "2 2 3 3 6a 5*120": 2, "2 2 1 1 4b 5*120": 2, "6 6 5 2 2 3a 5*120": 2,
	}
	for script in limits:
		var arena := _arena(side, 18.0)
		var landed := [0]
		var shrugged := [0]
		arena.hit_landed.connect(func(_at: Vector2, _hit: Hit) -> void: landed[0] += 1)
		arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
		for i in limits[script] + 1:
			arena.zombies[0].position.x = arena.hero.position.x + 18.0 * side
			_play(arena, script, side)
		_check(landed[0] == limits[script] and shrugged[0] == 1, "%s (side %d) lands %d times, then is shrugged off, got %d and %d" % [script, side, limits[script], landed[0], shrugged[0]])


func _loose_hits_stop_working_until_a_combo(side: int) -> void:
	var arena := _arena(side, 18.0)
	var shrugged := [0]
	arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
	var near := func(script: String) -> void:
		arena.zombies[0].position.x = arena.hero.position.x + 18.0 * side
		_play(arena, script, side)
	for i in Hero.LOOSE_LIMIT:
		near.call("5a 5*45" if i % 2 == 0 else "5b 5*45")
	_check(shrugged[0] == 0, "the first loose hits land (side %d)" % side)
	near.call("2a 2*60")
	_check(shrugged[0] == 1, "one loose hit too many is shrugged off (side %d)" % side)
	near.call("2 2 3 3 6a 5*90")
	_check(shrugged[0] == 1 and not arena.hero.are_zombies_used_to_him(), "a special gets through and starts over (side %d)" % side)
	arena.hero._loose_hits = Hero.LOOSE_LIMIT
	near.call("5a 5*6 5a 5*6 5b 5*40")
	_check(shrugged[0] == 3 and not arena.hero.are_zombies_used_to_him(), "the third move of a chain gets through (side %d), shrugged %d" % [side, shrugged[0]])
	arena.hero._loose_hits = Hero.LOOSE_LIMIT
	_play(arena, "5*%d" % (Hero.LOOSE_MEMORY + 1), side)
	_check(not arena.hero.are_zombies_used_to_him(), "zombies forget a loose hit after a while (side %d)" % side)


func _the_axe_breaks_after_its_last_hit(side: int) -> void:
	var arena := _arena(side, 18.0)
	var hero := arena.hero
	hero.has_axe = true
	var broke := [0]
	hero.axe_broke.connect(func() -> void: broke[0] += 1)
	_play(arena, "5*5", side)
	arena.zombies[0].position.x += 200.0 * side
	_play(arena, "5b 5*60", side)
	_check(hero._axe_wear == 0, "a swing that misses doesn't wear the axe (side %d)" % side)
	hero._axe_wear = Hero.AXE_LIFE - 1
	arena.zombies[0].position.x = hero.position.x + 18.0 * side
	_play(arena, "5b 5*60", side)
	_check(broke[0] == 1 and not hero.has_axe, "the axe breaks after its last hit (side %d)" % side)
	arena.zombies[0].position.x = hero.position.x + 18.0 * side
	_started.clear()
	_play(arena, "5b 5*60", side)
	_check(_started == ["front_kick"], "he fights on with his hands (side %d), got %s" % [side, _started])
	arena.add_axe(hero.position.x)
	_play(arena, "5*2 5e 5*5", side)
	_check(hero.has_axe and hero._axe_wear == 0, "a new axe is whole (side %d)" % side)


func _ten_real_hits_break_the_axe() -> void:
	var arena := _arena(1, 18.0)
	var hero := arena.hero
	hero.has_axe = true
	var swings := [0]
	hero.axe_worn.connect(func(_left: int) -> void: swings[0] += 1)
	for script in ["5b 5*60", "2 2 3 3 6a 5*90", "5a 5*4 5a 5*60", "5j 5*8 2*3 2b 5*120", "2 2 3 3 6a 5*90", "5b 5*60",
			"5a 5*4 5a 5*60", "2 2 3 3 6a 5*90", "5b 5*60", "5a 5*60", "2 2 3 3 6a 5*90", "5b 5*60", "5b 5*60"]:
		arena.zombies[0].position.x = hero.position.x + 18.0
		_play(arena, script, 1)
	_check(swings[0] == Hero.AXE_LIFE and not hero.has_axe, "ten real hits break the axe, got %d" % swings[0])


func _pressing_early_does_not_break_the_axe_mid_swing() -> void:
	var arena := _arena(1, 18.0)
	arena.hero.has_axe = true
	arena.hero._axe_wear = Hero.AXE_LIFE - 1
	_play(arena, "5b 5*12", 1)
	_check(arena.hero._contact and arena.hero.state == Hero.State.ATTACK, "the last swing has hit and is still going")
	_play(arena, "5b 5b", 1)
	_check(arena.hero.has_axe, "a press he can't use yet doesn't break the axe")


func _loose_rule_corner_cases() -> void:
	var arena := _arena(1, 18.0)
	arena.hero.has_axe = true
	arena.hero._loose_hits = Hero.LOOSE_LIMIT
	arena.hero._axe_hits = Hero.CLEAN_AXE_HITS
	arena.hero._loose_ticks = -200
	_play(arena, "5b 5*30", 1)
	_check(arena.hero.state != Hero.State.STUCK and arena.combo_hits == 0, "a loose hit too many can't get stuck either")
	var slam := _arena(1, 18.0)
	slam.hero.has_axe = true
	slam.hero._loose_hits = Hero.LOOSE_LIMIT - 1
	_play(slam, "5a 5*10 5a 5*10 5ab 5*30", 1)
	_check(_started.back() == "axe_heavy" and slam.hero._loose_hits == 0, "a slam can be the third move of a chain, %s left %d" % [_started, slam.hero._loose_hits])
	var kick := _arena(1, 18.0)
	kick.hero.has_axe = true
	kick.hero._axe_hits = Hero.CLEAN_AXE_HITS
	kick.hero._loose_hits = Hero.LOOSE_LIMIT - 1
	var shrugged := [0]
	kick.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
	_play(kick, "5b 5*30 5b 5*30", 1)
	_check(HeroMoves.AXE_KICK_FREE in _started and shrugged[0] == 0, "kicking the axe free always works")


## Starts the zombie's attack, waits, and presses parry on that tick of it.
func _parry_at(side: int, attack: Zombie.State, wait: int) -> Arena:
	var arena := _arena(side, 30.0 if attack == Zombie.State.LUNGE_WINDUP else 14.0, true)
	arena.zombies[0].attack_delay = 9999
	arena.zombies[0]._enter(attack)
	_play(arena, "5*%d 5p" % wait, side)
	return arena


func _a_timed_parry_stops_every_attack(side: int) -> void:
	for attack: Zombie.State in [Zombie.State.LUNGE_WINDUP, Zombie.State.GRAB_WINDUP]:
		var worked := 0
		for wait in range(10, 50):
			var arena := _parry_at(side, attack, wait)
			var parries := [0]
			arena.hero.parried.connect(func(_at: Vector2) -> void: parries[0] += 1)
			_play(arena, "5*20", side)
			if parries[0] == 1:
				worked += 1
				_check(arena.hero.health == Hero.MAX_HEALTH and arena.hero.state != Hero.State.GRABBED, "a parry takes no damage (side %d)" % side)
				_check(arena.zombies[0].state == Zombie.State.STUNNED, "a parry stuns the zombie (side %d)" % side)
		_check(worked >= Hero.PARRY_WINDOW - 1 and worked <= Hero.PARRY_WINDOW + 1, "the parry window is %d ticks (side %d), got %d" % [Hero.PARRY_WINDOW, side, worked])


func _a_late_or_early_parry_fails(side: int) -> void:
	var early := _parry_at(side, Zombie.State.LUNGE_WINDUP, 2)
	_play(early, "5*60", side)
	_check(early.hero.health < Hero.MAX_HEALTH, "an early parry leaves the hero open (side %d)" % side)
	var missed := _arena(side, 300.0)
	_play(missed, "5p 5*12 5a 5*4", side)
	_check(missed.hero.state == Hero.State.PARRY and _started.is_empty(), "a missed parry can't be cancelled (side %d)" % side)
	_play(missed, "5*30", side)
	_check(missed.hero.state == Hero.State.FREE, "a missed parry ends (side %d)" % side)
	_play(missed, "5p 5*2", side)
	_check(missed.hero.state == Hero.State.FREE, "no second parry right after a miss (side %d)" % side)
	_play(missed, "5a 5*20", side)
	_check(_started == ["jab"], "he can still attack while the parry is away (side %d)" % side)
	_play(missed, "5*%d 5p 5*2" % Hero.PARRY_COOLDOWN, side)
	_check(missed.hero.state == Hero.State.PARRY, "the parry comes back (side %d)" % side)
	var again := _parry_at(side, Zombie.State.LUNGE_WINDUP, 24)
	_play(again, "5*20", side)
	_check(again.hero.parry_cooldown == 0, "a parry that works has no cooldown (side %d)" % side)


func _a_good_parry_covers_every_side(side: int) -> void:
	var both := 0
	for wait in range(5, 45):
		var arena := _arena(side, 24.0, true)
		for zombie: Zombie in [arena.zombies[0], arena.add_zombie(arena.hero.position.x - 24.0 * side)]:
			zombie.attack_delay = 9999
			zombie.facing = signi(int(arena.hero.position.x - zombie.position.x))
			zombie._enter(Zombie.State.LUNGE_WINDUP)
		_play(arena, "5*%d 5p 5*20" % wait, side)
		both += int(arena.zombies.all(func(zombie: Zombie) -> bool: return zombie.state == Zombie.State.STUNNED) and arena.hero.health == Hero.MAX_HEALTH)
	_check(both >= Hero.PARRY_WINDOW - 2, "one parry stops lunges from both sides (side %d), %d ticks" % [side, both])


func _a_good_parry_has_no_cooldown(side: int) -> void:
	# Tapping twice, before and during the freeze, isn't a second, missed parry.
	var twice := _parry_at(side, Zombie.State.LUNGE_WINDUP, 24)
	var parries := [0]
	twice.hero.parried.connect(func(_at: Vector2) -> void: parries[0] += 1)
	while parries[0] == 0 and twice.hero.state == Hero.State.PARRY:
		_play(twice, "5p", side)
	_play(twice, "5p 5 5p 5*14", side)
	_check(parries[0] == 1 and twice.hero.state == Hero.State.PARRIED, "a double tap is still one good parry (side %d)" % side)
	_play(twice, "5*8 5p 5*2", side)
	_check(twice.hero.state == Hero.State.PARRY, "he can parry again right after a good parry (side %d)" % side)
	_play(twice, "5*15", side)
	_check(twice.hero.parry_cooldown == 0, "missing right after a good parry has no cooldown (side %d)" % side)


func _he_can_parry_in_the_air(side: int) -> void:
	var stopped := 0
	for i in 600:
		var wait := i / 30 * 2
		var arena := _acid_on_its_way(side, 60.0)
		var parries := [0]
		arena.hero.parried.connect(func(_at: Vector2) -> void: parries[0] += int(not arena.hero.on_ground()))
		_play(arena, "5*%d 5j 5*%d 5p 5*60" % [wait, 3 + i % 30], side)
		if parries[0] == 1:
			stopped += 1
			_check(arena.hero.health == Hero.MAX_HEALTH and arena.hero.state == Hero.State.FREE, "he lands safely after parrying in the air (side %d)" % side)
	_check(stopped >= 5, "acid can be parried in the air (side %d), %d ways" % [side, stopped])
	for wait in range(1, 40):
		var above := _arena(side, 14.0, true)
		above.zombies[0].attack_delay = 9999
		above.zombies[0]._enter(Zombie.State.GRAB_WINDUP)
		_play(above, "5*%d 5j 5*9 5p 5*8" % wait, side)
		_check(above.hero.state != Hero.State.PARRIED, "a grab below him can't be parried (side %d)" % side)
	var missed := _arena(side, 300.0)
	_play(missed, "5j 5*8 5p 5*20", side)
	_check(missed.hero.state == Hero.State.PARRY and missed.hero.parry_cooldown > 0, "a missed parry in the air costs the same (side %d)" % side)
	_play(missed, "5*40", side)
	_check(missed.hero.state == Hero.State.FREE and missed.hero.on_ground(), "he gets back to normal after it (side %d)" % side)


func _gun_arena(side: int, distance: float, gun: Gun) -> Arena:
	var arena := _arena(side, distance)
	arena.hero.gun = gun
	return arena


func _shots(side: int) -> void:
	var arena := _gun_arena(side, 120.0, Gun.handgun())
	_add_partner(arena, 300.0 + 150.0 * side)
	_play(arena, "5f*8 5fa 5f*3", side)
	_check(arena.zombies[0].health < Zombie.MAX_HEALTH and arena.zombies[1].health == Zombie.MAX_HEALTH, "a handgun bullet stops at the first zombie (side %d)" % side)
	_check(arena.hero.gun.bullets == 3, "a shot uses one bullet (side %d)" % side)
	arena = _gun_arena(side, 120.0, Gun.rifle())
	_add_partner(arena, 300.0 + 150.0 * side)
	_add_partner(arena, 300.0 - 60.0 * side)
	_play(arena, "5f*8 5fa 5f*3", side)
	_check(arena.zombies[0].health < Zombie.MAX_HEALTH and arena.zombies[1].health < Zombie.MAX_HEALTH, "a rifle bullet goes through the line (side %d)" % side)
	_check(arena.zombies[2].health == Zombie.MAX_HEALTH, "nothing behind him is hit (side %d)" % side)
	arena = _gun_arena(side, 120.0, Gun.handgun())
	_play(arena, "8f*20 5fa 5f*3", side)
	_check(arena.hero.aim_step == Gun.HIGHEST, "up raises the gun (side %d)" % side)
	_check(arena.zombies[0].health == Zombie.MAX_HEALTH, "a shot into the sky hits nobody on the ground (side %d)" % side)
	arena = _gun_arena(side, 12.0, Gun.handgun())
	_play(arena, "5f*8 5fa 5f*3", side)
	_check(arena.zombies[0].health < Zombie.MAX_HEALTH, "a zombie right against him is hit (side %d)" % side)
	_play(arena, "5*20", side)
	_check(arena.hero.state == Hero.State.FREE, "letting go lowers the gun (side %d)" % side)


func _a_shot_carries_the_combo(side: int) -> void:
	var arena := _gun_arena(side, 18.0, Gun.handgun())
	_play(arena, "5a 5*6 5a 5*8 5f*12 5fa 5f*4 5*13 2 2 3 3 6a 5*30", side)
	_check(_started == ["jab", "cross", "battering_ram"] and arena.combo_hits == 4, "jab, cross, shot, finisher is one combo (side %d), %d hits of %s" % [side, arena.combo_hits, _started])


func _an_empty_gun_is_a_club(side: int) -> void:
	for gun: Gun in [Gun.handgun(), Gun.rifle()]:
		gun.bullets = 0
		var arena := _gun_arena(side, 18.0, gun)
		_play(arena, "5f*8 5fa 5f*16", side)
		_check(_started == [gun.empty_move] and arena.zombies[0].health < Zombie.MAX_HEALTH, "an empty %s hits like a club (side %d)" % [gun.id, side])


func _a_club_hit_leads_to_a_kick(side: int) -> void:
	for gun: Gun in [Gun.handgun(), Gun.rifle()]:
		gun.bullets = 0
		var arena := _gun_arena(side, 18.0, gun)
		_play(arena, "5f*8 5fa 5*12 5b 5*20", side)
		_check(_started == [gun.empty_move, "front_kick"], "%s leads to a front kick (side %d), %s" % [gun.empty_move, side, _started])


func _a_shot_cannot_revive_an_old_chain(side: int) -> void:
	var arena := _gun_arena(side, 18.0, Gun.handgun())
	_play(arena, "5a 5*6 5a 5*200", side)
	arena.hero._loose_hits = Hero.LOOSE_LIMIT
	arena.hero._loose_ticks = 0
	_play(arena, "5f*8 5fa 5f*4 5*14 5a 5*20", side)
	_check(_started[-1] == "jab" and arena.hero._loose_hits >= Hero.LOOSE_LIMIT - 1, "a lone shot doesn't revive an old chain (side %d), %s" % [side, _started])


func _an_axe_after_a_shot_works(side: int) -> void:
	var arena := _gun_arena(side, 18.0, Gun.handgun())
	arena.add_axe(arena.hero.position.x)
	_play(arena, "5f*8 5fa 5f*4 5*11 5e 5ab 5*20", side)
	_check(arena.hero.has_axe and _started == [HeroMoves.AXE_HEAVY], "a heavy swing right after a shot (side %d), %s" % [side, _started])


func _a_worn_out_axe_is_not_dropped() -> void:
	var arena := _arena(1, 400.0)
	arena.hero.has_axe = true
	arena.hero._axe_wear = Hero.AXE_LIFE
	arena.add_gun(Gun.handgun(), arena.hero.position.x)
	arena.hero._take(CarriedWeapon.of_gun(Gun.rifle()))
	_check(arena.axes.is_empty() and not arena.hero.has_axe, "a worn-out axe breaks instead of landing on the street")


func _a_rocket_blows_up_in_view() -> void:
	var run := StreetRun.new()
	root.add_child(run.arena)
	run.arena.hero.gun = Gun.bazooka()
	var blast := [0.0]
	run.arena.exploded.connect(func(at: Vector2) -> void: blast[0] = at.x)
	for i in 120:
		var pressed: Array[String] = ["shoot"]
		if i == 10:
			pressed.append("attack_a")
		run.step(InputFrame.create(Vector2i.ZERO, pressed))
	_check(blast[0] > StreetRun.START_X and blast[0] < run.view_left() + StreetRun.VIEW + 20.0, "a rocket blows up at the edge of the screen, at %d" % blast[0])
	run.arena.free()


func _he_carries_one_big_weapon() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	arena.add_axe(305.0).wear = 3
	arena.axes[0].blood = 2
	arena.add_gun(Gun.rifle(), 300.0)
	_play(arena, "5 5e 5", 1)
	_check(hero.gun != null and hero.weapons().size() == 1, "he picks up the rifle")
	_play(arena, "5e 5", 1)
	_check(hero.gun == null and hero.has_axe and hero._axe_wear == 3 and hero._axe_hits == 2 and arena.guns.size() == 1 and hero.stowed.is_empty(), "the axe replaces the rifle, as worn and bloody as it was")
	_play(arena, "5e 5", 1)
	_check(hero.gun != null and not hero.carries_axe() and arena.axes.size() == 1 and arena.axes[0].wear == 3 and arena.axes[0].blood == 2, "the rifle replaces the axe, which stays as it was")


func _he_carries_two_small_weapons() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	hero.has_axe = true
	for i in 2:
		arena.add_gun(Gun.handgun(), 300.0)
		_play(arena, "5 5e 5", 1)
	_check(hero.weapons().size() == 3 and arena.guns.is_empty() and arena.axes.is_empty(), "an axe and two handguns fit")
	arena.add_gun(Gun.handgun(), 300.0)
	var held := hero.gun
	_play(arena, "5 5e 5", 1)
	_check(hero.weapons().size() == 3 and arena.guns.size() == 1 and arena.guns[0].gun == held, "for a third handgun he drops the one in his hand")
	hero.wear(Hero.PANTS)
	_play(arena, "5 5e 5", 1)
	_check(hero.weapons().size() == 4 and arena.guns.is_empty(), "the pants have room for it")


## The bag and the bar show places, so a weapon must not move while he swaps.
func _weapons_keep_their_places() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	hero.wear(Hero.PANTS)
	arena.add_axe(300.0)
	_play(arena, "5 5e 5", 1)
	var guns: Array[Gun] = []
	for i in 3:
		guns.append(Gun.handgun())
		arena.add_gun(guns[i], 300.0)
		_play(arena, "5 5e 5", 1)
	var bag := BagScreen.new()
	bag.open(hero)
	var used: Array[int] = []
	for swap in 8:
		_play(arena, "5w 5*%d" % (Hero.SWAP_TICKS + 1), 1)
		var places := bag._places()
		for i in 3:
			_check(places[1 + i].weapon != null and places[1 + i].weapon.gun == guns[i], "gun %d stays in its place after swap %d" % [i + 1, swap + 1])
		_check(places[0].weapon != null and places[0].weapon.gun == null, "the axe stays in its place after swap %d" % (swap + 1))
		for i in 4:
			if places[i].weapon and places[i].weapon not in hero.stowed:
				used.append(i)
	_check(used == [0, 1, 2, 3, 0, 1, 2, 3], "the button goes through every place in order: %s" % [used])
	bag._chosen = 2
	bag.drop()
	_check(bag._places()[2].weapon == null and bag._places()[1].weapon.gun == guns[0], "dropping one leaves its place empty")
	var found := Gun.handgun()
	arena.guns.clear()
	arena.add_gun(found, 300.0)
	_play(arena, "5 5e 5", 1)
	_check(bag._places()[2].weapon != null and bag._places()[2].weapon.gun == found, "the next one goes in the empty place")
	var again := _arena(1, 400.0).hero
	Gear.of(hero).give_to(again)
	bag.open(again)
	_check(bag._places()[2].weapon != null and bag._places()[2].weapon.gun == found, "every weapon is in its place on another try")
	bag.free()


func _he_cycles_through_his_weapons(side: int) -> void:
	var arena := _arena(side, 400.0)
	var hero := arena.hero
	hero.has_axe = true
	hero._axe_wear = 4
	hero._axe_hits = 2
	var handgun := Gun.handgun()
	hero.stowed.append(CarriedWeapon.of_gun(handgun))
	_play(arena, "5w 5*%d" % (Hero.SWAP_TICKS + 1), side)
	_check(hero.gun == handgun and not hero.has_axe and hero.carries_axe() and hero.state == Hero.State.FREE, "the button swaps the axe for the handgun (side %d)" % side)
	_play(arena, "5w 5*%d" % (Hero.SWAP_TICKS + 1), side)
	_check(hero.gun == null and hero.has_axe and hero._axe_wear == 4 and hero._axe_hits == 2, "and back, as worn and bloody as before (side %d)" % side)
	hero.stowed.clear()
	_play(arena, "5w 5*30 5a 5*30", side)
	_check(not hero.has_axe and _started == ["jab"], "with only an axe, the button frees his hands (side %d)" % side)
	_play(arena, "5w 5*30 5a 5*30", side)
	_check(hero.has_axe and _started == ["jab", HeroMoves.WITH_AXE["jab"]], "and takes the axe back (side %d), %s" % [side, _started])
	var none := _arena(side, 400.0)
	_play(none, "5w 5*3", side)
	_check(none.hero.state == Hero.State.FREE, "without weapons the button does nothing (side %d)" % side)
	var fight := _arena(side, 18.0)
	fight.hero.gun = Gun.handgun()
	fight.hero.stowed.append(CarriedWeapon.of_axe(0, 0))
	_play(fight, "5a 5*5 5w 5", side)
	_check(fight.hero.state == Hero.State.ATTACK, "he can't swap in the middle of a move (side %d)" % side)
	var hurt := _arena(side, 400.0)
	hurt.hero.has_axe = true
	_play(hurt, "5w 5*4", side)
	hurt.hero.take_hit(1, side, 0)
	_play(hurt, "5*30", side)
	_check(hurt.hero.has_axe, "a hit stops the swap (side %d)" % side)


func _supplies_go_in_the_bag() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	for i in 3:
		arena.add_bullets(300.0)
	_play(arena, "5*2", 1)
	_check(hero.bag_bullets == 12 and arena.bullet_boxes.is_empty(), "he can carry any number of supplies")
	arena.add_gun(Gun.handgun(), 300.0)
	_play(arena, "5 5e 5", 1)
	_check(hero.gun.bullets == 8 and hero.bag_bullets == 8, "the gun loads from the bag")
	hero.gun.bullets = 0
	_play(arena, "5f*%d" % (Hero.RELOAD_TICKS + 8), 1)
	hero.gun.bullets = 0
	hero.bag_bullets = 5
	_play(arena, "5fa 5f*3", 1)
	_check(hero.gun.bullets == 5 and hero.bag_bullets == 0 and _started.is_empty(), "the trigger of an empty gun loads it")
	_play(arena, "5*30", 1)
	hero.gun = null
	hero.stowed = [CarriedWeapon.of_gun(Gun.rifle())]
	hero.bag_bullets = 5
	_play(arena, "5w 5*30", 1)
	_check(hero.gun.bullets == 4 and hero.bag_bullets == 1, "a rifle shot takes two bullets")


func _bandaging_takes_a_moment() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	hero.bandages = 2
	hero.wish(hero.use_bandage)
	_play(arena, "5*3", 1)
	_check(hero.state == Hero.State.FREE, "no bandaging at full health")
	hero.health = 40
	hero.wish(hero.use_bandage)
	_play(arena, "5*20", 1)
	hero.take_hit(5, 1, 0)
	_play(arena, "5*100", 1)
	_check(hero.health == 35 and hero.bandages == 2, "a hit interrupts it, but the bandage isn't lost")
	hero.wish(hero.use_bandage)
	_play(arena, "5*%d" % (Hero.BANDAGE_TICKS + 2), 1)
	_check(hero.health == 35 + Hero.HEAL and hero.bandages == 1, "a second later he is healed")


func _bag_choices_can_go_stale() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	hero.bandages = 1
	hero.health = 40
	_play(arena, "5j 5*10", 1)
	hero.wish(hero.use_bandage)
	hero.take_hit(1, 1, 0)
	_play(arena, "5*60", 1)
	_check(hero.state == Hero.State.FREE and hero.bandages == 1, "a hit cancels what he chose in the bag")
	hero.gun = Gun.handgun()
	var second := CarriedWeapon.of_gun(Gun.handgun())
	hero.stowed = [second, CarriedWeapon.of_gun(Gun.handgun())]
	_play(arena, "5f*10", 1)
	hero.wish(hero.swap_to.bind(second))
	_play(arena, "5fw 5f*60 5*30", 1)
	var guns := hero.weapons().map(func(weapon: CarriedWeapon) -> Gun: return weapon.gun)
	_check(guns.size() == 3 and guns[0] != guns[1] and guns[1] != guns[2] and guns[0] != guns[2], "a swap and a bag choice together don't copy a gun")
	hero.wish(hero.use_bandage)
	_play(arena, "5f*80", 1)
	_check(hero.bandages == 0, "a bag choice lowers the gun")


func _reloading_takes_time(side: int) -> void:
	var arena := _gun_arena(side, 120.0, Gun.handgun())
	arena.hero.gun.bullets = 0
	_play(arena, "5f*8", side)
	arena.hero.bag_bullets = 8
	_play(arena, "5 5f*8 5fa 5f*3", side)
	_check(arena.hero.gun.bullets == 8, "letting go of F doesn't skip the reload (side %d)" % side)
	_play(arena, "5f*%d 5fa 5f*3" % Hero.RELOAD_TICKS, side)
	_check(arena.hero.gun.bullets == 7, "then he can shoot (side %d)" % side)


func _a_swap_ends_the_combo(side: int) -> void:
	var arena := _arena(side, 18.0)
	arena.hero.gun = Gun.handgun()
	arena.hero.stowed = [CarriedWeapon.of_gun(Gun.handgun())]
	_play(arena, "5a 5*6 5a 5*20 5w 5*%d 5b 5*20" % Hero.SWAP_TICKS, side)
	_check(_started == ["jab", "cross", HeroMoves.NORMALS["b"]], "a chain doesn't go on after a swap (side %d), %s" % [side, _started])


## A weak, glowing zombie right in front of the hero.
func _glowing_arena(side: int, spitter := false) -> Arena:
	var arena := _arena(side, 18.0)
	if spitter:
		arena.zombies.pop_back().queue_free()
		arena.add_spitter(arena.hero.position.x + 18.0 * side)
	var zombie := arena.zombies[0]
	zombie.fights_back = true
	zombie.in_view = true
	zombie.on_street = true
	zombie.health = roundi(zombie.full_health * 0.6)
	zombie.attack_delay = 9999
	zombie.start_glowing()
	return arena


func _combos_make_zombies_glow(side: int) -> void:
	var loose := _arena(side, 18.0)
	loose.zombies[0].fights_back = true
	loose.zombies[0].attack_delay = 9999
	loose.zombies[0].health = 30
	_play(loose, "5a 5*30", side)
	_check(loose.glowing_zombie() == null, "a loose hit makes nobody glow (side %d)" % side)
	var arena := _arena(side, 18.0)
	arena.zombies[0].fights_back = true
	arena.zombies[0].attack_delay = 9999
	_play(arena, "5a 5*6 5a 5*8 5b 5*24", side)
	_check(arena.glowing_zombie() == arena.zombies[0], "S, S, D makes a zombie glow (side %d), health %d" % [side, arena.zombies[0].health])
	_play(arena, "5*%d" % (Zombie.GLOW_TICKS + 60), side)
	_check(arena.glowing_zombie() == null and arena.zombies[0].is_alive(), "the glow runs out (side %d)" % side)


func _special_kills_earn_bandages(side: int) -> void:
	for spitter: bool in [false, true]:
		for i in SpecialKill.ALL.size():
			var arena := _glowing_arena(side, spitter)
			var hero := arena.hero
			var name: String = SpecialKill.ALL[i]["id"]
			arena.next_kill = i
			var zombie := arena.zombies[0]
			var other := arena.add_zombie(hero.position.x - 40.0 * side)
			other.on_street = true
			other.attack_delay = 0
			_play(arena, "5e 5", side)
			_check(arena.special_kill != null and arena.special_kill.id == name and not zombie.is_alive(), "E starts the %s (side %d)" % [name, side])
			_check(not hero.can_be_attacked() and hero.bandages == 0, "nothing can hurt him during the %s (side %d)" % [name, side])
			_play(arena, "5*%d" % (SpecialKill.length_of(SpecialKill.ALL[i]) + 2 * SpecialKill.FREEZE), side)
			_check(hero.state == Hero.State.FREE and hero.bandages == 1 and hero.health == Hero.MAX_HEALTH, "the %s earns one bandage (side %d)" % [name, side])
			_check(zombie.state == Zombie.State.DEAD and zombie.on_ground() and arena.special_kill == null, "the %s leaves it dead on the ground (side %d)" % [name, side])


func _glow_rules(side: int) -> void:
	var special := _arena(side, 18.0)
	special.zombies[0].fights_back = true
	special.zombies[0].attack_delay = 9999
	special.zombies[0].health = 45
	_play(special, "2 2 3 3 6a 5*30", side)
	_check(special.glowing_zombie() != null, "a special makes a weak zombie glow (side %d)" % side)
	var strong := _arena(side, 18.0)
	strong.zombies[0].fights_back = true
	strong.zombies[0].attack_delay = 9999
	strong.zombies[0].health = 60
	strong.zombies[0].full_health = 40
	_play(strong, "2 2 3 3 6a 5*30", side)
	_check(strong.zombies[0].health < 60 and strong.glowing_zombie() == null, "a strong one doesn't (side %d)" % side)
	var two := _glowing_arena(side)
	var second := two.add_zombie(two.hero.position.x - 14.0 * side)
	second.fights_back = true
	second.on_street = true
	second.in_view = true
	second.attack_delay = 9999
	second.health = 30
	two.zombies[0].health = 30
	_play(two, "2 2 1 1 4b 5*20", side)
	_check(second.health < 30 and two.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_glowing()).size() == 1, "only one zombie glows at a time (side %d)" % side)
	var seen: Array[String] = []
	var arena := _glowing_arena(side)
	for i in SpecialKill.ALL.size():
		if i > 0:
			var next := arena.add_zombie(arena.hero.position.x + 18.0 * arena.hero.facing)
			next.on_street = true
			next.in_view = true
			next.attack_delay = 9999
			next.start_glowing()
		_play(arena, "5e 5", side)
		if arena.special_kill and arena.special_kill.id not in seen:
			seen.append(arena.special_kill.id)
		_play(arena, "5*80", side)
	_check(seen.size() == SpecialKill.ALL.size(), "all five kills play before one repeats (side %d), %s" % [side, seen])
	var aiming := _glowing_arena(side)
	aiming.hero.gun = Gun.handgun()
	_play(aiming, "5f*20 5fe 5f", side)
	_check(aiming.special_kill != null, "E works while he aims (side %d)" % side)


func _special_kills_fit_between_the_walls(side: int) -> void:
	for i in SpecialKill.ALL.size():
		for wall: int in [-1, 1]:
			var arena := _glowing_arena(side)
			arena.next_kill = i
			arena.left_wall = minf(arena.hero.position.x, arena.zombies[0].position.x) if wall < 0 else -1000.0
			arena.right_wall = maxf(arena.hero.position.x, arena.zombies[0].position.x) if wall > 0 else 3000.0
			var zombie := arena.zombies[0]
			_play(arena, "5e 5*66", side)
			var steps: Array = SpecialKill.ALL[i]["steps"]
			var gap := absf(zombie.position.x - arena.hero.position.x)
			_check(is_equal_approx(gap, absf(steps[-1][4] - steps[-1][1])), "the %s fits at a wall (side %d, wall %d), gap %.1f" % [SpecialKill.ALL[i]["id"], side, wall, gap])


func _special_kills_need_a_glow(side: int) -> void:
	var plain := _arena(side, 18.0)
	_play(plain, "5e 5*5", side)
	_check(plain.special_kill == null and plain.hero.state == Hero.State.FREE, "E does nothing to a zombie that doesn't glow (side %d)" % side)
	var busy := _glowing_arena(side)
	busy.zombies[0].health = Zombie.MAX_HEALTH
	_play(busy, "5a 5*3 5e", side)
	var cut_short := false
	while busy.special_kill == null and busy.hero.state == Hero.State.ATTACK:
		_play(busy, "5", side)
		cut_short = busy.special_kill != null and busy.hero.move_tick < HeroMoves.named("jab").total_ticks() - 1
	_check(not cut_short, "E can't cut a punch short (side %d)" % side)
	var far := _glowing_arena(side)
	far.zombies[0].position.x += 40.0 * side
	_play(far, "5e 5*2", side)
	_check(far.special_kill == null, "he has to be close (side %d)" % side)
	var behind := _glowing_arena(side)
	behind.zombies[0].position.x = behind.hero.position.x - 18.0 * side
	_play(behind, "5e 5*2", side)
	_check(behind.special_kill != null and behind.hero.facing == -side, "he turns to a zombie behind him (side %d)" % side)
	var again := _glowing_arena(side)
	_play(again, "5e 5*80", side)
	var next := again.add_zombie(again.hero.position.x + 18.0 * side)
	next.on_street = true
	next.in_view = true
	next.attack_delay = 9999
	_play(again, "5a 5*6 5a 5*8 5b 5*24", side)
	_check(again.glowing_zombie() == null, "no zombie glows right after a special kill (side %d)" % side)


func _the_jacket_softens_hits() -> void:
	var arena := _arena(1, 400.0)
	arena.add_armor(Hero.JACKET, 300.0)
	_play(arena, "5*2", 1)
	_check(Hero.JACKET in arena.hero.armor and arena.armor.is_empty(), "he puts the jacket on by touching it")
	for i in 10:
		arena.hero.lose_health(2)
	_check(arena.hero.health == 85, "every hit hurts a quarter less, small ones too")


func _the_bag_screen_works() -> void:
	var arena := _arena(1, 400.0)
	var hero := arena.hero
	hero.has_axe = true
	hero.stowed = [CarriedWeapon.of_gun(Gun.handgun())]
	hero.health = 40
	hero.bandages = 1
	var bag := BagScreen.new()
	root.add_child(bag)
	bag.open(hero)
	_check(not bag.use(), "the weapon in use can't be taken again")
	bag.move_choice(Vector2i.DOWN)
	_check(bag.use() and not bag.visible, "choosing the handgun closes the bag")
	_play(arena, "5*30", 1)
	_check(hero.gun != null and hero.stowed.size() == 1, "he takes the handgun out")
	bag.open(hero)
	bag.move_choice(Vector2i.DOWN)
	bag.move_choice(Vector2i.DOWN)
	_check(bag.use(), "a bandage can be used from the bag")
	_play(arena, "5*70", 1)
	_check(hero.health == 75 and hero.bandages == 0, "he bandages himself")
	bag.open(hero)
	bag.drop()
	_check(not hero.carries_axe() and arena.axes.size() == 1, "a weapon can be dropped from the bag")
	bag.free()


func _the_secret_bazooka() -> void:
	var run := StreetRun.new()
	root.add_child(run.arena)
	var code := "8*3 5*3 8*3 5*3 2*3 5*3 2*3 5*3 4*3 5*3 6*3 5*3 4*3 5*3 6*3 5*3 "
	_play_run(run, code.replace("8*3 5*3 8*3", "8*3") + "5b 5*4 5a 5")
	_check(run.arena.guns.all(func(pickup: GunPickup) -> bool: return not pickup.gun.is_bazooka), "a wrong code does nothing")
	for i in 2:
		_play_run(run, "5*70 " + code + "5b 5*4 5a 5*90")
	var bazookas := run.arena.guns.filter(func(pickup: GunPickup) -> bool: return pickup.gun.is_bazooka)
	_check(bazookas.size() == 1 and bazookas[0].position.y == 0.0, "the code drops one bazooka per run")
	run.arena.free()
	run = StreetRun.new()
	root.add_child(run.arena)
	_play_run(run, code + "5e 5*4 5j 5")
	_check(run.arena.guns.any(func(pickup: GunPickup) -> bool: return pickup.gun.is_bazooka), "B and A on a gamepad work too")
	run.arena.free()
	for side: int in [1, -1]:
		var arena := _gun_arena(side, 120.0, Gun.bazooka())
		var near: Array[Zombie] = [arena.zombies[0], _add_partner(arena, 300.0 + 170.0 * side)]
		var far := _add_partner(arena, 300.0 + 300.0 * side)
		_play(arena, "5f*8 5fa 5f*40", side)
		_check(near.all(func(zombie: Zombie) -> bool: return zombie.health == 1), "the rocket kills everyone around (side %d)" % side)
		_check(far.health == Zombie.MAX_HEALTH, "it spares the ones far away (side %d)" % side)
		var hurt := _gun_arena(side, 120.0, Gun.bazooka())
		_play(hurt, "5f*8 5fa 5f*4", side)
		hurt.hero.take_hit(1, 1, 0)
		_play(hurt, "5*3", side)
		_check(hurt.hero.gun == null, "a hit doesn't leave him with an empty bazooka (side %d)" % side)
		_play(arena, "5f*30", side)
		_check(arena.hero.gun == null and arena.hero.state == Hero.State.FREE, "the empty bazooka is gone (side %d)" % side)


func _play_run(run: StreetRun, script: String) -> void:
	for token in script.split(" ", false):
		var parts := token.split("*")
		var digit := int(parts[0].left(1)) - 1
		var pressed: Array[String] = []
		for letter in parts[0].substr(1):
			pressed.append({"a": "attack_a", "b": "attack_b", "e": "pickup", "j": "jump"}[letter])
		for i in (int(parts[1]) if parts.size() > 1 else 1):
			run.step(InputFrame.create(Vector2i(digit % 3 - 1, 1 - floori(digit / 3.0)), pressed))


func _the_restart_button_needs_a_hold() -> void:
	var button := RestartButton.new()
	var restarts := [0]
	button.restarted.connect(func() -> void: restarts[0] += 1)
	for i in RestartButton.HOLD_TICKS - 1:
		button.tick(true)
	button.tick(false)
	_check(restarts[0] == 0, "a short press of R doesn't restart")
	for i in RestartButton.HOLD_TICKS * 3:
		button.tick(true)
	_check(restarts[0] == 1, "holding R restarts once")
	button.tick(false)
	for i in RestartButton.HOLD_TICKS - 1:
		button.tick(true)
	button.wait_for_release()
	for i in RestartButton.HOLD_TICKS * 2:
		button.tick(true)
	_check(restarts[0] == 1, "a hold from the last run doesn't restart the new one")
	button.free()


func _a_parry_gives_a_free_combo(side: int) -> void:
	var arena := _parry_at(side, Zombie.State.LUNGE_WINDUP, 24)
	arena.hero._loose_hits = Hero.LOOSE_LIMIT
	arena.hero._recent = ["a", "a", "a"]
	arena.hero._repeat_ticks = Hero.REPEAT_MEMORY
	var landed := [0]
	arena.hit_landed.connect(func(_at: Vector2, _hit: Hit) -> void: landed[0] += 1)
	for i in 30:
		if arena.hero.state != Hero.State.PARRIED:
			_play(arena, "5", side)
	_play(arena, "5*9 5a 5*6 5a 5*6 5b 5*6 2 2 3 3 6a 5*45", side)
	_check(_started == ["jab", "cross", "front_kick", "battering_ram"] and landed[0] == 4, "a full combo fits after a parry (side %d), %d hits of %s" % [side, landed[0], _started])


func _spitters_keep_away_and_spit(side: int) -> void:
	var arena := _arena(side, 600.0)
	var spitter := arena.add_spitter(300.0 + 40.0 * side)
	spitter.attack_delay = 400
	_play(arena, "5*120", side)
	_check((spitter.position.x - 300.0) * side > 60.0, "a spitter backs away (side %d)" % side)
	spitter.attack_delay = 0
	_play(arena, "5*%d" % (Spitter.SPIT_WINDUP_TICKS - 2), side)
	_check(arena.acids.is_empty() and spitter.state == Zombie.State.SPIT_WINDUP, "a spitter winds up first (side %d)" % side)
	_play(arena, "5*80", side)
	_check(arena.hero.health == Hero.MAX_HEALTH - Acid.DAMAGE, "acid hurts (side %d), health %d" % [side, arena.hero.health])
	_check(arena.acids.is_empty(), "acid is gone after it splashes (side %d)" % side)


func _acid_can_be_jumped_and_parried(side: int) -> void:
	for distance: float in [60.0, 100.0, Spitter.SPIT_RANGE]:
		var jumped := 0
		var parried := 0
		for wait in 70:
			var arena := _acid_on_its_way(side, distance)
			_play(arena, "5*%d 5j 5*90" % wait, side)
			jumped += int(arena.hero.health == Hero.MAX_HEALTH)
			arena = _acid_on_its_way(side, distance)
			_play(arena, "5*%d 5p 5*90" % wait, side)
			if arena.hero.health == Hero.MAX_HEALTH:
				parried += 1
				_check(not arena.zombies[-1].is_alive(), "parried acid kills the spitter (side %d, %d away, wait %d)" % [side, distance, wait])
		_check(jumped >= 8, "acid from %d away can be jumped (side %d), %d ticks" % [distance, side, jumped])
		_check(parried >= Hero.PARRY_WINDOW - 1, "acid from %d away can be parried (side %d), %d ticks" % [distance, side, parried])


func _acid_details() -> void:
	var still := _arena(1, 600.0)
	still.add_spitter(300.0 + Spitter.SPIT_RANGE + 60.0)
	_play(still, "5*400", 1)
	_check(still.hero.health < Hero.MAX_HEALTH, "acid reaches a hero who waits where the spitter stops")
	var busy := _acid_on_its_way(1, 100.0)
	busy.combo_hits = 8
	busy.zombies[0]._enter(Zombie.State.STUNNED)
	busy.zombies[0]._stun_left = 500
	busy.acids[0].send_back(1)
	_play(busy, "5*40", 1)
	_check(not busy.zombies[-1].is_alive(), "returned acid kills a spitter during a long combo too")
	var crowd := _arena(1, 80.0, true)
	crowd.zombies[0].attack_delay = 9999
	for x: float in [330.0, 340.0]:
		var spitter := crowd.add_spitter(x)
		spitter.attack_delay = 9999
		crowd.right_wall = 345.0 if x == 340.0 else crowd.right_wall
	_play(crowd, "5*300", 1)
	_check(crowd.zombies[0].position.x - 300.0 < Zombie.LUNGE_RANGE, "spitters don't keep other zombies waiting")


func _acid_on_its_way(side: int, distance: float) -> Arena:
	var arena := _arena(side, 600.0)
	var spitter := arena.add_spitter(300.0 + distance * side)
	spitter.facing = -side
	spitter.attack_delay = 9999
	spitter._enter(Zombie.State.SPIT)
	spitter.spat.emit(spitter.position + Vector2(-Spitter.MOUTH.x * side, Spitter.MOUTH.y), -side)
	return arena


func _every_chain_has_four_endings(side: int) -> void:
	var endings: Dictionary[String, String] = {
		"2 2 3 3 6a": "battering_ram", "2 2 3 3 6b": "rocket_kick",
		"2 2 1 1 4b": "whirlwind", "6 6 2 2 3a": "sky_breaker",
	}
	var with_axe: Dictionary[String, String] = {"whirlwind": "axe_whirlwind", "sky_breaker": "rising_axe"}
	for opener: String in ["5a 5*6 5a 5*6", "5a 5*6 5b 5*8", "5a 5*6 2 2b 5*8"]:
		for axe: bool in [false, true]:
			for ending in endings:
				var arena := _arena(side, 18.0)
				arena.hero.has_axe = axe
				var best := [0]
				arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
				_play(arena, "%s %s 5*40" % [opener, ending], side)
				var last: String = with_axe.get(endings[ending], endings[ending]) if axe else endings[ending]
				_check(_started[-1] == last and best[0] == 3, "%s then %s (side %d, axe %s) ends in %s, got %s with %d hits" % [opener, ending, side, axe, last, _started, best[0]])


func _sparda_arena(side: int, distance: float, health := 9999) -> Arena:
	var arena := _arena(side, distance)
	arena.hero.take_sparda()
	arena.zombies[0].health = health
	return arena


func _sparda_changes_form_with_the_combo(side: int) -> void:
	var combos: Dictionary[String, Array] = {
		"5a 5*10 5a 5*10 5a": ["sword_cut", "sword_rise", "sword_drop"],
		"5b 5*10 5b 5*10 5b": ["scythe_hook", "scythe_back", "scythe_lift"],
		"5a 5*10 5b 5*10 5a": ["sword_cut", "whip_lash", "whip_yank"],
		"5a 5*10 5a 5*10 5b": ["sword_cut", "sword_rise", "scythe_lift"],
		"5b 5*10 5b 5*10 5a": ["scythe_hook", "scythe_back", "sword_drop"],
	}
	for script in combos:
		var arena := _sparda_arena(side, 26.0)
		var best := [0]
		arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
		_play(arena, script + " 5*60", side)
		_check(_started == combos[script] and best[0] == 3, "%s (side %d) gives %s, got %s with %d hits" % [script, side, combos[script], _started, best[0]])


func _sparda_has_three_finishers(side: int) -> void:
	var endings: Dictionary[String, String] = {
		"6 6 2 2 3a": "greatsword_slam", "2 2 1 1 4b": "spinning_scythe", "2 2 3 3 6a": "devils_leash"}
	for opener: String in ["5a 5*20 5a 5*18", "5b 5*22 5b 5*14", "5a 5*20 5b 5*16"]:
		for ending in endings:
			var arena := _sparda_arena(side, 26.0)
			var best := [0]
			arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
			_play(arena, "%s %s 5*70" % [opener, ending], side)
			_check(_started[-1] == endings[ending] and best[0] == 3, "%s then %s (side %d) ends in %s, got %s with %d hits" % [opener, ending, side, endings[ending], _started, best[0]])


func _the_whip_brings_them_close(side: int) -> void:
	var arena := _sparda_arena(side, 26.0)
	var far := _add_partner(arena, 300.0 + 110.0 * side)
	_play(arena, "5a 5*20 5b 5*60", side)
	var gap := (far.position.x - arena.hero.position.x) * side
	_check(gap > 0.0 and gap < 45.0, "the whip pulls a far zombie close (side %d), it is %.0f away" % [side, gap])


func _the_leash_throws_them_behind(side: int) -> void:
	var arena := _sparda_arena(side, 26.0)
	var far := _add_partner(arena, 300.0 + 90.0 * side)
	_play(arena, "5a 5*20 5a 5*18 2 2 3 3 6a 5*80", side)
	for zombie: Zombie in [arena.zombies[0], far]:
		_check((zombie.position.x - arena.hero.position.x) * side < -20.0, "the leash throws everyone behind him (side %d)" % side)


func _the_scythe_reaches_behind(side: int) -> void:
	var arena := _sparda_arena(side, 26.0)
	var behind := _add_partner(arena, 300.0 - 34.0 * side)
	behind.health = 50
	_play(arena, "5b 5*22 5b 5*40", side)
	_check(behind.health < 50, "the second scythe swing hits behind him (side %d)" % side)


func _dante_has_every_drawing() -> void:
	for sheet in HeroClothes.JACKET_WITH_STRAP:
		# He never boxes with the sword in his hands.
		if sheet == HeroMoves.BOXING:
			continue
		_check(SpardaMoves.DANTE.has(sheet), "Dante has his own copy of %s" % sheet.resource_path)


func _the_trader_is_rare() -> void:
	var found := 0
	var by_scene := [0, 0]
	var rooms := 0
	for luck in 3000:
		var fate := RandomNumberGenerator.new()
		fate.seed = hash([luck, "trader"])
		for i in 12:
			var room := Room.new()
			room.has_ambush = true
			room.roll_trader(fate)
			rooms += 1
			if room.has_trader:
				found += 1
				by_scene[room.trader_scene] += 1
				_check(not room.has_ambush, "nobody ambushes the trader's room")
	var share := 100.0 * found / rooms
	_check(share > 0.8 and share < 1.2, "the trader is in one of a hundred rooms, got %.2f%%" % share)
	_check(absf(by_scene[0] - by_scene[1]) < found * 0.2, "both scenes are equally likely, got %s" % [by_scene])


func _he_can_trade_all_around_the_trader() -> void:
	for spot: Array in [[140.0, false], [155.0, true], [172.0, true], [200.0, true], [217.0, true], [240.0, false]]:
		var run := StreetRun.new(3)
		run.skip_to_trader(SwordScene.Kind.AMULET)
		var hero := run.arena.hero
		var left := run.visit.room.left
		hero.position.x = left + spot[0]
		run.step(InputFrame.new())
		_check(run.visit.can_trade() == spot[1], "at %.0f he %s trade" % [spot[0], "can" if spot[1] else "can't"])
		if spot[1]:
			run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
			_check(run.visit.scene != null, "E starts the scene at %.0f" % spot[0])
			for i in SwordScene.WALK_TICKS + 1:
				run.step(InputFrame.new())
			_check(is_equal_approx(hero.position.x, left + SwordScene.HERO_AT), "he steps to his place from %.0f" % spot[0])
		run.arena.free()


func _the_trade_gives_the_sword(kind: SwordScene.Kind) -> void:
	var run := StreetRun.new(3)
	var hero := run.arena.hero
	run.skip_to_trader(kind)
	hero.stowed.append(CarriedWeapon.of_gun(Gun.handgun()))
	hero.bandages = 2
	hero.health = 30
	run.rooms[1].bring_trader(kind)
	var room := run.visit.room
	_walk_to(run, room.left + SwordScene.HERO_AT + 8.0)
	_check(run.visit.can_trade(), "he can trade when he stands at the trader")
	run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
	var visit := run.visit
	_check(visit.scene != null and visit.scene.kind == kind, "E starts the scene")
	var scene := visit.scene
	var seen: Array[String] = []
	scene.beat_started.connect(func(beat: String) -> void: seen.append(beat))
	var had_sword_at := ""
	var ticks := 0
	# Pressing everything must change nothing.
	while visit.scene and ticks < 2000:
		run.step(InputFrame.create(Vector2i(-1, -1), ["attack_a", "attack_b", "jump", "pickup"]))
		ticks += 1
		if had_sword_at == "" and hero.has_sparda:
			had_sword_at = scene.beat
	_check(seen == SwordScene.BEATS[kind].map(func(one: Array) -> String: return one[0]), "every beat plays in order, got %s" % [seen])
	_check(absi(ticks - SwordScene.length_of(kind)) <= 1, "nothing makes the scene longer or shorter, it took %d" % ticks)
	_check(had_sword_at == SwordScene.GETS_SWORD[kind], "he gets the sword at %s" % had_sword_at)
	_check(hero.has_sparda and hero.weapons().is_empty() and hero.armor.is_empty(), "the slice costs his weapons and his armor")
	_check(hero.health == Hero.MAX_HEALTH and hero.bandages == 2, "Dante is healed and keeps his bandages")
	_check(run.state == StreetRun.State.INSIDE and run.visit != null, "he is still in the room")
	run.step(InputFrame.new())
	_check(hero.is_at_rest(), "he can move again")
	_check(not run.visit.can_trade() and not run.visit.trader_is_here(), "the trader is gone")
	_check(room.has_unpaid_demon == (kind == SwordScene.Kind.DELIVERY), "only the delivery leaves a demon with a bill")
	_walk_to(run, room.left + Room.EXIT)
	for i in StreetRun.DOOR_TICKS + 1:
		run.step(InputFrame.create(Vector2i.UP))
	_check(run.state == StreetRun.State.WALKING, "he can leave after the scene")
	run._go_inside(run.rooms[1])
	_check(not run.visit.trader_is_here(), "with the sword there is no second trader")
	run.arena.free()


## The delivery shows the end screen, but it isn't the end.
func _the_fake_end_is_not_the_end() -> void:
	var street: Node2D = load("res://scenes/street.tscn").instantiate()
	street._ready()
	street._next_trader = SwordScene.Kind.DELIVERY
	street._visit_trader()
	var run: StreetRun = street.run
	var hero := run.arena.hero
	_check(not street._move_list.visible and run.visit != null, "P goes straight to the trader")
	hero.position.x = run.visit.room.left + SwordScene.HERO_AT
	run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
	var scene := run.visit.scene
	while not scene.fakes_the_end():
		street._physics_process(0.0)
	_check(street._hud._title.text == "KNOCKED OUT" and street._hud._health.size.x == 0.0, "the real end screen comes up")
	street._on_restart_asked()
	for i in 80:
		street._button_pressed = true
		street._physics_process(0.0)
	_check(street.run == run and scene.fakes_the_end(), "no button starts a new run during the fake end")
	while run.visit.scene:
		street._physics_process(0.0)
	_check(street._hud._title.text == "" and not street._hud._dim.visible and street._hud._health.size.x > 0.0, "the end screen is gone and his health is back")
	_check(run.state == StreetRun.State.INSIDE and street._ended_for == 0, "the run goes on")
	street._bag.open(hero)
	_check(street._bag._places().size() == 3, "the bag has the sword and his supplies, and no pockets for weapons")
	street._bag.visible = false
	street._move_list.open(MoveListScreen.SPARDA_PAGE)
	_check(street._move_list.page == MoveListScreen.SPARDA_PAGE, "the move list opens on the sword's page")
	street._visit_trader()
	_check(run != street.run and street.run.visit.room.trader_scene == SwordScene.Kind.AMULET, "P again brings the other scene")
	_check(not street.run.arena.hero.has_sparda, "a new run starts without the sword")
	street._move_list.open()
	_check(street._move_list.page == 0, "without the sword its page is hidden")
	street.free()


func _the_sword_page_is_right(side: int) -> void:
	for entry in MoveList.SPARDA_COMBOS:
		var buttons: Array = entry.keys.filter(func(key: String) -> bool: return key != ">")
		var presses := buttons.map(func(key: String) -> String: return "5a" if key == "S" else "5b")
		_play(_sparda_arena(side, 26.0), " 5*20 ".join(presses) + " 5*40", side)
		_check(_started == entry.moves, "the sword page's %s works (side %d), got %s" % [entry.title, side, _started])
	for entry in MoveList.SPARDA_FINISHERS:
		_play(_sparda_arena(side, 26.0), "5a 5*20 5a 5*18 %s 5*40" % _script_for(entry.keys), side)
		_check(_started[-1] == entry.moves[0], "the sword page's %s works (side %d), got %s" % [entry.title, side, _started])


## Every combo builds up: its last hit freezes the fight longest and shakes most.
func _sparda_hits_get_heavier() -> void:
	for combo: Array in [["sword_cut", "sword_rise", "sword_drop", "greatsword_slam"],
			["scythe_hook", "scythe_back", "scythe_lift"], ["sword_cut", "whip_yank", "devils_leash"]]:
		for i in range(1, combo.size()):
			var before := HeroMoves.named(combo[i - 1]).hit
			var after := HeroMoves.named(combo[i]).hit
			_check(after.hitstop > before.hitstop and after.shake > before.shake, "%s feels heavier than %s" % [combo[i], combo[i - 1]])


func _a_sword_hit_stops_everyone(side: int) -> void:
	var arena := _sparda_arena(side, 26.0)
	var far := arena.add_zombie(300.0 + 150.0 * side)
	var moved := 0.0
	var frozen := 0
	_play(arena, "5a", side)
	for i in 40:
		var before := far.position.x
		var was_frozen := arena.hero.stops_the_fight() and arena.hero.hitstop > 1
		_play(arena, "5", side)
		if was_frozen:
			frozen += 1
			moved += absf(far.position.x - before)
	_check(frozen > 5 and moved == 0.0, "a sword hit stops zombies far away too (side %d), %d ticks, moved %.1f" % [side, frozen, moved])


func _the_hose_can_grab_dante(side: int) -> void:
	for mashes: bool in [false, true]:
		var arena := _hose_arena(side, 90.0, Zombie.State.LASSO)
		var hero := arena.hero
		hero.take_sparda()
		_play(arena, "5*%d" % (Chief.LASSO_TICKS + 2), side)
		_check(hero.state == Hero.State.GRABBED, "the thrown hose grabs Dante (side %d)" % side)
		_play(arena, "5a 5*5 5b 5*5 5a 5*5 5b 5*5 5a 5*5 5b 5*5 5a 5*30" if mashes else "5*120", side)
		_check(hero.state != Hero.State.GRABBED and hero.has_sparda, "the grab ends and he keeps the sword (side %d)" % side)
		_check((hero.health == Hero.MAX_HEALTH) == mashes, "mashing saves Dante from the punch, %d left (side %d)" % [hero.health, side])


func _dante_can_be_grabbed_and_break_free(side: int) -> void:
	for before: String in ["5", "5a 5*4", "5a 5*40"]:
		var arena := _sparda_arena(side, 26.0)
		var hero := arena.hero
		_play(arena, before, side)
		_check(hero.get_grabbed(arena.zombies[0]) and hero.state == Hero.State.GRABBED, "Dante can be grabbed after %s (side %d)" % [before, side])
		_play(arena, "5*3", side)
		_check(hero._sheets_for(hero._cel)[0] in SpardaMoves.DANTE.values(), "he struggles as Dante (side %d)" % side)
		var presses := 0
		while hero.state == Hero.State.GRABBED and presses < 60:
			_play(arena, "5a 5*3", side)
			presses += 1
		_check(presses < 60 and hero.has_sparda and hero.state != Hero.State.KNOCKED_OUT, "mashing frees Dante (side %d), after %d presses" % [side, presses])


func _the_splitter_cuts_in_half(side: int) -> void:
	var arena := _sparda_arena(side, 26.0, 60)
	arena.zombies[0].fights_back = true
	var cuts := [0]
	arena.zombie_cut.connect(func(_at: Vector2) -> void: cuts[0] += 1)
	_play(arena, "5a 5*20 5a 5*20 5a 5*50", side)
	_check(cuts[0] == 1, "the splitter cuts a zombie it kills in half (side %d)" % side)


func _sword_effects_come_and_go(side: int) -> void:
	var arena := _sparda_arena(side, 26.0)
	var effects := SpardaEffects.new(arena)
	arena.add_child(effects)
	var most := [0.0, 0.0, 0.0]
	var watch := func() -> void:
		effects.tick()
		most[0] = maxf(most[0], effects.darkness)
		most[1] = maxf(most[1], effects.closeness)
		most[2] = maxf(most[2], effects.floor_shake)
	for part in "5a 5*20 5a 5*18 6 6 2 2 3a".split(" "):
		_play(arena, part, side)
		watch.call()
	for i in 200:
		_play(arena, "5", side)
		watch.call()
	_check(most[0] == 1.0 and most[1] > 0.1 and most[2] > 0.0, "the slam darkens the street, moves closer and breaks the floor (side %d), got %s" % [side, most])
	_check(effects.darkness == 0.0 and effects.closeness < 0.001 and effects.floor_shake == 0.0, "the screen goes back to normal after the slam (side %d)" % side)


func _sparda_costs_everything_he_carries() -> void:
	var arena := _arena(1, 600.0)
	var hero := arena.hero
	hero.wear(Hero.JACKET)
	hero.has_axe = true
	hero.stowed.append(CarriedWeapon.of_gun(Gun.handgun()))
	hero.take_sparda()
	_check(hero.weapons().is_empty() and hero.armor.is_empty(), "the sword costs all weapons and armor")
	arena.add_axe(hero.position.x)
	arena.add_armor(Hero.JACKET, hero.position.x)
	_play(arena, "5*3 5e 5*3", 1)
	_check(not hero.has_axe and hero.armor.is_empty(), "with the sword he takes no other weapon and no armor")
	_check(arena.axes.size() == 1 and arena.armor.size() == 1, "what he can't use stays on the street")
	hero.wear(Hero.PANTS)
	_check(hero.armor.is_empty(), "Dante can't wear armor")


func _sparda_is_strong_but_heavy() -> void:
	for pair: Array in [["sword_cut", "axe_chop"], ["scythe_hook", "axe_chop"], ["sword_drop", "axe_swing"]]:
		var with_sword := HeroMoves.named(pair[0])
		var with_axe := HeroMoves.named(pair[1])
		_check(with_sword.hit.damage >= with_axe.hit.damage * 2, "%s hits twice as hard as %s" % pair)
		_check(with_sword.startup_ticks() > with_axe.startup_ticks(), "%s starts later than %s" % pair)
		_check(with_sword.hit.box.end.x > with_axe.hit.box.end.x * 1.5, "%s reaches farther than %s" % pair)
	for special in HeroMoves.SPECIALS:
		var finisher := HeroMoves.named(special["move"]).sword_finisher
		_check(finisher == "" or HeroMoves.named(finisher).finishes == special["move"], "%s belongs to its special" % finisher)


## The sword wins fights for a player who mixes combos, not for one who repeats.
func _repeating_one_sparda_button_fails() -> void:
	for button: String in ["a", "b"]:
		var arena := _sparda_arena(1, 26.0)
		for i in 5:
			_play(arena, "5%s 5*40" % button, 1)
			arena.zombies[0].position.x = arena.hero.position.x + 26.0
		var shrugs := [0]
		arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugs[0] += 1)
		_play(arena, "5%s 5*20" % button, 1)
		_check(shrugs[0] == 1, "zombies shrug off the sword when he repeats %s" % button)


## Plays the keys exactly as the move list shows them.
func _the_move_list_is_right(side: int) -> void:
	for axe: bool in [false, true]:
		var entries: Array[Dictionary] = MoveList.AXE_MOVES + MoveList.AXE_FINISHERS if axe \
				else MoveList.MOVES + MoveList.FINISHERS + MoveList.QUICK_ENDINGS + MoveList.BOXING + MoveList.BOXING_FINISHERS
		for entry in entries:
			var keys: Array = entry.keys
			if entry.get("chain", false):
				keys = MoveList.TWO_HITS + [">"] + keys
			var either := keys.find("/")
			var ways: Array[Array] = [keys]
			if either >= 0:
				ways = [keys.slice(0, either), keys.slice(0, either - 1) + keys.slice(either + 1)]
			for way in ways:
				var arena := _arena(side, 18.0, true)
				arena.zombies[0].attack_delay = 9999
				arena.hero.has_axe = axe
				_play(arena, _script_for(way) + " 5*24", side)
				var expected: String = HeroMoves.named(entry.move).counter
				if expected == "":
					expected = "haymaker_2" if entry.move == HeroMoves.HAYMAKER else entry.move
				_check(_started.size() > 0 and _started[-1] == expected, "the move list's %s works (side %d), %s gave %s" % [entry.move, side, way, _started])


	var parrying := _arena(side, 18.0)
	_play(parrying, _script_for(MoveList.PARRY.keys), side)
	_check(parrying.hero.state == Hero.State.PARRY, "the move list's parry works (side %d)" % side)
	var glowing := _glowing_arena(side)
	_play(glowing, _script_for(MoveList.SPECIAL_KILL.keys), side)
	_check(glowing.special_kill != null, "the move list's special kill works (side %d)" % side)


func _the_gun_page_is_right(side: int) -> void:
	for card in MoveList.GUN_CARDS:
		var gun := Gun.handgun()
		var arena := _gun_arena(side, 18.0, gun)
		var hero := arena.hero
		match card.shows:
			"pickup":
				hero.gun = null
				arena.add_gun(gun, hero.position.x)
			"club":
				gun.bullets = 0
			"swap":
				hero.gun = null
				hero.stowed = [CarriedWeapon.of_gun(gun)]
		var keys: Array = card.keys
		_play(arena, "5 " + _script_for(keys.slice(0, keys.find("/")) if "/" in keys else keys), side)
		_play(arena, "5f*3" if "F" in keys else "5*3", side)
		var works := false
		match card.shows:
			"pickup":
				works = hero.gun == gun
			"aim":
				works = hero.state == Hero.State.AIM
			"shoot":
				works = gun.bullets == 3
			"turn":
				works = hero.aim_step > 0
			"club":
				works = _started == [gun.empty_move]
			"swap":
				works = hero.gun == gun
		_check(works, "the gun page's \"%s\" works (side %d)" % [card.title, side])
	var combo := _gun_arena(side, 18.0, Gun.handgun())
	_play(combo, _script_for(MoveList.GUN_NOTES[0][2]) + " 5f*4 5*13 2 2 3 3 6a 5*30", side)
	_check(_started == ["jab", "cross", "battering_ram"] and combo.hero.gun.bullets == 3, "the gun page's combo works (side %d), %s" % [side, _started])


## Turns keys from the move list into the notation of _play.
func _script_for(keys: Array) -> String:
	var digits: Dictionary[String, String] = {"r": "6", "dr": "3", "d": "2", "dl": "1", "l": "4", "u": "8"}
	var buttons: Dictionary[String, String] = {"S": "a", "D": "b", "J": "j", "E": "e", "T": "t", "A": "p", "Q": "w"}
	var script := ""
	var token := ""
	var holds := false
	for key: String in keys:
		if key == ">":
			script += "%s 5*%d " % [token, 12 if token.ends_with("j") else 7]
			token = ""
		elif digits.has(key):
			script += (token + "*2 ") if token else ""
			token = digits[key] + ("f" if token.ends_with("f") else "")
		elif key == "F":
			script += "5f*8 "
			token = "5f"
		elif key == "hold":
			holds = true
		elif buttons.has(key):
			token = (token if token else "5") + buttons[key]
			if holds:
				token += " 5%s*60" % buttons[key].to_upper()
	return script + token


## Each input is a direction, how many ticks it lasts, and a button held all along.
func _show_inputs(display: InputDisplay, inputs: Array[Array]) -> Array:
	for input in inputs:
		var buttons: Array[String] = []
		buttons.assign(input.slice(2))
		display.record(InputFrame.create(input[0], buttons))
		for i: int in input[1] - 1:
			display.record(InputFrame.create(input[0], [], buttons))
	return display.entries.map(func(entry: InputDisplay.Entry) -> Array: return entry.keys() + [entry.ticks])


func _inputs_are_shown_as_pressed() -> void:
	var display := InputDisplay.new()
	var none := Vector2i.ZERO
	var right := Vector2i(1, 0)
	var shown := _show_inputs(display, [[Vector2i(0, 1), 3], [Vector2i(1, 1), 4], [right, 3], [right, 2, "attack_a"], [none, 5]])
	_check(shown == [["d", 3], ["dr", 4], ["r", "S", 5]], "a quarter circle ends with arrow and button together, got %s" % [shown])
	shown = _show_inputs(display, [[none, InputDisplay.LINGER + 1]])
	_check(shown.is_empty(), "old inputs disappear, got %s" % [shown])
	shown = _show_inputs(display, [[none, 2, "attack_a"], [none, 10, "attack_b"], [none, 9], [none, 1, "attack_a"], [none, 1], [none, 1, "attack_a"], [none, 20]])
	_check(shown == [["S", "D", 12], ["S", 1], ["S", 1]], "a slam is one input and two quick jabs are two, got %s" % [shown])
	_show_inputs(display, [[none, InputDisplay.LINGER + 1]])
	shown = _show_inputs(display, [[right, 200], [right, 5, "attack_a"], [none, 1]])
	_check(shown == [["r", InputDisplay.MOST_TICKS], ["r", "S", 5]], "a press after a long walk gets its own place, got %s" % [shown])
	for i in 40:
		_show_inputs(display, [[Vector2i(-1, 0), 2], [none, 2, "jump"]])
	var drawn := 0.0
	for entry in display.entries:
		drawn += InputDisplay.GAP
		for key in entry.keys():
			drawn += InputDisplay.KEY_HEIGHT * (2.03 if key == "J" else 1.13)
	_check(drawn <= InputDisplay.WIDTH + InputDisplay.GAP + 0.1 and display.entries.size() > 4, "the row never gets too wide, got %f" % drawn)
	display.free()


func _the_fight_waits_for_the_move_list() -> void:
	var street: Node2D = load("res://scenes/street.tscn").instantiate()
	street.make_level = Level.long_night
	street._ready()
	_check(street._move_list.visible, "without lessons the game starts with the move list")
	for i in 30:
		street._physics_process(0.0)
	_check(street.run.ticks == 0, "the fight waits while the move list is open")
	street._move_list.turn_page(5)
	_check(street._move_list.page == MoveListScreen.LAST_PAGE, "turning stops at the last page")
	street._move_list.visible = false
	for i in 30:
		street._physics_process(0.0)
	_check(street.run.ticks == 30, "the fight goes on after it closes")
	street.run.arena.free()
	street.free()


func _the_rising_axe_keeps_the_combo_going(side: int) -> void:
	for ender: Array in [["6a", "drop_kick"], ["2*3 2b", "falling_chop"]]:
		var arena := _arena(side, 18.0)
		arena.hero.has_axe = true
		var best := [0]
		arena.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
		_play(arena, "5a 5*6 5a 5*6 6 6 2 2 3a 5*24 5j 6*12 %s 5*60" % ender[0], side)
		_check(_started == ["axe_chop", "axe_rise", "rising_axe", ender[1]] and best[0] == 4, "rising axe into %s (side %d) is a 4 hit combo, got %s with %d hits" % [ender[1], side, _started, best[0]])


func _the_falling_chop_cuts_one_zombie(side: int) -> void:
	var arena := _arena(side, 34.0, true)
	arena.add_zombie(300.0 + 36.0 * side)
	for zombie in arena.zombies:
		zombie.attack_delay = 9999
	arena.hero.has_axe = true
	var cuts := [0]
	arena.zombie_cut.connect(func(_at: Vector2) -> void: cuts[0] += 1)
	_play(arena, "6j 6*14 2*2 2b 5*32", side)
	var cut := arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_cut and not zombie.is_alive())
	_check(_started == ["falling_chop"] and cuts[0] == 1, "the falling chop cuts a zombie in half (side %d), got %s" % [side, _started])
	_check(cut.size() == 1 and arena.zombies.size() == 2, "the falling chop takes only one (side %d)" % side)
	_check(arena.hero.has_axe and arena.hero.state == Hero.State.LAND, "he lands with the axe and has to recover (side %d)" % side)
	arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_alive())[0].fights_back = false
	_play(arena, "5*120", side)
	_check(arena.zombies.size() == 1 and arena.hero.state != Hero.State.LAND, "the halves are cleared away (side %d)" % side)


func _whirlwinds_reach_behind_later(side: int) -> void:
	for axe: bool in [false, true]:
		var arena := _arena(side, 18.0)
		var behind := _add_partner(arena, 300.0 - 30.0 * side)
		arena.hero.has_axe = axe
		var turned: Dictionary[Zombie, int] = {}
		_play(arena, "5a 5*6 5a 5*6 2 2 1 1 4b", side)
		for i in 90:
			_play(arena, "5", side)
			for zombie in arena.zombies:
				if zombie.state == Zombie.State.AIRBORNE and zombie not in turned:
					turned[zombie] = arena.hero.move_tick - arena.hero.move.startup_ticks()
		_check(_started[-1] == ("axe_whirlwind" if axe else "whirlwind"), "the chain ends in a whirlwind (side %d, axe %s), got %s" % [side, axe, _started])
		var window := HeroMoves.named(_started[-1]).hit.back_ticks
		_check(turned.get(arena.zombies[0], 99) < window.x, "a whirlwind hits the front first (side %d, axe %s), got %s" % [side, axe, turned.values()])
		_check(turned.get(behind, 99) >= window.x and turned.get(behind, 99) < window.y, "and behind once it has turned (side %d, axe %s), got %s" % [side, axe, turned.values()])


func _the_axe_whirlwind_lets_go(side: int) -> void:
	var arena := _arena(side, 18.0, true)
	var far := arena.add_zombie(300.0 + 190.0 * side)
	for zombie in arena.zombies:
		zombie.attack_delay = 9999
	arena.hero.has_axe = true
	var chain := "5a 5*6 5a 5*6 2 2 1 1 4b"
	_play(arena, chain + " 5*30", side)
	_check(arena.hero.has_axe and arena.thrown_axes.is_empty(), "he holds on to the axe while he turns (side %d)" % side)
	_play(arena, "5*80", side)
	_check(not arena.hero.has_axe and not far.is_alive(), "then the axe flies off and kills (side %d)" % side)
	arena = _arena(side, 18.0)
	arena.hero.has_axe = true
	_play(arena, chain + " 5*8", side)
	arena.hero.take_hit(1, -side, 0)
	_play(arena, "5*60", side)
	_check(arena.hero.has_axe and arena.thrown_axes.is_empty(), "a blow in the middle of the turn leaves him the axe (side %d)" % side)


func _specials_cannot_be_cut_short(side: int) -> void:
	for ending: String in ["2 2 1 1 4b", "6 6 2 2 3a"]:
		var arena := _arena(side, 18.0, true)
		arena.hero.has_axe = true
		_play(arena, "5a 5*6 5a 5*6 %s 5*20 5ab 5*20" % ending, side)
		_check("axe_heavy" not in _started and _started.size() == 3, "a slam can't cut short %s (side %d), got %s" % [ending, side, _started])


func _the_axe_stays_with_him_when_knocked_out() -> void:
	var arena := _arena(1, 300.0)
	arena.hero.has_axe = true
	arena.hero.take_hit(Hero.MAX_HEALTH, -1, 0)
	for i in 40:
		_play(arena, "5", 1)
		_check(arena.hero._held != null, "the axe is still there %d ticks after the knockout" % i)


func _chops_work_in_the_air_and_can_be_interrupted(side: int) -> void:
	var arena := _arena(side, 18.0, true)
	arena.zombies[0].attack_delay = 9999
	arena.hero.has_axe = true
	arena.hero._axe_hits = Hero.CLEAN_AXE_HITS
	_play(arena, "5j 5*10 2*2 2b 5*2", side)
	arena.hero.take_hit(1, -side, 0)
	_play(arena, "5*100", side)
	_check(arena.hero.state == Hero.State.FREE and arena.hero.has_axe and arena.zombies[0].is_alive(), "a blow stops the chop before it lands (side %d)" % side)
	_play(arena, "5j 5*10 2*2 2b 5*120", side)
	_check(not arena.hero.axe_is_bloody(), "a chop leaves the axe clean (side %d)" % side)


func _axe_finishers_stay_clean_and_get_stale() -> void:
	var bloody := _arena(1, 18.0)
	bloody.hero.has_axe = true
	bloody.hero._axe_hits = Hero.CLEAN_AXE_HITS
	bloody.hero._chain_hits = 2
	bloody.combo_hits = 2
	bloody.zombies[0]._enter(Zombie.State.STUNNED)
	bloody.zombies[0]._stun_left = 40
	_play(bloody, "6 6 2 2 3a 5*30", 1)
	_check(_started == ["rising_axe"] and bloody.hero.state != Hero.State.STUCK and not bloody.hero.axe_is_bloody(), "a finisher never sticks and leaves the axe clean, got %s" % [_started])
	var chops := _arena(1, 30.0, true)
	chops.hero.has_axe = true
	chops.zombies[0].attack_delay = 9999
	chops.hero._recent = ["drop_kick", "drop_kick"]
	chops.hero._repeat_ticks = Hero.REPEAT_MEMORY
	_play(chops, "6j 6*14 2*2 2b 5*20", 1)
	_check(_started == ["falling_chop"] and chops.zombies[0].is_alive() and not chops.zombies[0].is_cut, "chops and drop kicks get stale together")


func _falling_chop_edge_cases() -> void:
	_check(HeroMoves.named("falling_chop").hit.kills, "the falling chop kills")
	var bare := _arena(1, 300.0)
	_play(bare, "5j 5*10 2*2 2b 5*5", 1)
	_check(_started == ["drop_kick"], "without the axe, down and kick is a drop kick, got %s" % [_started])
	for wait in range(4, 44):
		var arena := _arena(1, 300.0)
		arena.hero.has_axe = true
		_play(arena, "5j 5*%d 2b 5*110" % wait, 1)
		_check(arena.hero.state == Hero.State.FREE and arena.hero.on_ground() and _started.size() == 1, "a chop %d ticks into a jump ends on his feet, got %s" % [wait, _started])


func _drawing_the_axe_costs_no_time() -> void:
	for button: String in ["5a", "5b", "5ab"]:
		var hit_at: Array[int] = []
		for in_hands: bool in [true, false]:
			var arena := _arena(1, 18.0)
			arena.hero.has_axe = true
			arena.hero._axe_in_hands = in_hands
			var ticks := 0
			_play(arena, button, 1)
			while arena.combo_hits == 0 and ticks < 60:
				_play(arena, "5", 1)
				ticks += 1
			hit_at.append(ticks)
		_check(hit_at[0] == hit_at[1] and hit_at[0] < 60, "%s hits as fast with the axe on his back, got %s" % [button, hit_at])


func _the_axe_goes_back_on_his_back() -> void:
	var arena := _arena(1, 300.0)
	arena.add_axe(305.0)
	_play(arena, "5e 5*30", 1)
	_check(arena.hero._axe_in_hands, "he holds an axe he just picked up")
	_play(arena, "5*40", 1)
	_check(not arena.hero._axe_in_hands and arena.hero.has_axe, "standing still, he puts it on his back")
	for script: String in ["5a 5*30 6*2", "5a 5*30 5j 5*3", "5a 5*30 2*2", "5a 5*30 2a 5"]:
		arena = _arena(1, 300.0)
		arena.hero.has_axe = true
		_play(arena, script, 1)
		_check(not arena.hero._axe_in_hands, "%s puts it on his back at once" % script)


func _finishers_need_a_landed_chain() -> void:
	_expect_first("2 2 3 3 6a", 1, "shove", "no chain, no finisher")
	var miss := _arena(1, 300.0)
	_play(miss, "5a 5*14 5a 5*14 2 2 3 3 6a 5*5", 1)
	_check(_started[-1] == "shove", "missed hits don't build a finisher, got %s" % [_started])
	var short := _arena(1, 18.0)
	_play(short, "5a 5*4 2 2 3 3 6a 5*5", 1)
	_check(_started[-1] == "shove", "one hit doesn't build a finisher, got %s" % [_started])
	var crowd := _arena(1, 18.0)
	_add_partner(crowd, 326.0)
	_play(crowd, "5b 5*5 2 2 3 3 6a 5*20", 1)
	_check(_started[-1] == "shove", "one kick into two zombies is still one move, got %s" % [_started])
	var late := _arena(1, 18.0)
	_play(late, "5a 5*6 5a 5*150 2 2 3 3 6a 5*5", 1)
	_check(_started[-1] == "shove", "the chain is lost when the combo ends, got %s" % [_started])


func _longer_chains_hit_harder() -> void:
	var damage: Array[int] = []
	for chain: String in ["5a 5*6 5a 5*6", "5a 5*6 5a 5*6 5a 5*8", "5a 5*6 5a 5*6 5a 5*8 5b 5*8"]:
		var arena := _arena(1, 18.0)
		var totals: Array[int] = [0]
		arena.combo_changed.connect(func(_hits: int, total: int) -> void: totals.append(total))
		_play(arena, chain + " 2 2 3 3 6a 5*50", 1)
		damage.append(totals[-1] - totals[-2])
	_check(damage == [24, 30, 36], "a finisher does 2x, 2.5x, then 3x damage, got %s" % [damage])


func _finisher_chains_start_over() -> void:
	var again := _arena(1, 18.0)
	_play(again, "5a 5*6 5a 5*4 2 2 1 1 4b 5*56", 1)
	again.zombies[0].position = again.hero.position + Vector2(18, -10)
	_play(again, "2 2 3 3 6a 5*5", 1)
	_check(again.combo_hits >= 3 and _started[-1] == "shove", "a finisher uses up the chain, got %s" % [_started])
	_check(again.hero.power == 1.0, "the move after a finisher does its usual damage")
	var hurt := _arena(1, 18.0)
	_play(hurt, "5a 5*6 5a 2*6 2a 5*16", 1)
	hurt.hero.take_hit(1, -1, 0)
	_play(hurt, "5*21 2 2 3 3 6a 5*5", 1)
	_check(_started[-1] == "shove", "a blow breaks the chain, got %s" % [_started])
	var grabbed := _arena(1, 18.0)
	_play(grabbed, "5a 5*6 5a 5*6", 1)
	grabbed.hero._enter(Hero.State.FREE)
	grabbed.hero.get_grabbed(grabbed.zombies[0])
	_check(grabbed.hero._chain_hits == 0, "a grab breaks the chain")
	var shrugged := _arena(1, 18.0)
	shrugged.hero._recent = ["b", "b", "b"]
	shrugged.hero._repeat_ticks = Hero.REPEAT_MEMORY
	_play(shrugged, "5b 5*40 5b 5*40", 1)
	_check(shrugged.hero._chain_hits == 0, "shrugged off hits don't build a finisher")
	var capped := _arena(1, 18.0)
	capped.hero._chain_hits = 9
	capped.combo_hits = 1
	capped.zombies[0]._enter(Zombie.State.STUNNED)
	capped.zombies[0]._stun_left = 40
	_play(capped, "2 2 3 3 6a", 1)
	_check(capped.hero.power == 3.0, "a finisher never does more than 3x damage, got %s" % capped.hero.power)


func _finishers_get_stale_with_their_special() -> void:
	var arena := _arena(1, 18.0)
	arena.hero._recent = ["shove", "shove"]
	arena.hero._repeat_ticks = Hero.REPEAT_MEMORY
	var shrugged := [0]
	arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
	_play(arena, "5a 5*6 5a 5*4 2 2 3 3 6a 5*20", 1)
	_check(_started[-1] == "battering_ram" and shrugged[0] == 1, "a finisher used too often is shrugged off like its special")


func _a_stuck_axe_is_not_variety() -> void:
	var arena := _arena(1, 18.0)
	var shrugged := [0]
	arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
	arena.hero.has_axe = true
	for i in 5:
		arena.zombies[0].position.x = arena.hero.position.x + 18.0
		_play(arena, "5b 5*200", 1)
	_check(shrugged[0] > 0, "kicking the axe free does not make the same swing fresh again")


func _mixing_keeps_hits_fresh() -> void:
	var arena := _arena(1, 18.0)
	var shrugged := [0]
	arena.hit_shrugged_off.connect(func(_at: Vector2) -> void: shrugged[0] += 1)
	for i in 6:
		arena.zombies[0].position.x = arena.hero.position.x + 18.0
		_play(arena, "5a 5*6 5a 5*6 5b 5*50", 1)
	_check(shrugged[0] == 0, "S S D again and again is never shrugged off")
	for i in 5:
		arena.zombies[0].position.x = arena.hero.position.x + 18.0
		_play(arena, "5b 5*%d" % (Hero.REPEAT_MEMORY + 40), 1)
	_check(shrugged[0] == 0, "zombies forget after a pause")


func _only_one_zombie_answers_a_shrug() -> void:
	var arena := _arena(1, 16.0, true)
	for x: float in [284.0, 318.0, 282.0]:
		_add_partner(arena, x).fights_back = true
	for zombie in arena.zombies:
		zombie.attack_delay = 9999
	arena.hero._recent = ["spin_sweep", "spin_sweep"]
	arena.hero._repeat_ticks = Hero.REPEAT_MEMORY
	_play(arena, "2 2 1 1 4b 5*20", 1)
	var attackers := arena.zombies.filter(func(zombie: Zombie) -> bool: return zombie.is_attacking()).size()
	_check(attackers > 0 and attackers <= Arena.MAX_ATTACKERS, "a shrugging crowd still takes turns, got %d attackers" % attackers)


## Walk at the nearest zombie and mash one thing.
func _mashing_one_command_loses_the_street() -> void:
	for setup: Array in [["attack_a", 5, 40.0], ["attack_b", 5, 40.0], ["attack_a", 5, 40.0, "axe"], ["attack_b", 4, 24.0, "axe"], ["attack_b", 7, 24.0, "axe"], ["attack_b", 8, 32.0, "axe"]]:
		var button: String = setup[0]
		var press_every: int = setup[1]
		var press_range: float = setup[2]
		var run := _street()
		run.arena.hero.has_axe = setup.size() > 3
		var tick := 0
		while tick < 60 * 240 and run.state in [StreetRun.State.WALKING, StreetRun.State.FIGHTING]:
			tick += 1
			var pressed: Array[String] = []
			var gap := _gap_to_nearest(run.arena)
			if tick % press_every == 0 and absf(gap) < press_range:
				pressed.append(button)
			run.step(InputFrame.create(Vector2i(1 if gap > 0.0 else -1, 0), pressed))
		_check(run.state == StreetRun.State.LOST, "mashing one button loses the street: %s" % [setup])
		run.arena.free()


## Jumps in, chops one zombie, then keeps away until the chop is fresh again.
func _patient_chops_lose_the_street() -> void:
	for setup: Array in [[45.0, 240], [45.0, 310], [60.0, 310], [60.0, 350]]:
		var run := _street()
		var hero := run.arena.hero
		hero.has_axe = true
		var tick := 0
		var chopped_at := -9999
		var air_ticks := 0
		while tick < 60 * 240 and run.state in [StreetRun.State.WALKING, StreetRun.State.FIGHTING]:
			tick += 1
			var pressed: Array[String] = []
			var gap := _gap_to_nearest(run.arena)
			var toward := 1 if gap > 0.0 else -1
			var direction := Vector2i(toward, 0)
			air_ticks = air_ticks + 1 if hero.state == Hero.State.AIR else 0
			if hero.state == Hero.State.GRABBED:
				if tick % 4 == 0:
					pressed.append("attack_a")
			elif air_ticks >= 9:
				direction = Vector2i(0, 1)
				if air_ticks == 10:
					pressed.append("attack_b")
					chopped_at = tick
			elif tick - chopped_at < setup[1]:
				direction.x = -toward
			elif absf(gap) < setup[0] and hero.on_ground():
				pressed.append("jump")
			run.step(InputFrame.create(direction, pressed))
		_check(run.state == StreetRun.State.LOST, "patient falling chops lose the street: %s, state %d, %d health" % [setup, run.state, hero.health])
		run.arena.free()


func _gap_to_nearest(arena: Arena) -> float:
	var gap := INF
	for zombie in arena.zombies:
		var distance := zombie.position.x - arena.hero.position.x
		if zombie.is_alive() and zombie.in_view and absf(distance) < absf(gap):
			gap = distance
	return gap


func _the_street_locks_and_opens() -> void:
	var run := _street()
	var right := InputFrame.create(Vector2i(1, 0))
	for i in 400:
		if run.state == StreetRun.State.WALKING:
			run.step(right)
	_check(run.state == StreetRun.State.FIGHTING, "walking right starts the first wave")
	for i in 20:
		run.step(right)
	for i in 300:
		run.arena.hero.health = Hero.MAX_HEALTH
		run.step(right)
	var view := run.view_left()
	_check(run.arena.hero.position.x <= view + StreetRun.VIEW, "the hero can't leave a locked screen")
	var most := 0
	for i in 2000:
		run.arena.hero.health = Hero.MAX_HEALTH
		run.step(InputFrame.new())
		most = maxi(most, run.arena.zombies.size())
	_check(most == run.waves[0].arrivals.size(), "every zombie of the wave arrives, saw %d" % most)
	_check(run.state == StreetRun.State.FIGHTING, "the screen stays locked while zombies live")
	_beat_everyone(run)
	_check(run.state == StreetRun.State.WALKING and run.wave_index == 1, "clearing the wave opens the street")


func _the_locked_screen_holds() -> void:
	var run := _street()
	for i in 400:
		if run.state == StreetRun.State.WALKING:
			run.step(InputFrame.create(Vector2i(1, 0)))
	var view := run.view_left()
	for i in 300:
		run.arena.hero.health = Hero.MAX_HEALTH
		run.step(InputFrame.create(Vector2i(-1, 0)))
	_check(run.arena.hero.position.x >= view, "the hero can't walk back out of a locked screen")
	run.arena.hero.lose_health(Hero.MAX_HEALTH)
	for i in 200:
		run.step(InputFrame.new())
	_check(run.state == StreetRun.State.LOST and run.view_left() == view, "the camera stays put when the hero is knocked out")


## Nothing may lie in sight but just out of reach while the screen is locked.
func _pickups_are_reachable() -> void:
	var run := _street()
	for wave in run.waves:
		var edge := StreetRun.VIEW / 2.0
		for x: float in StreetRun.AXES + StreetRun.HANDGUNS + [StreetRun.RIFLE, StreetRun.PANTS, StreetRun.JACKET] + StreetRun.BULLETS:
			var off := absf(x - wave.center)
			_check(off <= edge - Arena.EDGE + BulletPickup.REACH or off >= edge + 16.0, "pickup at %d is in reach or out of sight in the wave at %d" % [x, wave.center])


func _a_zombie_at_the_edge_can_be_hit() -> void:
	var arena := _arena(1, 1500.0, true)
	arena.right_wall = arena.hero.position.x + 5.0
	var zombie := arena.add_zombie(arena.right_wall + Arena.EDGE - 1.0)
	_play(arena, "5", 1)
	_play(arena, "5a 5*10", 1)
	_check(zombie.health < Zombie.MAX_HEALTH, "a zombie in view at the edge can be hit")
	_play(arena, "5b 5*20 2 3 6b 5*30", 1)
	_check(zombie.position.x <= arena.right_wall + Arena.EDGE, "a blow can't knock it out of sight")


func _the_street_can_be_won() -> void:
	var run := _street()
	var too_many := 0
	var most_spitters := 0
	for i in 60 * 60 * 25:
		if run.state == StreetRun.State.WON:
			break
		run.arena.hero.health = Hero.MAX_HEALTH
		run.step(_simple_player(run.arena, i))
		var alive := run.arena.zombies.filter(func(z: Zombie) -> bool: return z.is_alive())
		too_many += int(alive.size() > run.waves[run.wave_index].max_alive)
		most_spitters = maxi(most_spitters, alive.filter(func(z: Zombie) -> bool: return z is Spitter).size())
	_check(run.state == StreetRun.State.WON, "a simple player reaches the end, got to wave %d" % (run.wave_index + 1))
	_check(run.view_left() == run.level.length() - StreetRun.VIEW, "the camera stays put after winning")
	_check(run.chief != null, "the Chief is the last fight")
	_check(run.waves.size() == 12, "the street has 12 waves")
	for i in range(1, run.waves.size()):
		_check(run.waves[i].arrivals.size() > run.waves[i - 1].arrivals.size(), "wave %d has more zombies than the one before" % (i + 1))
	_check(too_many == 0, "never more zombies at once than the wave allows")
	_check(most_spitters == 3, "up to 3 Spitters at once, saw %d" % most_spitters)


func _the_street_can_be_lost() -> void:
	var run := _street()
	var ends := [0]
	run.ended.connect(func(_won: bool) -> void: ends[0] += 1)
	for i in 60 * 60:
		run.step(InputFrame.create(Vector2i(1 if run.state == StreetRun.State.WALKING else 0, 0)))
	_check(run.state == StreetRun.State.LOST, "standing still loses")
	_check(ends[0] == 1, "the end is announced once, got %d" % ends[0])


func _rooms_open_and_close() -> void:
	var seen := {}
	var loot := 0
	var traps := 0
	for luck in 400:
		var run := StreetRun.new(luck)
		if luck == 0:
			_check(run.rooms.size() == 3 * run.level.blocks, "three doors are open in every block")
		for room in run.rooms:
			seen[room.id] = true
			traps += int(room.has_ambush)
			for piece in room.pieces:
				loot += int(piece.loot != Room.Loot.NOTHING)
		run.arena.free()
	_check(seen.size() == 7, "every room comes up sooner or later, saw %d" % seen.size())
	_check(absi(loot - 900 * 4) < 300, "about a quarter of the furniture holds something, %d of 14400" % loot)
	_check(absi(traps - 396 * 4) < 150, "about a third of the rooms are a trap, %d of 4800" % traps)
	for group: Dictionary in Room.GROUPS:
		for id: String in group:
			_visit_room(id)


## Goes in, searches everything and leaves again.
func _visit_room(id: String) -> void:
	var run := _street_with(id)
	var room := run.rooms.filter(func(open: Room) -> bool: return open.id == id)[0] as Room
	for piece in room.pieces:
		piece.loot = Room.Loot.NOTHING
		_check(piece.center() > StreetRun.VIEW * 0.1 and piece.center() < StreetRun.VIEW - Arena.EDGE - 2.0, "%s: he can stand at every piece" % id)
	room.has_ambush = false
	room.owes_bandage = false
	room.pieces[0].loot = Room.Loot.BULLETS
	room.pieces[1].loot = Room.Loot.HANDGUN
	var hero := run.arena.hero
	hero.position.x = room.door + 4.0
	run.wave_index = run.waves.size() - 1
	for i in StreetRun.DOOR_TICKS - 1:
		run.step(InputFrame.create(Vector2i.UP))
	_check(run.visit == null, "%s: a tap up isn't enough to go in" % id)
	run.step(InputFrame.create(Vector2i.UP))
	_check(run.state == StreetRun.State.INSIDE and run.visit.room == room, "%s: holding up goes in" % id)
	_check(run.view_left() == room.left and hero.position.x > room.left, "%s: the camera shows the room" % id)
	for i in 60:
		run.step(InputFrame.create(Vector2i.UP))
	_check(run.visit != null, "%s: keeping up held doesn't take him back out" % id)
	run.step(InputFrame.new())
	var bullets := hero.bag_bullets
	for i in 3:
		_walk_to(run, room.left + room.pieces[i].center())
		for t in RoomVisit.SEARCH_TICKS - 1:
			run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
		_check(not room.pieces[i].is_searched, "%s: searching takes a second" % id)
		run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
		_check(room.pieces[i].is_searched, "%s: piece %d opens" % [id, i])
		run.step(InputFrame.new())
		if i == 0:
			_check(hero.bag_bullets > bullets, "%s: he gets the bullets he finds" % id)
		if i == 1:
			_check(hero.gun_in_reach != null, "%s: the gun he finds lies in front of him" % id)
			run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
			for t in 60:
				run.step(InputFrame.new())
			_check(hero.gun != null or not hero.stowed.is_empty(), "%s: he can take the gun" % id)
	_check(run.arena.zombies.is_empty(), "%s: a safe room stays empty" % id)
	# Players walk until the wall stops them, which is past the middle of the door.
	for i in 300:
		run.step(InputFrame.create(Vector2i.LEFT))
	run.step(InputFrame.new())
	_check(hero.position.x == run.arena.left_wall and run.door_in_reach(), "%s: he can leave from the wall" % id)
	for i in StreetRun.DOOR_TICKS:
		run.step(InputFrame.create(Vector2i.UP))
	_check(run.visit == null and run.state == StreetRun.State.WALKING and hero.position.x == room.door, "%s: he comes out at the same door" % id)
	_check(run.arena.right_wall > StreetRun.VIEW, "%s: the street is open again" % id)
	run.step(InputFrame.new())
	for i in StreetRun.DOOR_TICKS + 1:
		run.step(InputFrame.create(Vector2i.UP))
	_check(run.visit != null and room.pieces.all(func(piece: Room.Piece) -> bool: return piece.is_searched), "%s: what he searched stays open" % id)
	run.arena.free()


func _the_drugstore_has_bandages() -> void:
	var others := 0
	var extra := 0
	var stocked := 0
	for luck in 2000:
		var run := StreetRun.new(luck, Level.first())
		for room in run.rooms:
			var held := room.pieces.filter(func(piece: Room.Piece) -> bool: return piece.loot == Room.Loot.BANDAGE).size()
			if room.id == Room.HOSPITAL:
				stocked += room.pieces.size()
				extra += held
			else:
				others += held + int(room.owes_bandage)
		run.arena.free()
	_check(others == 0, "only the drugstore has bandages")
	_check(absf(extra * 100.0 / stocked - 5.0) < 1.0, "5 in 100 of its pieces hold one more, %d of %d" % [extra, stocked])
	# Whichever piece he starts with, that one has the bandage.
	for first in 3:
		var run := _street_with(Room.HOSPITAL)
		var room := run.rooms.filter(func(open: Room) -> bool: return open.id == Room.HOSPITAL)[0] as Room
		for piece in room.pieces:
			piece.loot = Room.Loot.NOTHING
		room.has_ambush = false
		_check(room.owes_bandage, "the drugstore always has a bandage")
		var hero := run.arena.hero
		hero.position.x = room.door
		run.wave_index = run.waves.size() - 1
		for i in StreetRun.DOOR_TICKS:
			run.step(InputFrame.create(Vector2i.UP))
		run.step(InputFrame.new())
		for i in 3:
			_walk_to(run, room.left + room.pieces[(first + i) % 3].center())
			for t in RoomVisit.SEARCH_TICKS:
				run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
			run.step(InputFrame.new())
			_check(hero.bandages == 1, "the first piece he searches gives the bandage, the empty ones none (%d, %d)" % [first, i])
		run.arena.free()


func _ambushes() -> void:
	var run := _street_with("hotel")
	var room := run.rooms[0]
	room.has_ambush = true
	run.arena.hero.position.x = room.door
	for i in StreetRun.DOOR_TICKS + 60:
		run.step(InputFrame.create(Vector2i.UP if i < StreetRun.DOOR_TICKS else Vector2i.ZERO))
	_check(run.arena.zombies.is_empty(), "the ambush waits until he goes deeper")
	var alarms := [0]
	run.visit.ambushed.connect(func() -> void: alarms[0] += 1)
	while run.arena.hero.position.x < room.left + RoomVisit.TRAP_AT:
		run.step(InputFrame.create(Vector2i.RIGHT))
	run.step(InputFrame.new())
	_check(not run.visit.is_calm(), "he can't search or leave once the trap springs")
	for i in 90:
		run.step(InputFrame.new())
	_check(run.arena.zombies.size() == 2, "two zombies ambush him")
	run.arena.hero.position.x = room.left + room.pieces[0].center()
	run.arena.hero.safe_ticks = 999
	for zombie in run.arena.zombies:
		zombie.position.x = room.left + 290.0
		zombie.attack_delay = 999
	for i in RoomVisit.SEARCH_TICKS + 5:
		run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
	_check(not room.pieces[0].is_searched, "he can't search during an ambush")
	run.arena.hero.position.x = room.left + Room.EXIT
	_check(not run.door_in_reach(), "the way out is shut during an ambush")
	for zombie in run.arena.zombies.duplicate():
		run.arena.zombies.erase(zombie)
		zombie.free()
	run.step(InputFrame.new())
	_check(run.door_in_reach(), "the way out opens after the ambush")
	run.step(InputFrame.new())
	_check(run.arena.zombies.is_empty() and alarms[0] == 1, "an ambush comes only once, and is announced")
	run.arena.free()

	run = _street_with("hotel")
	run.arena.hero.position.x = run.rooms[0].door
	run.state = StreetRun.State.FIGHTING
	_check(not run.door_in_reach(), "doors stay shut during a fight")
	run.state = StreetRun.State.WALKING
	_check(run.door_in_reach(), "the door works between fights")
	run.step(InputFrame.create(Vector2i.ZERO, ["attack_b"]))
	run.step(InputFrame.new())
	_check(not run.door_in_reach(), "he can't go in during a move")
	for i in 60:
		run.step(InputFrame.new())
	run.arena.add_zombie(run.arena.hero.position.x + 500.0)
	_check(not run.door_in_reach(), "he can't go in with a zombie about")
	run.arena.zombies.pop_back().free()
	run.arena.hero.gun = Gun.handgun()
	for i in 40:
		run.step(InputFrame.create(Vector2i.UP, [], ["shoot"]))
	_check(run.visit == null, "aiming up doesn't open the door")
	run.arena.free()

	run = _street_with("hotel")
	room = run.rooms[0]
	room.has_ambush = false
	run.arena.hero.position.x = room.door
	for i in StreetRun.DOOR_TICKS:
		run.step(InputFrame.create(Vector2i.UP))
	run.arena.hero.has_axe = true
	run.arena.add_axe(room.left + room.pieces[0].center())
	_walk_to(run, room.left + room.pieces[0].center())
	for i in RoomVisit.SEARCH_TICKS:
		run.step(InputFrame.create(Vector2i.ZERO, [], ["pickup"]))
	_check(room.pieces[0].is_searched, "a weapon on the floor doesn't stop a search")
	run.step(InputFrame.create(Vector2i(1, 0), ["attack_b"]))
	run.step(InputFrame.new())
	_check(run.arena.hero.move == null or not run.arena.hero.move.is_special, "kneeling to search is not half of a special")
	run.arena.free()

	var same := StreetRun.new(7)
	var again := StreetRun.new(7)
	var other := StreetRun.new(8)
	_check(_doors_of(same) == _doors_of(again) and _doors_of(same) != _doors_of(other), "the seed decides the doors, the loot and the traps")
	for one: StreetRun in [same, again, other]:
		one.arena.free()

	# Acid he sent back flies off as soon as it is out of sight.
	var arena := _arena(1, 400.0)
	arena.right_wall = 5000.0
	arena.view_left = 100.0
	arena.view_right = 420.0
	var acid := Acid.new(Vector2(300, -20), 1)
	acid.is_returned = true
	arena.acids.append(acid)
	arena.add_child(acid)
	_play(arena, "5*150", 1)
	_check(arena.acids.is_empty(), "returned acid doesn't keep the doors shut")


func _doors_of(run: StreetRun) -> String:
	var text := ""
	for room in run.rooms:
		text += "%s %s %s;" % [room.id, room.has_ambush, room.pieces.map(func(piece: Room.Piece) -> int: return piece.loot)]
	return text


func _walk_to(run: StreetRun, x: float) -> void:
	for i in 400:
		var gap := x - run.arena.hero.position.x
		if absf(gap) < 2.0:
			break
		run.step(InputFrame.create(Vector2i(int(signf(gap)), 0)))
	run.step(InputFrame.new())


func _street_with(id: String) -> StreetRun:
	for luck in 200:
		var run := StreetRun.new(luck)
		if run.rooms.slice(0, 3).any(func(room: Room) -> bool: return room.id == id):
			return run
		run.arena.free()
	return null


func _street() -> StreetRun:
	var run := StreetRun.new()
	root.add_child(run.arena)
	return run


func _beat_everyone(run: StreetRun) -> void:
	for i in 1000:
		for zombie in run.arena.zombies:
			if zombie.can_be_hit() and zombie.is_alive():
				zombie.take_hit(HeroMoves.thrown_axe_hit, Zombie.MAX_HEALTH, 1)
		run.arena.hero.health = Hero.MAX_HEALTH
		# Mash, in case a zombie is holding the hero.
		var pressed: Array[String] = []
		if i % 4 == 0:
			pressed.append("attack_a")
		run.step(InputFrame.create(Vector2i.ZERO, pressed))
		if run.state != StreetRun.State.FIGHTING:
			return


## Walks to the nearest zombie and presses attack, or walks right.
func _simple_player(arena: Arena, tick: int) -> InputFrame:
	var nearest: Zombie = null
	if arena.hero.prey is Chief:
		var ending: Array[String] = []
		if arena.hero.can_special_kill():
			ending.append("pickup")
		return InputFrame.create(Vector2i.ZERO, ending)
	for zombie in arena.zombies:
		if zombie.is_alive() and (nearest == null or absf(zombie.position.x - arena.hero.position.x) < absf(nearest.position.x - arena.hero.position.x)):
			nearest = zombie
	if nearest == null:
		return InputFrame.create(Vector2i(1, 0))
	var gap := nearest.position.x - arena.hero.position.x
	var direction := Vector2i(1 if gap > 0 else -1, 0)
	var pressed: Array[String] = []
	if absf(gap) < 26.0 and tick % 8 == 0:
		pressed.append("attack_b" if tick % 24 == 0 else "attack_a")
	return InputFrame.create(direction, pressed)


func _attacks_give_warning() -> void:
	_check(Zombie.LUNGE_WINDUP_TICKS >= 24 and Zombie.GRAB_WINDUP_TICKS >= 20, "attacks show at least a third of a second of warning")


func _a_crowd_takes_turns() -> void:
	var arena := _arena(1, 60.0, true)
	for x: float in [240.0, 200.0, 380.0, 400.0, 180.0]:
		arena.add_zombie(x)
	var most := 0
	var closest_waiting := 1000.0
	for i in 1500:
		arena.hero.health = Hero.MAX_HEALTH
		_play(arena, "5", 1)
		most = maxi(most, arena.zombies.filter(func(z: Zombie) -> bool: return z.is_attacking()).size())
	_check(most <= Arena.MAX_ATTACKERS and most > 0, "at most two attack at once, saw %d" % most)
	for i in arena.zombies.size():
		for j in range(i + 1, arena.zombies.size()):
			var a := arena.zombies[i]
			var b := arena.zombies[j]
			if a.state in Arena.CROWD_STATES and b.state in Arena.CROWD_STATES:
				closest_waiting = minf(closest_waiting, absf(a.position.x - b.position.x))
	_check(closest_waiting > 5.0, "waiting zombies don't stand inside each other, got %.1f" % closest_waiting)


func _hero_gets_a_break_after_being_hurt() -> void:
	var arena := _arena(1, 40.0, true)
	for x: float in [260.0, 250.0, 350.0]:
		arena.add_zombie(x)
	var last_hurt := -1000
	var shortest := 1000
	var tick := [0]
	var times: Array[int] = []
	arena.hero_hurt.connect(func(_at: Vector2) -> void: times.append(tick[0]))
	for i in 1500:
		arena.hero.health = Hero.MAX_HEALTH
		tick[0] = i
		_play(arena, "5" if i % 5 else ("5a" if i % 10 else "5b"), 1)
	for time in times:
		shortest = mini(shortest, time - last_hurt)
		last_hurt = time
	_check(times.size() > 1 and shortest >= Hero.HURT_TICKS + Hero.SAFE_AFTER_HURT, "no two hits in a row without a chance to act, shortest gap %d" % shortest)


func _hero_can_be_knocked_out() -> void:
	var arena := _grabbed(1)
	arena.hero.health = 3
	_play(arena, "5*60", 1)
	_check(arena.hero.state == Hero.State.KNOCKED_OUT, "a grab can knock the hero out")
	_check(arena.zombies[0].state != Zombie.State.GRABBING, "the zombie lets go of a knocked out hero")
	_play(arena, "6a 5j 5*100", 1)
	_check(arena.hero.state == Hero.State.KNOCKED_OUT and arena.hero.on_ground(), "a knocked out hero stays down")
	_check(arena.zombies.all(func(z: Zombie) -> bool: return not z.is_attacking()), "zombies leave a knocked out hero alone")


func _zombies_die_and_are_cleared() -> void:
	for script: String in ["5a 5*14", "2a 5*60", "2 2 3 3 6a 5*90"]:
		var arena := _arena(1, 18.0, true)
		arena.zombies[0].health = 1
		_play(arena, script, 1)
		_check(not arena.zombies[0].is_alive(), "%s kills a weak zombie" % script)
		_play(arena, "5*200", 1)
		_check(arena.zombies.is_empty(), "%s: the dead zombie is cleared" % script)
		_check(arena.hero.health == Hero.MAX_HEALTH, "%s: a dead zombie does no harm" % script)


func _a_zombie_can_walk_in_from_outside() -> void:
	var arena := _arena(1, 1500.0, true)
	arena.left_wall = 200.0
	var zombie := arena.add_zombie(150.0)
	_play(arena, "5", 1)
	_check(not zombie.can_be_hit(), "a zombie can't be hit before it is in view")
	_check(zombie.state == Zombie.State.WALK, "a zombie walks in, not glides")
	_check(zombie.position.x < 160.0, "a new zombie does not pop onto the street")
	_play(arena, "5*120", 1)
	_check(zombie.on_street, "a new zombie walks onto the street")


## A zombie that has just started its lunge wind-up, 34 pixels away.
func _lunging(side: int) -> Arena:
	var arena := _arena(side, 34.0, true)
	arena.zombies[0].attack_delay = 0
	_play(arena, "5", side)
	_check(arena.zombies[0].state == Zombie.State.LUNGE_WINDUP, "zombie in range winds up (side %d)" % side)
	return arena


func _grabbed(side: int) -> Arena:
	var arena := _arena(side, 14.0, true)
	arena.zombies[0].attack_delay = 0
	_play(arena, "5*30", side)
	return arena


## Every zombie state seen while the hero stands still.
func _watch(arena: Arena, ticks: int, side: int) -> Array[Zombie.State]:
	var seen: Array[Zombie.State] = []
	for i in ticks:
		_play(arena, "5", side)
		if arena.zombies[0].state not in seen:
			seen.append(arena.zombies[0].state)
	return seen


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
## The zombies are training partners, unless `fights_back`.
func _arena(side: int, distance: float, fights_back := false) -> Arena:
	var arena := Arena.new()
	arena.left_wall = -1000.0
	arena.right_wall = 2000.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	arena.add_zombie(300.0 + distance * side)
	arena.zombies[0].facing = -side
	_started = []
	arena.hero.move_started.connect(func(move: Move) -> void: _started.append(move.id))
	arena.zombies[0].fights_back = fights_back
	root.add_child(arena)
	return arena


func _add_partner(arena: Arena, x: float) -> Zombie:
	var zombie := arena.add_zombie(x)
	zombie.fights_back = false
	return zombie


func _play(arena: Arena, script: String, side: int) -> void:
	for token in script.split(" ", false):
		var parts := token.split("*")
		var digit := int(parts[0].left(1)) - 1
		var direction := Vector2i((digit % 3 - 1) * side, 1 - floori(digit / 3.0))
		var pressed: Array[String] = []
		var held: Array[String] = []
		for letter in parts[0].substr(1):
			# A capital is held from before, not pressed again.
			(pressed if letter == letter.to_lower() else held).append({"a": "attack_a", "b": "attack_b", "j": "jump", "e": "pickup", "t": "throw", "p": "parry", "f": "shoot", "w": "switch"}[letter.to_lower()])
		for i in (int(parts[1]) if parts.size() > 1 else 1):
			arena.step(InputFrame.create(direction, pressed, pressed + held))


func _check(passed: bool, what: String) -> void:
	_checks += 1
	if not passed:
		_failures += 1
		printerr("FAIL: " + what)


## The Chief in front of the hero, ready to begin `attack`.
func _chief_arena(side: int, distance: float, attack := Zombie.State.IDLE) -> Arena:
	var arena := Arena.new()
	arena.left_wall = 0.0
	arena.right_wall = 600.0
	arena.hero.position.x = 300.0
	arena.hero.facing = side
	root.add_child(arena)
	var chief := arena.add_chief(300.0 + distance * side)
	chief.facing = -side
	if attack != Zombie.State.IDLE:
		chief._begin_attack(attack)
	return arena


func _chief_of(arena: Arena) -> Chief:
	return arena.zombies[0] as Chief


## Plays until just before the Chief's blow can land, then parries it.
func _parry_the_chief(arena: Arena, side: int) -> void:
	for i in 200:
		var chief := _chief_of(arena)
		var gap := absf(chief.position.x - arena.hero.position.x)
		if chief.state == Zombie.State.CHARGE and gap < 40.0 or chief.state in [Zombie.State.CHOP, Zombie.State.SWING] and chief._state_tick >= chief._windup_ticks() - 4:
			break
		_play(arena, "5", side)
	_play(arena, "5p 5*12", side)


func _the_chief_does_not_flinch(side: int) -> void:
	for script: String in ["5a 5*12", "5b 5*20", "2 2 3 3 6a 5*20", "6 2 3a 5*20", "2 2 1 1 4b 5*30"]:
		var arena := _chief_arena(side, 20.0, Zombie.State.CHOP)
		var at := _chief_of(arena).position.x
		_play(arena, script, side)
		var chief := _chief_of(arena)
		_check(chief.health < Chief.CHIEF_HEALTH, "%s hurts the Chief (side %d)" % [script, side])
		_check(chief.state in [Zombie.State.CHOP, Zombie.State.IDLE], "%s doesn't stop his chop (side %d)" % [script, side])
		_check(chief.position.x == at and chief.on_ground(), "%s doesn't move him (side %d)" % [script, side])
	var chained := _chief_arena(side, 20.0)
	var best := [0]
	chained.combo_changed.connect(func(hits: int, _damage: int) -> void: best[0] = maxi(best[0], hits))
	_started = []
	chained.hero.move_started.connect(func(move: Move) -> void: _started.append(move.id))
	_play(chained, "5a 5*8 5a 5*8 2 2 3 3 6a 5*10", side)
	_check("battering_ram" in _started and best[0] == 3, "chains and finishers work on him, got %s with %d hits (side %d)" % [_started, best[0], side])


func _the_chief_warns_before_he_hits(side: int) -> void:
	for attack: Zombie.State in [Zombie.State.CHOP, Zombie.State.SWING, Zombie.State.CHARGE_WINDUP]:
		for burning: bool in [false, true]:
			var arena := _chief_arena(side, 30.0, attack)
			_chief_of(arena).is_burning = burning
			var ticks := 0
			while arena.hero.health == Hero.MAX_HEALTH and ticks < 200:
				_play(arena, "5", side)
				ticks += 1
			_check(ticks >= 24 and ticks < 200, "attack %d (burning %s) hits after a clear warning, got %d ticks (side %d)" % [attack, burning, ticks, side])


func _the_chief_can_be_dodged(side: int) -> void:
	var chopped := _chief_arena(side, 28.0, Zombie.State.CHOP)
	_play(chopped, "4*30 5*20", side)
	_check(chopped.hero.health == Hero.MAX_HEALTH, "stepping back avoids the chop (side %d)" % side)
	var swung := _chief_arena(side, 28.0, Zombie.State.SWING)
	_play(swung, "5*%d 5j 5*30" % (_chief_of(swung)._windup_ticks() - 9), side)
	_check(swung.hero.health == Hero.MAX_HEALTH, "a jump clears the low swing (side %d)" % side)
	var charged := _chief_arena(side, 110.0, Zombie.State.CHARGE_WINDUP)
	for i in 200:
		if _chief_of(charged).state == Zombie.State.CHARGE and absf(_gap_to_nearest(charged)) < 60.0:
			break
		_play(charged, "5", side)
	_play(charged, "5j 5*60", side)
	_check(charged.hero.health == Hero.MAX_HEALTH, "a jump clears the charge (side %d)" % side)
	_check(signf(_chief_of(charged).position.x - 300.0) == -side, "the charge runs on past him (side %d)" % side)


func _a_parry_staggers_the_chief(side: int) -> void:
	for attack: Zombie.State in [Zombie.State.CHOP, Zombie.State.SWING, Zombie.State.CHARGE_WINDUP]:
		var arena := _chief_arena(side, 30.0 if attack != Zombie.State.CHARGE_WINDUP else 90.0, attack)
		_parry_the_chief(arena, side)
		var chief := _chief_of(arena)
		_check(_is_staggered(chief), "a parry staggers him out of attack %d, without stunning him (side %d)" % [attack, side])
		_check(arena.hero.health == Hero.MAX_HEALTH, "a parry of attack %d costs nothing (side %d)" % [attack, side])
		var ticks := 0
		while chief.state == Zombie.State.STUNNED and ticks < 400:
			_play(arena, "5", side)
			ticks += 1
		_check(ticks > 10 and ticks <= Chief.STAGGER + Hero.PARRY_FREEZE, "he is soon back from attack %d, after %d ticks (side %d)" % [attack, ticks, side])


func _is_staggered(chief: Chief) -> bool:
	return chief.state == Zombie.State.STUNNED and not chief.is_stunned()


func _a_missed_charge_ends_at_the_wall(side: int) -> void:
	for jumps: bool in [true, false]:
		var arena := _chief_arena(side, 110.0, Zombie.State.CHARGE_WINDUP)
		arena.left_wall = 180.0
		arena.right_wall = 420.0
		var chief := _chief_of(arena)
		var was_stunned := false
		var jumped := false
		for i in 280:
			var now := jumps and not jumped and chief.state == Zombie.State.CHARGE and absf(_gap_to_nearest(arena)) < 60.0
			jumped = jumped or now
			_play(arena, "5j" if now else "5", side)
			was_stunned = was_stunned or chief.is_stunned()
		_check(was_stunned == jumps, "only a charge that missed stuns him at the wall (jumped %s, side %d)" % [jumps, side])
		_check(not chief.is_stunned(), "he comes back from it (side %d)" % side)


func _one_hit_kills_need_a_stunned_chief(side: int) -> void:
	var kicks: Array[String] = ["5j 5*6 5b 5*40", "2 2 3 3 6b 5*40"]
	for kick in kicks:
		var arena := _chief_arena(side, 40.0)
		_chief_of(arena).attack_delay = 200
		var bounced := [0]
		arena.hit_bounced_off.connect(func(_at: Vector2) -> void: bounced[0] += 1)
		_play(arena, kick, side)
		_check(_chief_of(arena).health == Chief.CHIEF_HEALTH and bounced[0] == 1, "%s bounces off him, %d times (side %d)" % [kick, bounced[0], side])
		_check(arena.hero.state == Hero.State.DOWN, "%s still leaves the hero down (side %d)" % [kick, side])
		var stunned := _chief_arena(side, 40.0)
		var staggered := _chief_arena(side, 40.0)
		_chief_of(staggered).get_parried(side)
		_chief_of(staggered)._stun_left = 200
		_play(staggered, kick, side)
		_check(_chief_of(staggered).health == Chief.CHIEF_HEALTH, "%s bounces off while he only staggers (side %d)" % [kick, side])
		_chief_of(stunned)._hit_the_wall()
		_chief_of(stunned)._stun_left = 200
		_play(stunned, kick, side)
		_check(_chief_of(stunned).health == Chief.CHIEF_HEALTH - ceili(Chief.CHIEF_HEALTH / 8.0), "%s takes an eighth while he is stunned, left %d (side %d)" % [kick, _chief_of(stunned).health, side])


func _the_chief_catches_fire_at_half_health(side: int) -> void:
	var arena := _chief_arena(side, 90.0)
	var chief := _chief_of(arena)
	var lit := [0]
	chief.caught_fire.connect(func() -> void: lit[0] += 1)
	chief.health = Chief.CHIEF_HEALTH / 2
	_play(arena, "5*10", side)
	_check(chief.state == Zombie.State.IGNITING and not chief.can_be_hit(), "he catches fire and can't be hit meanwhile (side %d)" % side)
	_play(arena, "5*%d" % (Chief.IGNITE_TICKS + 1), side)
	_check(chief.is_burning and lit[0] == 1, "he catches fire once (side %d)" % side)
	chief._begin_attack(Zombie.State.CHOP)
	_check(chief._windup_ticks() < Cel.length_of(chief._cels(Chief._windups)), "on fire he is faster (side %d)" % side)
	_play(arena, "5*50", side)
	_check(arena.fires.size() == Chief.CHOP_FIRES.size(), "his chop leaves flames, got %d (side %d)" % [arena.fires.size(), side])
	var before := arena.fires.size()
	chief._begin_attack(Zombie.State.CHARGE_WINDUP)
	for i in 90:
		arena.hero.health = Hero.MAX_HEALTH
		_play(arena, "5", side)
	_check(arena.fires.size() > before, "his charge leaves flames (side %d)" % side)
	for i in 1200:
		arena.hero.health = Hero.MAX_HEALTH
		_play(arena, "5", side)
		if arena.fires.any(func(fire: StreetFire) -> bool: return fire.position.x < arena.left_wall or fire.position.x > arena.right_wall):
			_check(false, "flames stay inside the walls (side %d)" % side)
			break


## The Chief with the hose in his hands, ready to begin `attack`.
func _hose_arena(side: int, distance: float, attack := Zombie.State.IDLE) -> Arena:
	var arena := _chief_arena(side, distance)
	var chief := _chief_of(arena)
	chief.has_hose = true
	if attack != Zombie.State.IDLE:
		chief._begin_attack(attack)
	return arena


func _the_chief_fetches_the_hose(side: int) -> void:
	var arena := _chief_arena(side, 90.0)
	var chief := _chief_of(arena)
	chief.hydrant_x = 300.0 - 60.0 * side
	chief.is_burning = true
	chief.take_hit(Hit.new(), 10000, side)
	_check(chief.health == roundi(Chief.CHIEF_HEALTH * (Chief.HOSE_SHARE - Chief.SPARED_SHARE)), "no hit skips the hose, left %d (side %d)" % [chief.health, side])
	arena._on_fire_dropped(200.0)
	var taken := [0]
	chief.took_hose.connect(func() -> void: taken[0] += 1)
	_play(arena, "5*10", side)
	_check(chief.state == Zombie.State.FETCHING_HOSE and not chief.can_be_hit(), "at a quarter he goes for the hose and can't be hit (side %d)" % side)
	for i in 400:
		if chief.has_hose:
			break
		_play(arena, "5", side)
	_check(chief.has_hose and not chief.is_burning and taken[0] == 1, "he tears it off once, and the water puts him out (side %d)" % side)
	_check(absf(chief.position.x - chief.hydrant_x) < 25.0, "he takes it at the hydrant, %.0f away (side %d)" % [chief.position.x - chief.hydrant_x, side])
	_check(arena.hero.health == Hero.MAX_HEALTH, "fetching it does no harm (side %d)" % side)
	_play(arena, "5*30", side)
	_check(arena.fires.is_empty(), "the flames on the street go out (side %d)" % side)


func _the_lashes_can_be_answered(side: int) -> void:
	for attack: Zombie.State in [Zombie.State.HIGH_LASH, Zombie.State.LOW_LASH]:
		for distance: float in [20.0, 90.0]:
			var hit := _hose_arena(side, distance, attack)
			var ticks := 0
			while hit.hero.health == Hero.MAX_HEALTH and ticks < 100:
				_play(hit, "5", side)
				ticks += 1
			_check(ticks >= 24 and ticks < 100, "lash %d hits from %.0f after a clear warning, got %d ticks (side %d)" % [attack, distance, ticks, side])
			var parried := _hose_arena(side, distance, attack)
			_play(parried, "5*%d 5p 5*12" % (_chief_of(parried)._windup_ticks() - 4), side)
			_check(_is_staggered(_chief_of(parried)) and parried.hero.health == Hero.MAX_HEALTH, "a parry staggers him out of lash %d from %.0f (side %d)" % [attack, distance, side])
		var far := _hose_arena(side, 125.0, attack)
		_play(far, "5*60", side)
		_check(far.hero.health == Hero.MAX_HEALTH, "lash %d can't reach further than the hose (side %d)" % [attack, side])
	var over := _hose_arena(side, 70.0, Zombie.State.LOW_LASH)
	_play(over, "5*%d 5j 5*30" % (_chief_of(over)._windup_ticks() - 9), side)
	_check(over.hero.health == Hero.MAX_HEALTH, "a jump clears the low lash (side %d)" % side)
	var under := _hose_arena(side, 70.0, Zombie.State.HIGH_LASH)
	_play(under, "5*%d 5j 5*30" % (_chief_of(under)._windup_ticks() - 9), side)
	_check(under.hero.health < Hero.MAX_HEALTH, "a jump doesn't clear the high lash (side %d)" % side)
	var rushed := _hose_arena(side, 90.0, Zombie.State.HIGH_LASH)
	_play(rushed, "5*%d 5p 5*12" % (_chief_of(rushed)._windup_ticks() - 4), side)
	for i in 100:
		if absf(_gap_to_nearest(rushed)) < 24.0:
			break
		_play(rushed, "6", side)
	_play(rushed, "5a 5*11", side)
	_check(_is_staggered(_chief_of(rushed)) and _chief_of(rushed).health < Chief.CHIEF_HEALTH, "after a parry from afar there is time to reach him (side %d)" % side)


func _the_hose_grabs(side: int) -> void:
	var until_thrown := "5*%d" % (Chief.LASSO_TICKS + 2)
	var held := _hose_arena(side, 90.0, Zombie.State.LASSO)
	_play(held, until_thrown, side)
	_check(held.hero.state == Hero.State.GRABBED and held.hero.health == Hero.MAX_HEALTH, "the hose holds him without hurting yet (side %d)" % side)
	_play(held, "5*120", side)
	_check(held.hero.health == Hero.MAX_HEALTH - Chief.PUNCH_DAMAGE, "he is pulled in and punched once, %d left (side %d)" % [held.hero.health, side])
	_check(held.hero.state != Hero.State.GRABBED and _chief_of(held)._prey == null, "the punch ends the grab (side %d)" % side)
	for distance: float in [22.0, 90.0]:
		var freed := _hose_arena(side, distance, Zombie.State.LASSO)
		_play(freed, until_thrown + " 5a 5*5 5b 5*5 5a 5*5 5b 5*5 5a 5*5 5b 5*5 5a", side)
		_check(freed.hero.state != Hero.State.GRABBED and freed.hero.health == Hero.MAX_HEALTH, "mashing breaks free in time from %.0f (side %d)" % [distance, side])
		_check(_is_staggered(_chief_of(freed)), "breaking free leaves him open (side %d)" % side)
	var jumped := _hose_arena(side, 70.0, Zombie.State.LASSO)
	_play(jumped, "5*%d 5j 5*40" % (Chief.LASSO_TICKS - 9), side)
	_check(jumped.hero.health == Hero.MAX_HEALTH and jumped.hero.state != Hero.State.GRABBED, "a jump clears the thrown hose (side %d)" % side)
	var parried := _hose_arena(side, 90.0, Zombie.State.LASSO)
	_play(parried, "5*%d 5p 5*12" % (Chief.LASSO_TICKS - 4), side)
	_check(_is_staggered(_chief_of(parried)), "a parry stops the thrown hose (side %d)" % side)
	var dying := _hose_arena(side, 60.0, Zombie.State.LASSO)
	dying.hero.health = 5
	_play(dying, "5*200", side)
	_check(dying.hero.state == Hero.State.KNOCKED_OUT and _chief_of(dying)._prey == null, "the punch can end the fight (side %d)" % side)


func _the_chief_kneels_and_gets_his_own_kill(side: int) -> void:
	var arena := _chief_arena(side, 20.0)
	var chief := _chief_of(arena)
	var bandages := arena.hero.bandages
	var next := arena.next_kill
	chief.has_hose = true
	chief.health = 3
	arena._on_fire_dropped(200.0)
	_play(arena, "5a 5*20", side)
	_check(chief.state == Zombie.State.KNEELING and chief.is_alive(), "the last hit brings him to his knees (side %d)" % side)
	_check(chief.is_glowing() and not chief.can_be_hit(), "he glows and can't be hit (side %d)" % side)
	_play(arena, "5*600", side)
	_check(chief.state == Zombie.State.KNEELING and chief.is_glowing(), "he waits as long as it takes (side %d)" % side)
	_check(arena.fires.is_empty(), "his flames go out (side %d)" % side)
	_check(arena.hero.health == Hero.MAX_HEALTH, "he does no more harm (side %d)" % side)
	_play(arena, "5e 5*5", side)
	_check(arena.special_kill is ChiefKill, "E starts the kill made for him (side %d)" % side)
	_play(arena, "5*%d" % (SpecialKill.length_of(ChiefKill.KILL) + 10), side)
	_check(not chief.is_alive() and arena.hero.state == Hero.State.FREE, "it ends him, and the hero can move again (side %d)" % side)
	_check(arena.hero.bandages == bandages and arena.next_kill == next, "it earns the helmet, not a bandage (side %d)" % side)
	_play(arena, "5*%d" % (Zombie.DEAD_TICKS + 1), side)
	_check(arena.zombies.is_empty(), "he is gone afterwards (side %d)" % side)


func _flames_burn_and_die_down() -> void:
	var arena := _chief_arena(1, 250.0)
	_chief_of(arena).attack_delay = 10000
	arena._on_fire_dropped(300.0)
	_play(arena, "5*%d" % (StreetFire.FLARE_UP_TICKS - 2), 1)
	_check(arena.hero.health == Hero.MAX_HEALTH, "small flames do no harm yet")
	_play(arena, "5*5", 1)
	_check(arena.hero.health == Hero.MAX_HEALTH - StreetFire.DAMAGE, "standing in flames hurts once")
	arena.hero.health = Hero.MAX_HEALTH
	arena.hero.position.x = 100.0
	_play(arena, "5*%d" % (StreetFire.LIFE + StreetFire.DIE_DOWN_TICKS), 1)
	_check(arena.fires.is_empty(), "flames die down")
	arena._on_fire_dropped(arena.left_wall - 5.0)
	_check(arena.fires.is_empty(), "no flames outside the walls")


func _the_axe_sticks_in_the_chief() -> void:
	var arena := _chief_arena(1, 20.0)
	_chief_of(arena).attack_delay = 10000
	arena.hero._take(CarriedWeapon.of_axe(0, Hero.CLEAN_AXE_HITS))
	_play(arena, "5a 5*20", 1)
	_check(arena.hero.state == Hero.State.STUCK, "the bloody axe sticks in him")
	_check(_chief_of(arena).state in [Zombie.State.IDLE, Zombie.State.WALK], "that doesn't hold him still")
	_play(arena, "5b 5*60", 1)
	_check(arena.hero.state == Hero.State.FREE, "a kick frees the axe")


func _the_chief_comes_after_the_last_wave() -> void:
	var run := _street()
	run.skip_to_chief()
	run.step(InputFrame.new())
	_check(run.state == StreetRun.State.WALKING and run.chief == null, "the Chief waits until the hero reaches the end")
	for i in 200:
		if run.chief:
			break
		run.step(InputFrame.create(Vector2i(1, 0)))
	_check(run.chief != null and run.state == StreetRun.State.FIGHTING, "the Chief comes at the end of the street")
	_check(run.chief.position.x < run.view_left(), "he comes from off screen")
	run.arena.hero.safe_ticks = 100000
	for i in 200:
		run.step(InputFrame.new())
	_check(run.chief.on_street, "he walks onto the street")
	run.chief.health = 1
	run.chief._kneel()
	run.arena.hero.position.x = run.chief.position.x + 24.0
	run.step(InputFrame.create(Vector2i.ZERO, ["pickup"]))
	for i in 400:
		run.step(InputFrame.new())
	_check(run.state == StreetRun.State.WON, "ending him clears the street")
	run.arena.queue_free()


## One button, or kicks alone, must not win. Parrying and answering must.
func _only_good_play_beats_the_chief() -> void:
	for script: String in ["5a 5*11", "5b 5*19", "5a 5*8 5a 5*8 5b 5*18", "5j 5*6 6b 5*70"]:
		_check(not _beats_the_chief(script, false), "only %s loses to the Chief" % script)
	_check(_beats_the_chief("5a 5*8 5a 5*8 5b 5*18", true), "parries and simple combos beat the Chief")


func _beats_the_chief(script: String, parries: bool) -> bool:
	var arena := _chief_arena(1, 100.0)
	arena.left_wall = 150.0
	arena.right_wall = 450.0
	var queue: Array[String] = []
	for i in 60 * 120:
		var chief := _chief_of(arena)
		var side := 1 if chief.position.x > arena.hero.position.x else -1
		var gap := absf(chief.position.x - arena.hero.position.x)
		if arena.hero.state == Hero.State.KNOCKED_OUT:
			return false
		if chief.state == Zombie.State.KNEELING:
			return true
		if parries and chief.is_attacking():
			queue.clear()
			var is_near := chief.state == Zombie.State.CHARGE and gap < 40.0
			var strikes_at := Chief.LASSO_TICKS if chief.state == Zombie.State.LASSO else chief._windup_ticks()
			var is_now := chief.state not in [Zombie.State.CHARGE_WINDUP, Zombie.State.CHARGE] and absi(chief._state_tick - strikes_at + 3) <= 2
			_play(arena, "5p" if (is_near or is_now) and i % 2 == 0 else ("4" if chief.state == Zombie.State.CHARGE_WINDUP and gap < 80.0 else "5"), side)
		elif queue.is_empty() and gap > 28.0:
			_play(arena, "6", side)
		else:
			if queue.is_empty():
				for token in script.split(" "):
					for j in (int(token.get_slice("*", 1)) if "*" in token else 1):
						queue.append(token.get_slice("*", 0))
			_play(arena, queue.pop_front(), side)
	return false


func _another_try_keeps_the_sword() -> void:
	for trades_late: bool in [false, true]:
		var lost := _street()
		if not trades_late:
			lost.arena.hero.take_sparda()
		lost.wave_index = lost.level.retry_wave - 1
		lost._put_hero(lost.level.last_block() + 1.0)
		lost.step(InputFrame.new())
		if trades_late:
			lost.arena.hero.take_sparda()
		lost.skip_to_chief()
		lost._meet_chief()
		lost.arena.hero.lose_health(1000)
		lost.step(InputFrame.new())
		var again := _street()
		again.retry(lost)
		var hero := again.arena.hero
		_check(hero.has_sparda and hero.weapons().is_empty() and hero.armor.is_empty(), "another try keeps the sword and Dante (traded in the last block: %s)" % trades_late)
		hero.wear(Hero.JACKET)
		_check(hero.armor.is_empty(), "and still no armor")


func _another_try_starts_at_wave_ten() -> void:
	var run := _street()
	var hero := run.arena.hero
	hero.wear(Hero.JACKET)
	hero.wear(Hero.PANTS)
	hero.bandages = 2
	hero.bag_bullets = 5
	hero._take(CarriedWeapon.of_axe(4, 0))
	var handgun := Gun.handgun()
	handgun.bullets = handgun.capacity
	hero._take(CarriedWeapon.of_gun(handgun))
	run.wave_index = run.level.retry_wave - 1
	run._put_hero(run.level.last_block() - 1.0)
	run.step(InputFrame.new())
	_check(run.retry_gear == null, "his gear isn't kept before he gets to the last block")
	run._put_hero(run.level.last_block() + 1.0)
	run.step(InputFrame.new())
	_check(run.retry_gear != null, "his gear is kept on the way to wave 10")
	# All of it gets used up before he loses.
	handgun.bullets = 0
	hero.bandages = 0
	hero.bag_bullets = 0
	hero.drop(hero.stowed[0])
	run.skip_to_chief()
	run._meet_chief()
	hero.lose_health(1000)
	run.step(InputFrame.new())
	_check(run.can_retry(), "after losing to the Chief he can try again from wave 10")
	var lost := run
	for attempt in 2:
		var again := _street()
		again.retry(lost)
		var he := again.arena.hero
		_check(again.state == StreetRun.State.WALKING and again.wave_index == 9 and again.chief == null, "another try starts on the way to wave 10")
		_check(he.health == Hero.MAX_HEALTH and he.armor.size() == 2 and he.bandages == 2 and he.bag_bullets == 5, "he has full health, his armor and his supplies again")
		_check(he.gun == handgun and handgun.bullets == handgun.capacity, "his gun is in his hand and loaded as before, got %d" % handgun.bullets)
		_check(he.stowed.size() == 1 and he.stowed[0].gun == null and he.stowed[0].axe_wear == 4, "his axe is on his back, as worn as before")
		_check(again.ticks == lost.ticks, "the clock goes on, got %d" % again.ticks)
		for i in 200:
			again.step(InputFrame.create(Vector2i.LEFT))
		_check(he.position.x >= run.level.last_block() and again.view_left() >= run.level.last_block(), "he can't go back for the things behind him, got %.0f" % he.position.x)
		he.position.x = again.waves[9].center
		again.step(InputFrame.new())
		_check(again.state == StreetRun.State.FIGHTING, "wave 10 starts when he gets there")
		he.lose_health(1000)
		again.step(InputFrame.new())
		_check(again.can_retry(), "losing on the way back to the Chief starts at wave 10 again")
		handgun.bullets = 1
		if lost != run:
			lost.arena.queue_free()
		lost = again
	lost.arena.queue_free()
	run.arena.queue_free()
	var bare := _street()
	Gear.of(Hero.new()).give_to(bare.arena.hero)
	_check(bare.arena.hero.weapons().is_empty(), "with nothing before, he has nothing again")
	bare.arena.queue_free()
	var early := _street()
	early.retry_gear = Gear.new()
	early.arena.hero.lose_health(1000)
	early.step(InputFrame.new())
	_check(early.state == StreetRun.State.LOST and not early.can_retry(), "losing before the Chief starts the street over")
	early.arena.queue_free()


func _first_level() -> StreetRun:
	var run := StreetRun.new(0, Level.first())
	root.add_child(run.arena)
	return run


func _the_first_level_has_four_waves() -> void:
	var level := Level.first()
	_check(level.waves.size() == 4, "level 1 has four waves, got %d" % level.waves.size())
	for i in level.waves.size():
		_check(i == 0 or level.waves[i].center > level.waves[i - 1].center and level.waves[i].arrivals.size() > level.waves[i - 1].arrivals.size(), "wave %d comes later and is bigger" % (i + 1))
	_check(level.waves[-1].center >= level.last_block() and level.waves[-1].center < level.chief_at(), "the last wave is in the block where another try starts")
	_check(level.lessons.size() == Skills.SPECIALS.size(), "every special is taught")
	_check(Level.long_night().waves.size() == 12, "the twelve waves are still there")


const INPUTS: Dictionary[String, String] = {"shove": "2*2 3*2 6a", "flying_kick": "2*2 3*2 6b", "spin_sweep": "2*2 1*2 4b", "uppercut": "6*2 2*2 3a"}


func _unknown_specials_stay_normals(side: int) -> void:
	for special: String in Skills.SPECIALS:
		for knows: bool in [false, true]:
			var arena := _arena(side, 18.0)
			arena.hero.skills = Skills.new()
			if knows:
				arena.hero.skills.learn(special)
			_play(arena, INPUTS[special] + " 5*6", side)
			_check((special in _started) == knows, "%s works only once it is learned (%s, side %d), got %s" % [special, knows, side, _started])
			_check(knows or _started.size() == 1, "before that, the button still gives a normal (side %d), got %s" % [side, _started])
			arena = _arena(side, 18.0)
			arena.hero.skills = Skills.new()
			if knows:
				arena.hero.skills.learn(special)
			_play(arena, "5a 5*8 5a 5*8 " + INPUTS[special] + " 5*6", side)
			var finisher := HeroMoves.named(special).finisher
			_check((finisher in _started) == knows, "%s comes with its special (%s, side %d), got %s" % [finisher, knows, side, _started])


## Holding the axe or the sword is enough for their own finishers.
func _a_weapon_brings_its_own_finishers(side: int) -> void:
	for special: String in ["uppercut", "spin_sweep"]:
		var arena := _arena(side, 18.0)
		arena.hero.skills = Skills.new()
		arena.hero.has_axe = true
		_play(arena, "5a 5*9 5a 5*9 " + INPUTS[special] + " 5*6", side)
		_check(HeroMoves.named(special).axe_finisher in _started, "the axe brings %s (side %d), got %s" % [HeroMoves.named(special).axe_finisher, side, _started])
	var sword := _sparda_arena(side, 26.0)
	sword.hero.skills = Skills.new()
	_play(sword, "5a 5*20 5a 5*18 " + INPUTS["uppercut"] + " 5*40", side)
	_check("greatsword_slam" in _started, "the sword brings its finishers (side %d), got %s" % [side, _started])


func _each_wave_teaches_a_combo() -> void:
	var run := _first_level()
	var learned: Array[String] = []
	var found: Array[String] = []
	run.lesson_learned.connect(learned.append)
	run.weapon_found.connect(found.append)
	_check(run.arena.hero.skills.specials.is_empty(), "he starts with the basics")
	for wave in run.level.waves.size():
		run.arena.hero.position.x = run.waves[wave].center
		run.step(InputFrame.new())
		_beat_everyone(run)
		_check(learned.size() == wave + 1 and learned[-1] == run.level.lessons[wave + 1], "wave %d teaches one special, got %s" % [wave + 1, learned])
	_check(run.arena.hero.skills.specials.size() == 4, "he knows all four when he meets the Chief")
	run.arena.hero.has_axe = true
	for i in 3:
		run.step(InputFrame.new())
	run.arena.hero.has_axe = false
	run.arena.hero.gun = Gun.handgun()
	run.step(InputFrame.new())
	_check(found == [Skills.AXE, Skills.GUN], "each kind of weapon is announced once, got %s" % [found])
	run.arena.queue_free()


func _the_first_level_can_be_won() -> void:
	var run := _first_level()
	for i in 60 * 60 * 10:
		if run.state == StreetRun.State.WON:
			break
		run.arena.hero.health = Hero.MAX_HEALTH
		run.step(_simple_player(run.arena, i))
	_check(run.state == StreetRun.State.WON, "a simple player gets through level 1, got to wave %d" % (run.wave_index + 1))
	_check(run.arena.hero.is_at_rest(), "he can move again at the end")
	run.arena.queue_free()


## At the end of the street, just before the scene.
func _before_the_chief() -> StreetRun:
	var run := _first_level()
	run.skip_to_chief()
	for i in 300:
		if run.entrance:
			break
		run.step(InputFrame.create(Vector2i(1, 0)))
	_check(run.state == StreetRun.State.ENTRANCE and run.chief == null, "the scene plays before the Chief can be fought")
	return run


func _the_chief_makes_an_entrance() -> void:
	# Once untouched, and once with every button mashed.
	for mashes: bool in [false, true]:
		var run := _before_the_chief()
		var beats: Array[String] = []
		run.entrance.beat_started.connect(beats.append)
		var ticks := 0
		var is_calm := true
		while run.state == StreetRun.State.ENTRANCE and ticks < 3000:
			ticks += 1
			var pressed: Array[String] = []
			if mashes and ticks % 3 == 0:
				pressed.assign(InputFrame.BUTTONS)
			run.step(InputFrame.create(Vector2i(ticks % 3 - 1, 0) if mashes else Vector2i.ZERO, pressed))
			is_calm = is_calm and run.arena.hero.health == Hero.MAX_HEALTH and run.arena.zombies.size() <= 1
		_check(is_calm, "nobody gets hurt in the scene")
		_check(beats.size() == ChiefEntrance.BEATS.size(), "mashing doesn't skip the scene (mashing %s), got %s" % [mashes, beats])
		_check(mashes or absi(ticks - ChiefEntrance.total_ticks()) <= 2, "it takes as long as planned, %d" % ticks)
		_check(run.state == StreetRun.State.FIGHTING and run.chief != null, "then the fight starts (mashing %s)" % mashes)
		var gap := run.arena.hero.position.x - run.chief.position.x
		_check(gap > 100.0 and run.chief.facing == 1 and run.arena.hero.facing == -1, "they face each other from a distance, %.0f" % gap)
		_check(run.arena.hero.is_at_rest() or mashes, "he can move right away")
		run.arena.queue_free()


func _the_entrance_waits_for_the_last_card() -> void:
	var run := _first_level()
	run.skip_to_chief()
	run.may_meet_chief = false
	for i in 300:
		run.step(InputFrame.create(Vector2i(1, 0)))
	_check(run.entrance == null and run.chief == null, "the scene waits while a card is left to show")
	run.may_meet_chief = true
	run.step(InputFrame.new())
	run.step(InputFrame.new())
	_check(run.entrance != null, "and starts after it")
	run.arena.queue_free()


func _the_vial_ends_the_level() -> void:
	# Untouched, mashed, skipped, and with the Chief falling at either end of the screen.
	for how: String in ["waits", "mashes", "skips", "left", "right"]:
		var run := _first_level()
		run.skip_to_chief()
		run.state = StreetRun.State.FIGHTING
		run._lock_in(run.level.length() - StreetRun.VIEW / 2.0)
		run._add_chief(run.view_left() + (20.0 if how == "left" else 300.0 if how == "right" else 150.0))
		run.arena.hero.position.x = run.view_left() + 160.0
		run.chief.health = 1
		run.step(InputFrame.new())
		_check(run.ending == null, "no scene while he stands (%s)" % how)
		run.arena.zombies.erase(run.chief)
		run.chief.free()
		var ticks := 0
		var beats: Array[String] = []
		run.ending_started.connect(func(ending: VialScene) -> void: ending.beat_started.connect(beats.append))
		var none: Array[String] = []
		var jump: Array[String] = ["jump"]
		while run.state != StreetRun.State.WON and ticks < 3000:
			ticks += 1
			var mashed: Array[String] = []
			if how == "mashes" and ticks % 3 == 0:
				mashed.assign(InputFrame.BUTTONS)
			run.step(InputFrame.create(Vector2i.ZERO, mashed, jump if how == "skips" and ticks > 5 else none))
		_check(run.state == StreetRun.State.WON and run.ending == null, "the level ends after the scene (%s)" % how)
		if how == "skips":
			_check(ticks <= SkipHold.HOLD_TICKS + 10, "holding jump skips it, %d ticks" % ticks)
		else:
			_check(beats.size() == VialScene.BEATS.size(), "he sees all of it (%s), got %s" % [how, beats])
		if how == "waits":
			_check(absi(ticks - VialScene.total_ticks()) <= 3, "it takes as long as planned, %d" % ticks)
		var at := run.arena.hero.position.x - run.view_left()
		_check(at > 40.0 and at < StreetRun.VIEW - 40.0 and run.arena.hero.is_at_rest(), "he stands well in view at the end (%s), at %.0f" % [how, at])
		run.arena.queue_free()


func _the_entrance_can_be_skipped() -> void:
	var run := _before_the_chief()
	var none: Array[String] = []
	var jump: Array[String] = ["jump"]
	for i in SkipHold.HOLD_TICKS * 2:
		run.step(InputFrame.create(Vector2i.ZERO, none, jump))
	_check(run.state == StreetRun.State.ENTRANCE, "a button held since before the scene doesn't skip it")
	run.step(InputFrame.new())
	for i in SkipHold.HOLD_TICKS + 1:
		run.step(InputFrame.create(Vector2i.ZERO, none, jump))
	_check(run.state == StreetRun.State.FIGHTING and run.chief != null, "holding jump skips it")
	run.arena.queue_free()


func _the_next_try_plays_the_scene_too() -> void:
	var lost := _first_level()
	lost.wave_index = lost.level.retry_wave - 1
	for special in ["shove", "spin_sweep", "flying_kick"]:
		lost.arena.hero.skills.learn(special)
	lost._put_hero(lost.level.last_block() + 1.0)
	lost.step(InputFrame.new())
	lost.skip_to_chief()
	lost.has_met_chief = true
	lost._meet_chief()
	lost.arena.hero.lose_health(1000)
	lost.step(InputFrame.new())
	_check(lost.can_retry(), "after the Chief he can try again")
	var again := _first_level()
	again.retry(lost)
	_check(again.wave_index == 3, "another try starts at wave 4, got %d" % (again.wave_index + 1))
	_check(again.arena.hero.skills.specials.size() == 3, "he still knows what waves 1 to 3 taught him, got %s" % [again.arena.hero.skills.specials])
	again.skip_to_chief()
	for i in 300:
		if again.entrance:
			break
		again.step(InputFrame.create(Vector2i(1, 0)))
	_check(again.entrance != null and again.chief == null, "the scene plays again on the next try")
	again.arena.queue_free()
	lost.arena.queue_free()


func _the_intro_plays_and_can_be_skipped() -> void:
	for skips: bool in [false, true]:
		var intro := Intro.new()
		var ends := [0]
		intro.finished.connect(func() -> void: ends[0] += 1)
		intro._ready()
		var ticks := 0
		var none: Array[String] = []
		var jump: Array[String] = ["jump"]
		while ends[0] == 0 and ticks < 5000:
			ticks += 1
			intro.step(InputFrame.create(Vector2i.ZERO, none, jump if skips and ticks > 5 else none))
		intro.step(InputFrame.new())
		_check(ends[0] == 1, "the intro ends once")
		_check(ticks <= 5 + SkipHold.HOLD_TICKS if skips else ticks == Intro.total_ticks(), "at the right time (skipped %s), %d" % [skips, ticks])
		intro.free()


func _the_pause_stops_everything() -> void:
	var street: Node2D = load("res://scenes/street.tscn").instantiate()
	street._ready()
	street._knows_basics = true
	street._start_run()
	street._physics_process(0.0)
	_check(street.run.ticks == 1, "the level starts without the move list")
	street.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(street._pause.visible, "leaving the window pauses")
	for i in 30:
		street._physics_process(0.0)
	_check(street.run.ticks == 1, "the fight waits while it is paused")
	street._pause.visible = false
	street._physics_process(0.0)
	_check(street.run.ticks == 2, "and goes on afterward")
	street._ended_for = 1
	street._open_pause()
	_check(not street._pause.visible, "the end screen can't be paused")
	street._ended_for = 0
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(160, 106)
	street._open_pause()
	street._pause.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	street._pause.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	street._pause._input(click)
	_check(street._pause.tick() < 0, "the click that comes back to the window picks nothing")
	for i in PauseScreen.CLICK_DELAY:
		street._pause.tick()
	street._pause._input(click)
	_check(street._pause.tick() == PauseScreen.Choice.RESTART, "a later click does")
	street.run.arena.free()
	street.free()


func _lessons_wait_for_a_quiet_moment() -> void:
	var street: Node2D = load("res://scenes/street.tscn").instantiate()
	street._ready()
	street._physics_process(0.0)
	_check(street._lesson.visible and street._lesson._what == LessonScreen.BASICS, "the level opens with what he already knows")
	street._lesson.visible = false
	street._physics_process(0.0)
	var zombie: Zombie = street.run.arena.add_zombie(300.0)
	street.run.arena.hero.has_axe = true
	street._physics_process(0.0)
	street._physics_process(0.0)
	_check(not street._lesson.visible and street._lessons == [Skills.AXE], "a weapon's card waits while zombies are around")
	street.run.arena.zombies.erase(zombie)
	zombie.free()
	street._physics_process(0.0)
	_check(street._lesson.visible and street._lesson._what == Skills.AXE, "and comes once it is quiet")
	street.run.arena.free()
	street.free()


func _choices_go_around() -> void:
	var list := ChoiceList.new(["a", "b", "c"], Vector2(640, 300))
	list.move(-1)
	_check(list.chosen == 2, "up from the first choice goes to the last")
	list.move(1)
	_check(list.chosen == 0, "and down from the last to the first")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(640, 300 + ChoiceList.ROW) / 4.0
	_check(list.mouse(click) == 1, "a click picks the choice under the mouse")
