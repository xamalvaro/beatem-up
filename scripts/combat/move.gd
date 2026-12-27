class_name Move
extends RefCounted
## One attack: its drawings, its hit, and what it can flow into.

var id := ""
var title := ""
var startup: Array[Cel] = []
var active: Array[Cel] = []
var recovery: Array[Cel] = []
var hit := Hit.new()
## Command ("a", "b", "down_a", "down_b") -> id of the next move in the chain.
var chains: Dictionary[String, String] = {}
var is_special := false
## A hit lets the player jump straight out of this move.
var jump_cancel := false
## Speed given to the hero when the move becomes active.
var leap := Vector2.ZERO
var is_air := false
## Where the carried axe sits during a move with free hands.
var axe_offset := Vector2.ZERO
## Lets go of the axe when the move becomes active.
var throws_axe := false
## Speed the hero bounces off with when an air move hits, x pointing backward.
var rebound := Vector2.ZERO


func startup_ticks() -> int:
	return Cel.length_of(startup)


func total_ticks() -> int:
	return startup_ticks() + Cel.length_of(active) + Cel.length_of(recovery)


func is_active_at(tick: int) -> bool:
	return tick >= startup_ticks() and tick < startup_ticks() + Cel.length_of(active)


func cel_at(tick: int) -> Cel:
	return Cel.at(startup + active + recovery, tick)
