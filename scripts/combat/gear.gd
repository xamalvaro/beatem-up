class_name Gear
extends RefCounted
## What the hero carries at one moment, to give it back when he tries again.

var _weapons: Array[CarriedWeapon] = []
## Bullets in each gun. The guns themselves go on being used after the copy.
var _loaded: Array[int] = []
var _has_weapon_in_use := false
var _armor: Array[String] = []
var _glove_uses := 0
var _bandages := 0
var _bag_bullets := 0
var has_sparda := false
var has_coach := false
## What he had learned by then.
var skills := Skills.everything()


static func of(hero: Hero) -> Gear:
	var gear := Gear.new()
	for weapon in hero.weapons():
		var copy := CarriedWeapon.of_axe(weapon.axe_wear, weapon.axe_blood)
		copy.gun = weapon.gun
		copy.slot = weapon.slot
		gear._weapons.append(copy)
		gear._loaded.append(weapon.gun.bullets if weapon.gun else 0)
	gear._has_weapon_in_use = hero.held_weapon() != null
	gear._armor = hero.armor.duplicate()
	gear._glove_uses = hero.glove_uses
	gear._bandages = hero.bandages
	gear._bag_bullets = hero.bag_bullets
	gear.has_sparda = hero.has_sparda
	gear.has_coach = hero.has_coach
	gear.skills = hero.skills.copy()
	return gear


## For a hero who carries nothing yet. It can be given more than once.
func give_to(hero: Hero) -> void:
	hero.skills = skills.copy()
	if has_sparda:
		hero.take_sparda()
	if has_coach:
		hero.take_coach_gloves()
	hero.armor = _armor.duplicate()
	hero.glove_uses = _glove_uses
	hero.bandages = _bandages
	hero.bag_bullets = _bag_bullets
	for i in _weapons.size():
		var copy := CarriedWeapon.of_axe(_weapons[i].axe_wear, _weapons[i].axe_blood)
		copy.gun = _weapons[i].gun
		copy.slot = _weapons[i].slot
		if copy.gun:
			copy.gun.bullets = _loaded[i]
		hero.stowed.append(copy)
	if _has_weapon_in_use:
		hero.swap_to(hero.stowed[0])
