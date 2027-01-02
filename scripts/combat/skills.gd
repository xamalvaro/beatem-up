class_name Skills
extends RefCounted
## Which combos the hero has learned. He starts a level with the basics and
## learns the rest from the story. A weapon brings its own combos with it.

const SPECIALS: Array[String] = ["shove", "spin_sweep", "flying_kick", "uppercut"]
## Learned in the Old Gym.
const BOXING: Array[String] = ["slip", "body_hook", "haymaker"]
const AXE := "axe"
const GUN := "gun"

## Specials he knows. Each one brings its finisher along.
var specials: Array[String] = []
## Kinds of weapons he has held, whose combos the move list shows.
var weapons: Array[String] = []


static func everything() -> Skills:
	var skills := Skills.new()
	skills.specials = SPECIALS + BOXING
	skills.weapons = [AXE, GUN]
	return skills


func copy() -> Skills:
	var other := Skills.new()
	other.specials = specials.duplicate()
	other.weapons = weapons.duplicate()
	return other


## Returns false if he already knew it.
func learn(special: String) -> bool:
	if special in specials:
		return false
	specials.append(special)
	return true


func find_weapon(kind: String) -> bool:
	if kind in weapons:
		return false
	weapons.append(kind)
	return true


## `move` is a special, or what it turned into at the end of a chain. The axe
## and Sparda's Sword have finishers of their own, and holding one is enough.
func allows(special: String, move: Move) -> bool:
	return special in specials or move.id not in [special, HeroMoves.named(special).finisher]
