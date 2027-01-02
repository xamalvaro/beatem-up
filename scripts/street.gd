extends Node2D
## The game screen: draws a StreetRun, follows the hero, and starts it over.

## Back to the start screen.
signal quit
## On to the next level, with what he carries and his points.
signal went_on(gear: Gear, points: int)

const GROUND_Y := 142.0
## A little behind the fighters.
const HYDRANT_Y := 126.0
const CAMERA_SPEED := 0.12
const SHAKE_FADE := 0.82
const HURT_SHAKE := 3.0
const PARRY_SHAKE := 2.0
const GUN_SHAKE := 1.0
const RIFLE_SHAKE := 3.0
const BLAST_SHAKE := 9.0
const KILL_SHAKE := 4.0
const CHOP_SHAKE := 5.0
const ROAR_SHAKE := 7.0
const RUMBLE_SHAKE := 1.6
## Mashing at the end of a fight must not skip the end screen.
const RESTART_DELAY := 70
## How long the dark after a door takes to clear.
const FADE_TICKS := 18
## For testing: L starts a run at a slot machine with this much to spend.
const TEST_POINTS := 5000

var run: StreetRun
## Makes the level for every new run.
var make_level := Level.first
## What he brings from the level before, on every new run of this one.
var start_gear: Gear
var start_points := 0
## For testing: the first run starts right before the boss.
var starts_at_boss := false
## For testing: the first run starts at the gate to the ring, with every wave beaten.
var starts_at_gate := false
## For testing: the first run starts in a room with the coach.
var starts_at_coach := false
var coach_scene := CoachScene.Kind.TEN_COUNT
var _camera := Camera2D.new()
var _backdrop: StreetBackdrop
var _room_backdrop := RoomBackdrop.new()
var _open_doors: OpenDoors
var _hydrant: Hydrant
var _gate: GateView
var _chart := ChartScreen.new()
var _room_prompt: RoomPrompt
var _dark := ColorRect.new()
var _hud: CombatHud
var _move_list := MoveListScreen.new()
var _bag := BagScreen.new()
var _slot_screen := SlotScreen.new()
var _weapon_bar: WeaponBar
var _bandage_meter: BandageMeter
var _kill_prompt: KillPrompt
var _sparks: HitSparks
var _blood: Blood
var _finisher_effects: FinisherEffects
var _sparda_effects: SpardaEffects
var _coach_effects: CoachEffects
var _coach: CoachView
var _struggle: StrugglePrompt
var _parry_meter: ParryMeter
var _gun_effects: GunEffects
var _sword_scene: SwordSceneView
var _broken_screen := BrokenScreen.new()
## Which scene P shows next. For testing: one room in a hundred has the trader.
var _next_trader := SwordScene.Kind.AMULET
var _shake := 0.0
var _ended_for := 0
var _button_pressed := false
var _restart := RestartButton.new()
var _pause := PauseScreen.new()
var _pause_button := PauseButton.new()
## Opens the move list on top of the pause menu, which comes back afterward.
var _was_paused := false
var _lesson := LessonScreen.new()
## What he learned and hasn't been shown yet.
var _lessons: Array[String] = []
var _knows_basics := false
var _speech := SpeechBox.new()
var _entrance: ChiefEntranceView
var _rival_entrance: RivalEntranceView
var _ending: VialSceneView
var _thought: GateThoughtView
var _phone: PhoneCallView


func _ready() -> void:
	# Read each key the moment it changes instead of once per drawn frame.
	Input.use_accumulated_input = false
	_backdrop = GymBackdrop.new() if make_level.call().is_gym else StreetBackdrop.new()
	add_child(_backdrop)
	add_child(_room_backdrop)
	var dark_layer := CanvasLayer.new()
	dark_layer.add_child(_dark)
	add_child(dark_layer)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.color = Color.BLACK
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(_camera)
	add_child(_move_list)
	_bag.visible = false
	add_child(_bag)
	_slot_screen.visible = false
	add_child(_slot_screen)
	add_child(_restart)
	_restart.restarted.connect(_on_restart_asked)
	add_child(_broken_screen)
	add_child(_speech)
	add_child(_lesson)
	add_child(_chart)
	add_child(_pause)
	add_child(_pause_button)
	_pause_button.pressed.connect(_open_pause)
	Input.joy_connection_changed.connect(_on_gamepad_changed)
	var level: Level = make_level.call()
	_move_list.visible = level.lessons.is_empty()
	_start_run()
	if starts_at_boss:
		run.skip_to_chief()
		_show_place()
	elif starts_at_coach:
		run.skip_to_coach(coach_scene)
	elif starts_at_gate:
		run.skip_to_gate()
		_show_place()


func _input(event: InputEvent) -> void:
	KeyIcons.notice(event)
	if (event is InputEventKey or event is InputEventJoypadButton) and event.is_pressed() and not event.is_echo():
		_button_pressed = true


## Nobody gets hurt while the player is in another window.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_open_pause()


func _on_gamepad_changed(_device: int, is_connected_now: bool) -> void:
	if not is_connected_now and KeyIcons.for_gamepad:
		_open_pause()


func _physics_process(_delta: float) -> void:
	var is_reading := _move_list.visible or _bag.visible or _pause.visible or _lesson.visible or _chart.visible
	var is_watching := run.is_in_scene()
	_restart.visible = not is_reading and not is_watching and not KeyIcons.for_gamepad
	_pause_button.visible = not is_reading and not is_watching
	_pause_button.tick()
	if _pause.visible:
		_restart.wait_for_release()
		_tick_pause()
		return
	if Input.is_action_just_pressed("test_trader"):
		_visit_trader()
		return
	if Input.is_action_just_pressed("test_slots"):
		_visit_slots()
		return
	if Input.is_action_just_pressed("test_chief"):
		_visit_chief()
		return
	# The fight waits while the player reads.
	if _move_list.visible:
		_restart.wait_for_release()
		_tick_move_list()
		return
	if _bag.visible:
		_restart.wait_for_release()
		_tick_bag()
		return
	if _lesson.visible:
		_restart.wait_for_release()
		_button_pressed = false
		_lesson.tick()
		return
	if _chart.visible:
		_restart.wait_for_release()
		_button_pressed = false
		_chart.tick()
		return
	# At the end of a run, pause counts as any button.
	if Input.is_action_just_pressed("pause") and _ended_for == 0:
		_open_pause()
		return
	if _shows_lesson():
		return
	var is_busy := is_watching or run.visit != null and run.visit.is_busy()
	if Input.is_action_just_pressed("open_bag") and _ended_for == 0 and not is_busy:
		_bag.open(run.arena.hero)
		return
	if Input.is_action_just_pressed("toggle_help") and _ended_for == 0 and not is_busy:
		_open_move_list()
		return
	if is_watching:
		_restart.wait_for_release()
	else:
		_restart.tick(Input.is_action_pressed("restart"))
	run.may_meet_chief = _lessons.is_empty()
	var frame := InputFrame.from_devices()
	run.step(frame)
	_hud.show_input(frame)
	_sparks.tick()
	_drip_blood()
	_blood.tick()
	_finisher_effects.tick()
	_sparda_effects.tick()
	_shake = maxf(_shake, _sparda_effects.floor_shake)
	_coach_effects.tick()
	_shake = maxf(_shake, _coach_effects.shake)
	_coach.tick()
	_shake = maxf(_shake, _coach.shake)
	_sword_scene.tick()
	_broken_screen.tick()
	_shake = maxf(_shake, _sword_scene.shake)
	_entrance.tick()
	_shake = maxf(_shake, _entrance.shake)
	_rival_entrance.tick()
	_shake = maxf(_shake, _rival_entrance.shake)
	if run.arena.spikes.any(func(wave: SpikeWave) -> bool: return wave.is_running()):
		_shake = maxf(_shake, RUMBLE_SHAKE)
	_ending.tick()
	if _phone:
		_phone.tick()
		_thought.tick()
	_speech.tick(run.skip_share())
	_hud.visible = not run.is_in_scene()
	_backdrop.modulate = _sparda_effects.light() * _coach_effects.light()
	_room_backdrop.modulate = _backdrop.modulate * _sword_scene.light
	_struggle.tick()
	_parry_meter.tick()
	_gun_effects.tick()
	_weapon_bar.tick()
	_bandage_meter.tick()
	_kill_prompt.tick()
	_room_prompt.tick()
	_room_backdrop.tick()
	_slot_screen.tick(run.visit.slots if run.visit else null)
	_dark.modulate.a = maxf(_dark.modulate.a - 1.0 / FADE_TICKS, 0.0)
	_hud.show_spare_bullets(run.arena.hero.bag_bullets)
	_hud.tick(run.arena.combo_hits > 0)
	_camera.position.x = lerpf(_camera.position.x, run.view_left(), CAMERA_SPEED)
	_backdrop.tick(_camera.position.x)
	_hydrant.tick()
	if _gate:
		_gate.tick()
		_shake = maxf(_shake, _gate.shake)
	_shake *= SHAKE_FADE
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	_move_closer()
	if run.state in [StreetRun.State.WON, StreetRun.State.LOST]:
		_ended_for += 1
		if _ended_for > RESTART_DELAY and _button_pressed:
			if run.state == StreetRun.State.WON:
				if run.level.leads_on:
					went_on.emit(Gear.of(run.arena.hero), run.pot.points)
				else:
					quit.emit()
				return
			_try_again()
	_button_pressed = false


## Zooms in on a heavy hit of the sword, and on the scene it comes from. The camera is held by its top left
## corner, so it also moves to keep that spot where it is on the screen.
func _move_closer() -> void:
	if _ending.closeness > 0.0:
		_zoom(1.0 + _ending.closeness, _ending.close_to())
		return
	if _entrance.closeness > 0.0:
		_zoom(1.0 + _entrance.closeness, _entrance.close_to())
		return
	if _rival_entrance.closeness > 0.0:
		_zoom(1.0 + _rival_entrance.closeness, _rival_entrance.close_to())
		return
	if _coach.closeness > 0.0:
		_zoom(1.0 + _coach.closeness, _coach.close_to())
		return
	if _coach_effects.closeness > 0.005:
		_zoom(1.0 + _coach_effects.closeness, _coach_effects.close_to)
		return
	var in_scene := _sword_scene.closeness > 0.0
	var zoom := 1.0 + (_sword_scene.closeness if in_scene else _sparda_effects.closeness)
	_zoom(zoom, _sword_scene.close_to() if in_scene else _sparda_effects.close_to)


func _zoom(zoom: float, at: Vector2) -> void:
	var spot := at + Vector2(-_camera.position.x, GROUND_Y)
	_camera.zoom = Vector2(zoom, zoom)
	_camera.offset += spot * (1.0 - 1.0 / zoom)


func _tick_move_list() -> void:
	_button_pressed = false
	if _move_list.read_buttons():
		_move_list.visible = false
		if _was_paused:
			_open_pause()
	_was_paused = _was_paused and _move_list.visible


func _open_move_list() -> void:
	var hero := run.arena.hero
	_move_list.open(MoveListScreen.secret_page_of(hero), hero.skills, run.level)


func _open_pause() -> void:
	if run == null or _ended_for > 0 or _move_list.visible or _bag.visible or _lesson.visible or _chart.visible or _pause.visible:
		return
	if _fakes_the_end():
		return
	_pause.open()


func _tick_pause() -> void:
	_button_pressed = false
	var picked := _pause.tick()
	if picked < 0:
		return
	_pause.visible = false
	# The button that picked it must not also make him jump or punch.
	run.arena.hero.history.forget_presses()
	match picked:
		PauseScreen.Choice.MOVES:
			_was_paused = true
			_open_move_list()
		PauseScreen.Choice.RESTART:
			_start_run()
		PauseScreen.Choice.QUIT:
			quit.emit()


## Shows what he learned as soon as nothing is after him.
func _shows_lesson() -> bool:
	if _lessons.is_empty() or run.state not in [StreetRun.State.WALKING, StreetRun.State.INSIDE]:
		return false
	if not run.arena.is_quiet() or not run.arena.hero.is_at_rest() or run.visit and run.visit.scene:
		return false
	_lesson.open(_lessons.pop_front())
	return true


func _tick_bag() -> void:
	_button_pressed = false
	_bag.move_choice(Vector2i(
		int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left")),
		int(Input.is_action_just_pressed("crouch")) - int(Input.is_action_just_pressed("look_up"))))
	if Input.is_action_just_pressed("attack_a") and _bag.use():
		return
	if Input.is_action_just_pressed("attack_b"):
		_bag.drop()
	_bag.tick()
	if Input.is_action_just_pressed("open_bag") or Input.is_action_just_pressed("pause"):
		_bag.visible = false


## After losing to the Chief he goes on from a later wave. Holding restart
## always goes back to the start of the street.
func _try_again() -> void:
	var lost := run if run.can_retry() else null
	_start_run(lost == null)
	if lost:
		run.retry(lost)
		_hud.show_gloves(run.arena.hero.glove_uses)
		_show_place()


## `brings_gear` is off when he goes on from a later wave, with the gear he had there.
func _start_run(brings_gear := true) -> void:
	_restart.wait_for_release()
	if run:
		run.arena.queue_free()
		_entrance.queue_free()
		_rival_entrance.queue_free()
		_ending.queue_free()
		_open_doors.queue_free()
		_hydrant.queue_free()
		if _gate:
			_gate.queue_free()
		if _phone:
			_phone.queue_free()
		_hud.queue_free()
	_ended_for = 0
	run = StreetRun.new(randi(), make_level.call())
	_backdrop.blocks = run.level.blocks
	_speech.close()
	_lessons.clear()
	_entrance = ChiefEntranceView.new(run, _speech)
	_entrance.position.y = GROUND_Y
	add_child(_entrance)
	_rival_entrance = RivalEntranceView.new(run, _speech)
	_rival_entrance.position.y = GROUND_Y
	add_child(_rival_entrance)
	if not _knows_basics and not run.level.is_gym and not run.level.lessons.is_empty():
		_lessons.append(LessonScreen.BASICS)
		_knows_basics = true
	run.lesson_learned.connect(_lessons.append)
	run.weapon_found.connect(_on_weapon_found)
	_open_doors = OpenDoors.new(run.rooms)
	_backdrop.add_child(_open_doors)
	_hydrant = Hydrant.new()
	_hydrant.position = Vector2(run.level.hydrant_at(), HYDRANT_Y)
	_hydrant.visible = not run.level.is_gym
	_backdrop.add_child(_hydrant)
	_gate = null
	_phone = null
	if run.level.is_gym:
		_phone = PhoneCallView.new(run)
		_phone.position.y = GROUND_Y
		_backdrop.add_child(_phone)
	if run.gate:
		_gate = GateView.new(run.gate)
		_gate.position.y = GROUND_Y
		_backdrop.add_child(_gate)
		run.gate.slipped.connect(_on_plates_slipped)
		run.gate.found_half.connect(func(hook: GatePuzzle.Hook) -> void: _chart.open(run.gate, hook))
		run.gate.solved.connect(_on_gate_solved)
	_hud = CombatHud.new()
	_hud.show_pot(run.pot)
	add_child(_hud)
	var arena := run.arena
	arena.position.y = GROUND_Y
	add_child(arena)
	_ending = VialSceneView.new(run, _speech)
	_ending.position.y = GROUND_Y
	add_child(_ending)
	_blood = Blood.new()
	_blood.z_index = 1
	arena.add_child(_blood)
	_finisher_effects = FinisherEffects.new(arena)
	arena.add_child(_finisher_effects)
	_sparda_effects = SpardaEffects.new(arena)
	arena.add_child(_sparda_effects)
	_coach_effects = CoachEffects.new(arena)
	arena.add_child(_coach_effects)
	_coach = CoachView.new(run)
	arena.add_child(_coach)
	# Behind everyone who fights.
	arena.move_child(_coach, 0)
	_sword_scene = SwordSceneView.new(run)
	arena.add_child(_sword_scene)
	_room_backdrop.material = _sword_scene.gray
	_broken_screen.clear()
	_sparks = HitSparks.new()
	arena.add_child(_sparks)
	_struggle = StrugglePrompt.new(arena.hero)
	arena.add_child(_struggle)
	_parry_meter = ParryMeter.new(arena.hero)
	arena.add_child(_parry_meter)
	_gun_effects = GunEffects.new()
	arena.add_child(_gun_effects)
	_weapon_bar = WeaponBar.new(arena.hero)
	_weapon_bar.position = Vector2(8, 158)
	_hud.add_child(_weapon_bar)
	_bandage_meter = BandageMeter.new(arena.hero)
	arena.add_child(_bandage_meter)
	_kill_prompt = KillPrompt.new(arena)
	arena.add_child(_kill_prompt)
	_room_prompt = RoomPrompt.new(run, GROUND_Y)
	arena.add_child(_room_prompt)
	if run.gate:
		arena.add_child(PlateView.new(run.gate, arena.hero))
		_thought = GateThoughtView.new(run)
		arena.add_child(_thought)
	arena.next_kill = randi() % SpecialKill.ALL.size()
	arena.special_kill_landed.connect(_on_special_kill_landed)
	arena.hero.bandage_earned.connect(_hud.show_big.bind("+1 BANDAGE"))
	arena.bullet_flew.connect(_gun_effects.shot)
	arena.zombie_washed.connect(_gun_effects.splash)
	arena.exploded.connect(_on_exploded)
	arena.hero.shot_fired.connect(func(gun: Gun, _from: Vector2, _way: Vector2) -> void: _shake = maxf(_shake, RIFLE_SHAKE if gun.pierces or gun.is_bazooka else GUN_SHAKE))
	arena.hero.bullets_changed.connect(_hud.show_bullets)
	arena.hero.axe_stowed.connect(_hud.show_axe.bind(0))
	run.secret_found.connect(func() -> void: _hud.show_big("SECRET BAZOOKA!"))
	arena.hit_landed.connect(_on_hit_landed)
	arena.hero_hurt.connect(_on_hero_hurt)
	arena.hit_shrugged_off.connect(_on_hit_shrugged_off)
	arena.hit_bounced_off.connect(_on_hit_bounced_off)
	arena.hit_blocked.connect(_on_hit_blocked)
	run.chief_arrived.connect(_on_chief_arrived)
	run.rival_arrived.connect(_on_rival_arrived)
	arena.hero.parried.connect(_on_parried)
	arena.hero.slipped.connect(_on_hero_slipped)
	arena.hit_edge.connect(_on_hit_edge)
	arena.zombie_cut.connect(_on_zombie_cut)
	arena.axe_stuck.connect(func(at: Vector2) -> void: _blood.spray(at, arena.hero.facing, 26, 2.6))
	arena.hero.axe_kicked_free.connect(func() -> void: _blood.spray(_wound(), arena.hero.facing, 34, 3.2))
	arena.hero.axe_worn.connect(_hud.show_axe)
	arena.hero.ko_changed.connect(_hud.show_ko)
	arena.hero.shook_off.connect(func(at: Vector2) -> void: _sparks.ring(at))
	arena.hero.gloves_worn.connect(_hud.show_gloves)
	arena.hero.gloves_torn.connect(_hud.show_gloves_tore)
	arena.hero.axe_broke.connect(_on_axe_broke)
	arena.hero.axe_thrown.connect(_hud.show_axe.bind(0))
	arena.combo_changed.connect(_hud.show_combo)
	arena.hero.move_started.connect(_hud.show_move)
	arena.hero.health_changed.connect(_hud.show_health)
	run.went_inside.connect(_on_went_inside)
	run.went_outside.connect(_show_place)
	run.wave_started.connect(_on_wave_started)
	run.wave_cleared.connect(_on_wave_cleared)
	run.ended.connect(_on_ended)
	if start_gear and brings_gear:
		start_gear.give_to(run.arena.hero)
		run.pot.points = start_points
	_hud.show_gloves(run.arena.hero.glove_uses)
	_show_place()
	_dark.modulate.a = 0.0


## Cuts to the room he is in, or to the street, out of the dark.
func _show_place() -> void:
	_room_backdrop.show_room(run.visit.room if run.visit else null)
	_entrance.visible = run.visit == null
	_backdrop.visible = run.visit == null
	_dark.modulate.a = 1.0
	_camera.position.x = run.view_left()
	_camera.reset_physics_interpolation()
	_backdrop.jump_to(_camera.position.x)


func _on_went_inside(visit: RoomVisit) -> void:
	visit.searched.connect(func(piece: Room.Piece) -> void:
		_room_prompt.tell(visit.room, piece)
		_room_backdrop.queue_redraw())
	_sword_scene.forget()
	visit.scene_started.connect(_on_scene_started)
	visit.coaching_started.connect(_coach.play)
	visit.prize_dropped.connect(_room_prompt.tell_prize)
	visit.paid_back.connect(_room_prompt.tell_paid_back)
	visit.ambushed.connect(func() -> void: _hud.show_banner("AMBUSH!", false))
	_show_place()


## Where the axe head is in the zombie it is stuck in.
func _wound() -> Vector2:
	var hero := run.arena.hero
	return hero.position + Vector2(Arena.STUCK_AT.x * hero.facing, Arena.STUCK_AT.y)


## A stuck axe keeps smearing. A dripping axe warns that the next hit sticks.
func _drip_blood() -> void:
	var hero := run.arena.hero
	var now := Engine.get_physics_frames()
	if hero.state == Hero.State.STUCK and now % 4 == 0:
		_blood.spray(_wound(), -hero.facing, 2, 1.2)
	elif hero.axe_is_bloody() and now % 9 == 0:
		_blood.spray(hero.position + Vector2(8 * hero.facing, -13), hero.facing, 1, 0.3)


func _on_wave_started(number: int) -> void:
	_hud.show_banner("WAVE %d OF %d" % [number, run.waves.size()], false)


func _on_plates_slipped(_hook: GatePuzzle.Hook) -> void:
	_hud.show_banner("WRONG PLATES!", false)


func _on_gate_solved() -> void:
	_hud.show_big("THE GATE OPENS!")


func _on_wave_cleared(_number: int) -> void:
	_hud.show_banner("GO  >>", true)


## He can use it at once. The card with the buttons waits until the fight is over.
func _on_weapon_found(kind: String) -> void:
	if run.level.lessons.is_empty():
		return
	_lessons.append(kind)
	_hud.show_big("AXE COMBOS!" if kind == Skills.AXE else "GUN COMBOS!")


func _on_chief_arrived(chief: Chief) -> void:
	_speech.close()
	_hud.show_banner("THE CHIEF", false)
	_hud.show_boss(chief)
	chief.struck_ground.connect(func(at: Vector2) -> void:
		_shake = maxf(_shake, CHOP_SHAKE)
		_sparks.burst(at, true))
	chief.caught_fire.connect(func() -> void: _shake = ROAR_SHAKE)
	chief.took_hose.connect(func() -> void:
		_hydrant.lose_hose()
		_shake = ROAR_SHAKE)
	chief.fell_to_his_knees.connect(func() -> void: _shake = ROAR_SHAKE)


func _on_rival_arrived(rival: Rival) -> void:
	_speech.close()
	_hud.show_banner("DANIEL", false)
	_hud.show_rival(rival)
	rival.slipped.connect(func(_at: Vector2) -> void: _hud.show_slipped())
	rival.swatted.connect(func(at: Vector2) -> void:
		_sparks.ring(at)
		_shake = maxf(_shake, PARRY_SHAKE)
		_hud.show_swatted())
	rival.quake_warned.connect(_hud.show_spikes)
	rival.struck_ground.connect(func(at: Vector2, direction: int) -> void:
		_sparks.burst(at + Vector2(Rival.FIST_AT * direction, -3), true)
		_shake = BLAST_SHAKE)
	rival.went_down.connect(func() -> void: _shake = ROAR_SHAKE)


func _on_hit_blocked(at: Vector2) -> void:
	_sparks.burst(at, false)
	_hud.show_blocked()


func _on_hit_bounced_off(at: Vector2) -> void:
	_sparks.burst(at, false)
	if run.rival:
		_hud.show_not_open()
	else:
		_hud.show_bounced_off()


func _on_restart_asked() -> void:
	# He isn't really dead, so there is nothing to restart.
	if not _fakes_the_end():
		_start_run()


func _fakes_the_end() -> bool:
	return run.visit != null and run.visit.scene != null and run.visit.scene.fakes_the_end()


func _visit_trader() -> void:
	_close_menus()
	_start_run()
	run.skip_to_trader(_next_trader)
	_next_trader = SwordScene.Kind.DELIVERY if _next_trader == SwordScene.Kind.AMULET else SwordScene.Kind.AMULET


func _visit_slots() -> void:
	_close_menus()
	_start_run()
	_lessons.clear()
	run.skip_to_slots(TEST_POINTS)


func _visit_chief() -> void:
	_close_menus()
	_start_run()
	_lessons.clear()
	run.skip_to_chief()
	_show_place()


func _close_menus() -> void:
	_was_paused = false
	_move_list.visible = false
	_bag.visible = false
	_lesson.visible = false
	_chart.visible = false


func _on_scene_started(scene: SwordScene) -> void:
	_sword_scene.play(scene)
	scene.beat_started.connect(_on_scene_beat)


## The delivery kills him, or so the screen says.
func _on_scene_beat(beat: String) -> void:
	match beat:
		"lightning":
			_hud.show_big("SPARDA'S SWORD")
		"stab":
			_hud.show_health(0)
		"dead":
			_on_ended(false)
		"crack":
			_broken_screen.crack()
		"shatter":
			_hud.hide_end()
			_hud.show_health(run.arena.hero.health)
			_hud.show_big("SPARDA'S SWORD")
			_broken_screen.shatter()


func _on_ended(won: bool) -> void:
	var seconds := run.ticks / 60
	var next := "Press any button to try again"
	if won:
		next = "Press any button for level 2" if run.level.leads_on else "Press any button for the start screen"
	elif run.can_retry():
		next = "Press any button to try again from wave %d" % run.level.retry_wave
	_hud.show_end(
		run.level.title + " CLEAR" if won else "KNOCKED OUT",
		"Time %d:%02d     Best combo %d     Points %s" % [seconds / 60, seconds % 60, run.best_combo, PotMeter.with_commas(run.pot.points)],
		next)


func _on_hit_landed(at: Vector2, hit: Hit) -> void:
	_shake = maxf(_shake, hit.shake)
	_sparks.burst(at, hit.shake > 0.0)


func _on_zombie_cut(at: Vector2) -> void:
	for side: int in [-1, 1]:
		_blood.spray(at, side, 40, 3.4)


func _on_hit_shrugged_off(at: Vector2) -> void:
	_sparks.burst(at, false)
	_hud.show_shrugged_off(run.arena.hero.is_too_loose())


func _on_special_kill_landed(at: Vector2) -> void:
	_shake = maxf(_shake, KILL_SHAKE)
	_sparks.burst(at, true)
	_blood.spray(at, run.arena.hero.facing, 30, 2.8)


func _on_parried(at: Vector2) -> void:
	_sparks.ring(at)
	_shake = maxf(_shake, PARRY_SHAKE)
	_hud.show_big("PARRY!")


func _on_hit_edge(at: Vector2) -> void:
	_sparks.ring(at)
	_shake = maxf(_shake, KILL_SHAKE)


func _on_hero_slipped(at: Vector2) -> void:
	_sparks.ring(at)
	_hud.show_big("SLIPPED!")


func _on_exploded(at: Vector2) -> void:
	_gun_effects.blast(at)
	_shake = BLAST_SHAKE


func _on_axe_broke() -> void:
	var hero := run.arena.hero
	_sparks.shatter(hero.position + Vector2(14 * hero.facing, -20))
	_hud.show_axe_broke()


func _on_hero_hurt(at: Vector2) -> void:
	_shake = maxf(_shake, HURT_SHAKE)
	_sparks.burst(at, true)
