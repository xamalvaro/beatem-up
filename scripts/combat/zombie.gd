class_name Zombie
extends Fighter
## A zombie that reacts to hits. It does not fight back yet: until the zombie
## step, it stands in as a training partner and heals once it recovers.

enum State { IDLE, STUNNED, AIRBORNE, DOWN, RISING }

const SHEET: Texture2D = preload("res://assets/Don's sprite animation/zombie1_1.png")
const MAX_HEALTH := 100
const DOWN_TICKS := 34
const RISE_TICKS := 16
const SLIDE_FRICTION := 0.16
## After this many hits in the air it can't be hit again until it gets up.
const MAX_AIR_HITS := 4

static var _idle: Array[Cel] = [Cel.new(SHEET, 0, 0, 24), Cel.new(SHEET, 0, 1, 24)]
static var _stunned: Array[Cel] = [Cel.new(SHEET, 5, 4, 8), Cel.new(SHEET, 5, 3, 60)]
static var _airborne: Array[Cel] = [Cel.new(SHEET, 5, 5)]
static var _down: Array[Cel] = [Cel.new(SHEET, 3, 4)]
static var _rising: Array[Cel] = [Cel.new(SHEET, 3, 3, 8), Cel.new(SHEET, 4, 2, 8)]

var state := State.IDLE
var health := MAX_HEALTH
## True while it slides from a shove and knocks others over.
var is_bowling := false
var bowled_over: Array[Zombie] = []
var _state_tick := 0
var _stun_left := 0
var _air_hits := 0


func can_be_hit() -> bool:
	if state == State.AIRBORNE:
		return _air_hits < MAX_AIR_HITS
	return state == State.IDLE or state == State.STUNNED


func is_reeling() -> bool:
	return state != State.IDLE and state != State.RISING


## `away` is 1 or -1, the side the hit pushes toward.
func take_hit(hit: Hit, damage: int, away: int) -> void:
	health = maxi(health - damage, 0)
	hitstop = hit.hitstop
	facing = -away
	is_bowling = hit.bowls
	bowled_over.clear()
	flash()
	var airborne := state == State.AIRBORNE
	if airborne or hit.launch != Vector2.ZERO:
		if airborne:
			_air_hits += 1
		var launch := hit.launch if hit.launch != Vector2.ZERO else Vector2(hit.push * 0.6, -2.6)
		velocity = Vector2(launch.x * away, launch.y)
		_enter(State.AIRBORNE)
	else:
		velocity = Vector2(hit.push * away, 0)
		_stun_left = hit.stun
		_enter(State.STUNNED)


func tick() -> void:
	if tick_hitstop():
		# Shaking in place sells the impact while time is frozen.
		_jitter = 1.0 if hitstop % 2 == 0 else -1.0
		queue_redraw()
		return
	_state_tick += 1
	var landed := move_body(SLIDE_FRICTION)
	match state:
		State.STUNNED:
			_stun_left -= 1
			if _stun_left <= 0:
				_recover()
		State.AIRBORNE:
			if landed:
				velocity.x = 0.0
				_enter(State.DOWN)
		State.DOWN:
			if _state_tick >= DOWN_TICKS:
				_enter(State.RISING)
		State.RISING:
			if _state_tick >= RISE_TICKS:
				_recover()
	_show()


func _recover() -> void:
	is_bowling = false
	health = MAX_HEALTH
	_air_hits = 0
	_enter(State.IDLE)


func _enter(new_state: State) -> void:
	state = new_state
	_state_tick = 0


func _show() -> void:
	match state:
		State.IDLE:
			show_cel(Cel.at(_idle, _state_tick, true))
		State.STUNNED:
			show_cel(Cel.at(_stunned, _state_tick))
		State.AIRBORNE:
			show_cel(Cel.at(_airborne, _state_tick))
		State.DOWN:
			show_cel(Cel.at(_down, _state_tick))
		State.RISING:
			show_cel(Cel.at(_rising, _state_tick))
