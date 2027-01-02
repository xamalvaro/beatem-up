class_name ComboPot
extends RefCounted
## His points. The hits of a combo fill a pot: a finisher doubles it, a dropped
## combo keeps half, and getting hit loses it.

## `pot` is what was in it, `points` what he gets for it.
signal banked(pot: int, points: int, how: Ending)

enum Ending { FINISHER, DROPPED, LOST }

## The first hit of a combo is worth this, the second twice that, and so on.
const STEP := 10
const BEST_HIT := 50

## What he can spend.
var points := 0
var pot := 0
var has_finisher := false
var _arena: Arena


func _init(arena: Arena) -> void:
	_arena = arena
	arena.hit_landed.connect(_on_hit_landed)
	arena.hero_hurt.connect(_on_hero_hurt)


## Call after the arena moved. The pot pays out when the combo is over.
func tick() -> void:
	if pot > 0 and _arena.combo_hits == 0:
		var how := Ending.FINISHER if has_finisher else Ending.DROPPED
		_empty(pot * 2 if has_finisher else pot / 2, how)


func spend(cost: int) -> bool:
	if points < cost:
		return false
	points -= cost
	return true


func _on_hit_landed(_at: Vector2, _hit: Hit) -> void:
	pot += mini(STEP * _arena.combo_hits, BEST_HIT)
	var move := _arena.hero.move
	has_finisher = has_finisher or move != null and move.finishes != ""


func _on_hero_hurt(_at: Vector2) -> void:
	if pot > 0:
		_empty(0, Ending.LOST)


func _empty(paid: int, how: Ending) -> void:
	var was := pot
	points += paid
	pot = 0
	has_finisher = false
	banked.emit(was, paid, how)
