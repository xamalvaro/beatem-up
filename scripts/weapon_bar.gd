class_name WeaponBar
extends Node2D
## The weapons he carries, in the corner of the screen: the big one, then the
## small ones. The one in use has a gold edge.

const SLOT := 18.0
const GAP := 2.0
const BACK := Color(0.03, 0.02, 0.07, 0.7)
const EDGE := Color("4a4c7c")

var _hero: Hero


func _init(hero: Hero) -> void:
	_hero = hero


func tick() -> void:
	queue_redraw()


func _draw() -> void:
	if _hero.has_sparda:
		var only := Rect2(0, 0, SLOT, SLOT)
		draw_rect(only, BACK)
		draw_rect(only, MenuScreen.GOLD, false, 1.0)
		WeaponPictures.draw_sparda(self, only.get_center(), 0.3)
		return
	var carried := _hero.weapons()
	if carried.is_empty():
		return
	var in_use := carried[0] if _hero.held_weapon() else null
	var slots: Array[CarriedWeapon] = [null]
	for weapon in carried:
		if weapon.is_big():
			slots[0] = weapon
		else:
			slots.append(weapon)
	while slots.size() <= _hero.small_room():
		slots.append(null)
	for i in slots.size():
		var box := Rect2(i * (SLOT + GAP), 0, SLOT, SLOT)
		draw_rect(box, BACK)
		var used := slots[i] != null and slots[i] == in_use
		draw_rect(box, MenuScreen.GOLD if used else EDGE, false, 1.0)
		if slots[i]:
			WeaponPictures.draw(self, slots[i], box.get_center(), 0.5 if i == 0 else 0.75)
	KeyIcons.draw_key(self, "Q", Vector2(slots.size() * (SLOT + GAP) + 1, 5), 9)
