class_name RoomVisit
extends RefCounted
## What happens while he is inside a room: searching, and the ambush.

signal searched(piece: Room.Piece)
signal ambushed
signal scene_started(scene: SwordScene)
signal coaching_started(coaching: CoachScene)
signal slots_opened(slots: SlotMachine)
signal prize_dropped(prize: SlotMachine.Prize, at: float)
## He wears everything it could give, so he gets his points back.
signal paid_back(at: float)

## How long he holds pick up to look into something.
const SEARCH_TICKS := 60
const REACH := 14.0
const SLOTS_REACH := 11.0
## Prizes land this far to the left of the machine.
const PRIZE_AT := 26.0
## The machine gives this many boxes of bullets.
const PRIZE_BOXES := 2
## Walking this far in also sets off an ambush.
const TRAP_AT := 170.0
const AMBUSH: Array[int] = [20, -60]

var room: Room
## The piece he can search from where he stands.
var piece: Room.Piece
var progress := 0
var _arena: Arena
## The trade, while it plays.
var scene: SwordScene
## The talk with the coach, while it plays.
var coaching: CoachScene
## The slot machine, while he plays.
var slots: SlotMachine
var _pot: ComboPot
var _luck: RandomNumberGenerator
var _slots_ticks := 0
var _let_go_of_up := true
var _ambush_tick := 0
var _arrived := 0


func _init(p_room: Room, arena: Arena, pot: ComboPot, luck: RandomNumberGenerator) -> void:
	room = p_room
	_arena = arena
	_pot = pot
	_luck = luck


## Call before the arena moves. Returns the input the fight gets: he kneels
## while he searches. A tap of the button still takes a weapon that lies there.
func step(frame: InputFrame) -> InputFrame:
	if scene:
		if scene.tick():
			scene = null
		return InputFrame.new()
	if coaching:
		if coaching.step(frame):
			coaching = null
		return InputFrame.new()
	_let_go_of_up = _let_go_of_up or frame.direction.y >= 0
	if slots:
		if not slots.tick(frame):
			_leave_slots()
		return InputFrame.new()
	if _opens_slots(frame):
		slots = SlotMachine.new(_pot, _luck)
		slots_opened.emit(slots)
		return InputFrame.new()
	if can_trade() and "pickup" in frame.pressed:
		_start_trade()
		return InputFrame.new()
	if can_meet_coach() and "pickup" in frame.pressed:
		_start_coaching()
		return InputFrame.new()
	piece = _piece_in_reach()
	if room.has_ambush:
		_run_ambush()
	if piece == null or frame.direction != Vector2i.ZERO or "pickup" not in frame.held:
		progress = 0
		return frame
	progress += 1
	if progress >= SEARCH_TICKS:
		_open(piece)
	var kneeling := InputFrame.create(Vector2i.ZERO, frame.pressed, frame.held)
	kneeling.is_kneeling = true
	return kneeling


## True when nothing is after him, so he can search or leave.
func is_calm() -> bool:
	return _arena.is_quiet() and (_ambush_tick == 0 or _arrived == AMBUSH.size())


## Once he has the sword, the trader is gone from every room.
func trader_is_here() -> bool:
	return room.has_trader and scene == null and not _arena.hero.is_transformed()


func can_trade() -> bool:
	var hero := _arena.hero
	var x := hero.position.x - room.left
	return trader_is_here() and hero.is_at_rest() and is_calm() \
			and x >= SwordScene.HERO_AT - SwordScene.REACH and x <= SwordScene.TRADER_AT + SwordScene.REACH


## Dante has no use for gloves.
func can_meet_coach() -> bool:
	var hero := _arena.hero
	return room.has_coach and coaching == null and not hero.is_transformed() and hero.is_at_rest() and is_calm() \
			and absf(hero.position.x - coach_x()) <= CoachScene.REACH


func coach_x() -> float:
	return room.left + Room.COACH_AT[room.id]


func _start_coaching() -> void:
	piece = null
	progress = 0
	coaching = CoachScene.new(room.coach_scene, _arena.hero, coach_x())
	coaching_started.emit(coaching)


## True while he trades or plays, so nothing else may open.
func is_busy() -> bool:
	return scene != null or slots != null or coaching != null


## None of the prizes are for Dante or the boxer.
func can_play() -> bool:
	var hero := _arena.hero
	return room.has_slots and not is_busy() and not hero.is_transformed() and hero.is_at_rest() and is_calm() \
			and absf(hero.position.x - slots_x()) <= SLOTS_REACH


func slots_x() -> float:
	return room.left + room.slots_at()


## He holds up, as at a door.
func _opens_slots(frame: InputFrame) -> bool:
	var wants := _let_go_of_up and frame.direction == Vector2i.UP and can_play()
	_slots_ticks = _slots_ticks + 1 if wants else 0
	if _slots_ticks < StreetRun.DOOR_TICKS:
		return false
	_slots_ticks = 0
	_let_go_of_up = false
	return true


func _leave_slots() -> void:
	var prize := slots.prize
	slots = null
	if prize == SlotMachine.Prize.NOTHING:
		return
	var x := slots_x() - PRIZE_AT
	match prize:
		SlotMachine.Prize.BULLETS:
			for i in PRIZE_BOXES:
				_arena.add_bullets(x - i * 10.0)
		SlotMachine.Prize.HANDGUN:
			_arena.add_gun(Gun.handgun(), x)
		SlotMachine.Prize.AXE:
			_arena.add_axe(x)
		SlotMachine.Prize.RIFLE:
			_arena.add_gun(Gun.rifle(), x)
		SlotMachine.Prize.RAY:
			_arena.add_gun(Gun.ray(), x)
		SlotMachine.Prize.JACKET:
			var missing := [Hero.JACKET, Hero.PANTS].filter(func(id: String) -> bool: return id not in _arena.hero.armor)
			if missing.is_empty():
				_pot.points += SlotMachine.COST
				paid_back.emit(x)
				return
			_arena.add_armor(missing[0], x)
		SlotMachine.Prize.AMBUSH:
			_spring_ambush()
			return
	prize_dropped.emit(prize, x)


## Also when one already happened here. One that still waits comes now.
func _spring_ambush() -> void:
	room.has_ambush = true
	_ambush_tick = 1
	_arrived = 0
	ambushed.emit()


func _start_trade() -> void:
	piece = null
	progress = 0
	room.has_trader = false
	scene = SwordScene.new(room.trader_scene, _arena.hero, room.left)
	room.has_unpaid_demon = scene.kind == SwordScene.Kind.DELIVERY
	scene_started.emit(scene)


func _piece_in_reach() -> Room.Piece:
	var hero := _arena.hero
	if not hero.is_at_rest() or not is_calm() or can_trade() or can_meet_coach() or is_busy():
		return null
	var best: Room.Piece = null
	for candidate in room.pieces:
		var gap := _gap_to(candidate)
		if not candidate.is_searched and gap <= REACH and (best == null or gap < _gap_to(best)):
			best = candidate
	return best


func _gap_to(candidate: Room.Piece) -> float:
	return absf(room.left + candidate.center() - _arena.hero.position.x)


func _open(found: Room.Piece) -> void:
	progress = 0
	found.is_searched = true
	piece = null
	if room.owes_bandage:
		room.owes_bandage = false
		found.loot = Room.Loot.BANDAGE
	var x := room.left + found.center()
	match found.loot:
		Room.Loot.BULLETS:
			_arena.add_bullets(x)
		Room.Loot.AXE:
			_arena.add_axe(x)
		Room.Loot.HANDGUN:
			_arena.add_gun(Gun.handgun(), x)
		Room.Loot.GLOVES:
			_arena.add_armor(Hero.GLOVES, x)
		Room.Loot.BANDAGE:
			_arena.hero.earn_bandage()
	searched.emit(found)


## Two zombies come at him from both sides, once.
func _run_ambush() -> void:
	if _ambush_tick == 0:
		var is_deep := _arena.hero.position.x >= room.left + TRAP_AT
		if not is_deep and not room.pieces.any(func(opened: Room.Piece) -> bool: return opened.is_searched):
			return
		ambushed.emit()
	_ambush_tick += 1
	if _ambush_tick >= absi(AMBUSH[_arrived]):
		var from_right := AMBUSH[_arrived] > 0
		_arena.add_zombie(room.left + (StreetRun.VIEW + StreetRun.SPAWN_MARGIN if from_right else -StreetRun.SPAWN_MARGIN))
		_arrived += 1
		room.has_ambush = _arrived < AMBUSH.size()
