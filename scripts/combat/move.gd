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
## The stronger move this special becomes at the end of a chain, or "".
var finisher := ""
## The finisher to use instead while holding the axe, or "".
var axe_finisher := ""
## The same for Sparda's Sword.
var sword_finisher := ""
## For a finisher: the special it comes from.
var finishes := ""
## A hit lets the player jump straight out of this move.
var jump_cancel := false
## Only with empty hands or a gun on his hip, never with the axe or the sword.
var bare_hands := false
## Blows still hurt him, but nothing stops it until it has landed.
var is_armored := false
## From this tick up to that one, attacks go past him.
var dodges := Vector2i.ZERO
## Pressing the button again during this move throws that one. It hits harder
## if an attack went past him first.
var counter := ""
## Carries him this far from tick 3 on, through anyone in the way.
var glide := 0.0
var glide_ticks := 10
## Stops right behind the nearest zombie instead, and turns to it.
var gets_behind := false
## For a burst of punches: the active ticks on which each one lands.
var beats: Array[int] = []
## The last punch of the burst.
var last_hit: Hit
## Pressing the button repeats this many ticks of the burst, ending at loop_end.
var loop_ticks := 0
var loop_end := 0
## Speed given to the hero when the move becomes active.
var leap := Vector2.ZERO
var is_air := false
## A swing of the axe, which counts toward getting it stuck.
var swings_axe := false
## A hit with it brings the axe closer to breaking.
var wears_axe := false
## Lets go of the axe on this tick. -1 keeps it.
var throw_tick := -1
## Cuts a zombie it kills in half.
var cuts := false
## Held on the ground after an air move, instead of the usual landing.
var landing: Array[Cel] = []
## Shown instead of the active drawings once a leaping move has hit.
var after_hit: Array[Cel] = []
## The hero ends up on the ground, open to attack, hit or miss.
var falls_down := false
## Speed the hero bounces off with when a leaping move hits, x pointing backward.
var rebound := Vector2.ZERO


func startup_ticks() -> int:
	return Cel.length_of(startup)


func throws_axe() -> bool:
	return throw_tick >= 0


## Whether an active tick can hit on that side of the hero.
func reaches(is_behind: bool, tick: int) -> bool:
	if hit.back_ticks == Vector2i.ZERO:
		return true
	var turned := tick - startup_ticks()
	return is_behind == (turned >= hit.back_ticks.x and turned < hit.back_ticks.y)


func total_ticks() -> int:
	return startup_ticks() + Cel.length_of(active) + Cel.length_of(recovery)


## Which punch of the burst lands on this tick, or -1.
func beat_at(tick: int) -> int:
	return beats.find(tick - startup_ticks())


func is_active_at(tick: int) -> bool:
	return tick >= startup_ticks() and tick < startup_ticks() + Cel.length_of(active)


func cel_at(tick: int) -> Cel:
	return Cel.at(startup + active + recovery, tick)
