class_name Hit
extends RefCounted
## What happens to a fighter when a move connects. Distances are pixels,
## times are ticks (60 per second), x points away from the attacker.

var box := Rect2()
var damage := 0
## Both fighters freeze this long, which is what makes a hit feel solid.
var hitstop := 5
var stun := 16
var push := 1.0
## Not zero: the target leaves the ground at this speed.
var launch := Vector2.ZERO
var both_sides := false
## The target knocks over others it slides into.
var bowls := false
## Hits the body or legs, so the target folds over instead of snapping back.
var low := false
var shake := 0.0
