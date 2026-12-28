class_name RoomVisit
extends RefCounted
## What happens while he is inside a room: searching, and the ambush.

signal searched(piece: Room.Piece)
signal ambushed
signal scene_started(scene: SwordScene)

## How long he holds pick up to look into something.
const SEARCH_TICKS := 60
const REACH := 14.0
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
var _ambush_tick := 0
var _arrived := 0


func _init(p_room: Room, arena: Arena) -> void:
	room = p_room
	_arena = arena


## Call before the arena moves. Returns the input the fight gets: he kneels
## while he searches. A tap of the button still takes a weapon that lies there.
func step(frame: InputFrame) -> InputFrame:
	if scene:
		if scene.tick():
			scene = null
		return InputFrame.new()
	if can_trade() and "pickup" in frame.pressed:
		_start_trade()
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
	return room.has_trader and scene == null and not _arena.hero.has_sparda


func can_trade() -> bool:
	var hero := _arena.hero
	var x := hero.position.x - room.left
	return trader_is_here() and hero.is_at_rest() and is_calm() \
			and x >= SwordScene.HERO_AT - SwordScene.REACH and x <= SwordScene.TRADER_AT + SwordScene.REACH


func _start_trade() -> void:
	piece = null
	progress = 0
	room.has_trader = false
	scene = SwordScene.new(room.trader_scene, _arena.hero, room.left)
	room.has_unpaid_demon = scene.kind == SwordScene.Kind.DELIVERY
	scene_started.emit(scene)


func _piece_in_reach() -> Room.Piece:
	var hero := _arena.hero
	if not hero.is_at_rest() or not is_calm() or can_trade():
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
	var x := room.left + found.center()
	match found.loot:
		Room.Loot.BULLETS:
			_arena.add_bullets(x)
		Room.Loot.AXE:
			_arena.add_axe(x)
		Room.Loot.HANDGUN:
			_arena.add_gun(Gun.handgun(), x)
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
