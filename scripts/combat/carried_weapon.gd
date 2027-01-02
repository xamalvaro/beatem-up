class_name CarriedWeapon
extends RefCounted
## A weapon the hero carries: a gun, or the axe if gun is null.

var gun: Gun
var axe_wear := 0
var axe_blood := 0
## Which of the small places it has, as long as he carries it.
var slot := 0


static func of_gun(p_gun: Gun) -> CarriedWeapon:
	var weapon := CarriedWeapon.new()
	weapon.gun = p_gun
	return weapon


static func of_axe(wear: int, blood: int) -> CarriedWeapon:
	var weapon := CarriedWeapon.new()
	weapon.axe_wear = wear
	weapon.axe_blood = blood
	return weapon


func is_big() -> bool:
	return gun == null or gun.is_big
