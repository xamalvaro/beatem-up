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
	if _hero.has_coach:
		var gloves := Rect2(0, 0, SLOT, SLOT)
		draw_rect(gloves, BACK)
		draw_rect(gloves, MenuScreen.GOLD, false, 1.0)
		draw_texture(CoachMoves.GLOVES, Vector2(1, 3))
		return
	if _hero.weapons().is_empty():
		return
	var slots := _hero.weapon_places()
	for i in slots.size():
		var box := Rect2(i * (SLOT + GAP), 0, SLOT, SLOT)
		draw_rect(box, BACK)
		var used := slots[i] != null and slots[i] not in _hero.stowed
		draw_rect(box, MenuScreen.GOLD if used else EDGE, false, 1.0)
		if slots[i]:
			WeaponPictures.draw(self, slots[i], box.get_center(), 0.5 if i == 0 else 0.75)
	KeyIcons.draw_key(self, "Q", Vector2(slots.size() * (SLOT + GAP) + 1, 5), 9)
