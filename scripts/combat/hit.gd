class_name Hit
extends RefCounted
## What happens to a fighter when a move connects. Distances are pixels,
## times are ticks (60 per second), x points away from the attacker.

## The name of the move it belongs to.
var title := ""
var box := Rect2()
var damage := 0
## Both fighters freeze this long, which is what makes a hit feel solid.
var hitstop := 5
var stun := 16
var push := 1.0
## Not zero: the target leaves the ground at this speed.
var launch := Vector2.ZERO
## Takes all of the target's health, however long the combo is.
var kills := false
## From a full KO Meter. Bosses feel it at any time, not only while they are open.
var is_knockout := false
## Stops at the nearest target instead of going through a crowd.
var one_target := false
var both_sides := false
## For a turning move: the active ticks (from, up to) when it points backward.
## Zombies behind are only hit then, and zombies in front only outside it.
var back_ticks := Vector2i.ZERO
## The target knocks over others it slides into.
var bowls := false
## Hits the body or legs, so the target folds over instead of snapping back.
var low := false
## A raised guard stops it.
var is_punch := false
## Whirls the target around on the spot.
var spins := false
## The target bounces back off the edge of the screen.
var rebounds := false
var shake := 0.0
## A zombie it kills turns to water.
var washes := false
## Not zero: the target ends up this far in front of him instead of flying
## away. Below zero is behind him.
var pull_to := 0.0
