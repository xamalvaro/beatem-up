class_name BagScreen
extends MenuScreen
## The bag: armor on the left, him in the middle, and what he carries on the
## right. The fight waits while it is open.

const SLOT := Vector2(100, 100)
const STEP := 114.0
const RIGHT := 690.0
const ARMOR: Array[Array] = [
	[Hero.JACKET, "Jacket", "hits hurt 25% less"], [Hero.PANTS, "Pants", "+2 small weapons"],
	[Hero.GLOVES, "Gloves", "parries hit back"]]
const HELP: Dictionary[String, String] = {
	"axe": "Heavy swings that kill. %d hits left before it breaks.",
	"handgun": "Light shots that keep a combo going. %d of %d loaded.",
	"rifle": "Slow, but goes through the whole line. %d of %d loaded.",
	"ray": "Washes away everyone in the line. %d of %d shots left, and it can't be loaded.",
	"bazooka": "One rocket for everyone around where it lands.",
	"sparda": "It takes both hands: no other weapons and no armor. Never breaks.",
	"coach": "Fists only: no weapons and no armor. Good boxing fills the KO Meter.",
	"bandages": "Heals about a third. Takes a second, and a hit interrupts it.",
	"bullets": "They load any gun by themselves. A rifle shot takes two."}


## One place in the bag. `weapon` is null for supplies and empty places.
class Place:
	var box: Rect2
	var weapon: CarriedWeapon
	var supply := ""
	var from_pants := false


var _hero: Hero
var _chosen := 0
var _tick := 0


func open(hero: Hero) -> void:
	_hero = hero
	_chosen = 0
	visible = true
	_canvas.queue_redraw()


func tick() -> void:
	_tick += 1
	_canvas.queue_redraw()


## Goes to the nearest place that way.
func move_choice(way: Vector2i) -> void:
	if way == Vector2i.ZERO:
		return
	var places := _places()
	var from := places[_chosen].box.get_center()
	var best := INF
	var found := _chosen
	for i in places.size():
		var gap := places[i].box.get_center() - from
		var along := gap.x * way.x if way.x != 0 else gap.y * way.y
		var aside := absf(gap.y if way.x != 0 else gap.x)
		if along > 1.0 and along + aside * 3.0 < best:
			best = along + aside * 3.0
			found = i
	_chosen = found


## Takes a weapon in his hands, or uses a bandage. Returns true if the bag closes.
func use() -> bool:
	var place := _places()[_chosen]
	if not _can_use(place):
		return false
	if place.supply == "bandages":
		_hero.wish(_hero.use_bandage)
	else:
		_hero.wish(_hero.swap_to.bind(place.weapon))
	visible = false
	return true


func drop() -> void:
	var place := _places()[_chosen]
	if _can_drop(place):
		_hero.drop(place.weapon)


func _can_use(place: Place) -> bool:
	if place.supply == "bandages":
		return _hero.bandages > 0 and _hero.health < Hero.MAX_HEALTH
	return place.weapon in _hero.stowed


func _can_drop(place: Place) -> bool:
	return place.weapon != null and _hero.is_at_rest()


func _places() -> Array[Place]:
	var places: Array[Place] = []
	var weapons := _hero.weapon_places()
	places.append(_place(0, 172, weapons[0]))
	if _hero.has_sparda:
		places[0].supply = "sparda"
	elif _hero.has_coach:
		places[0].supply = "coach"
	var pockets := 0 if _hero.is_transformed() else _hero.small_room()
	for i in pockets:
		places.append(_place(i, 316, weapons[1 + i]))
		places[-1].from_pants = i >= Hero.SMALL_ROOM
	for supply: String in ["bandages", "bullets"]:
		var place := _place(places.size() - 1 - pockets, 460, null)
		place.supply = supply
		places.append(place)
	return places


func _place(column: int, y: float, weapon: CarriedWeapon) -> Place:
	var place := Place.new()
	place.box = Rect2(Vector2(RIGHT + column * STEP, y), SLOT)
	place.weapon = weapon
	return place


func _draw_page() -> void:
	if _hero == null:
		return
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.027, 0.024, 0.078, 0.86))
	_write("BAG", Vector2(100, 84), 34, TEXT)
	_box(Rect2(80, 108, 1120, 480), false)
	_draw_armor()
	_draw_him(Rect2(440, 144, 210, 408))
	_write("On his hands" if _hero.has_coach else "On his back", Vector2(RIGHT, 162), 18, SOFT)
	if not _hero.is_transformed():
		_write("On his hips", Vector2(RIGHT, 306), 18, SOFT)
	_write("Supplies, as many as he finds", Vector2(RIGHT, 450), 18, SOFT)
	var places := _places()
	for i in places.size():
		_draw_place(places[i], i == _chosen)
	_draw_help(places[_chosen])
	_draw_keys(places[_chosen])


func _draw_armor() -> void:
	_write("Armor", Vector2(120, 162), 18, SOFT)
	for i in ARMOR.size():
		var box := Rect2(Vector2(120, 172 + i * 144), SLOT)
		_draw_slot(box, false, false)
		var on: bool = ARMOR[i][0] in _hero.armor
		if on:
			_canvas.draw_texture_rect(ArmorPickup.PICTURES[ARMOR[i][0]], box.grow(-10), false)
		if on and ARMOR[i][0] == Hero.GLOVES:
			_write_right(str(_hero.glove_uses), box.end - Vector2(12, 10))
		_write(ARMOR[i][1], box.position + Vector2(114, 44), 20, TEXT if on else KeyIcons.QUIET)
		_write(ARMOR[i][2] if on else "not with the sword" if _hero.has_sparda else "not with these gloves" if _hero.has_coach else "not found yet", box.position + Vector2(114, 70), 16, SOFT, ThemeDB.fallback_font)


func _draw_him(box: Rect2) -> void:
	_canvas.draw_rect(box, Color("0b0b20c0"))
	_canvas.draw_rect(box, CARD_EDGE, false, 2.0)
	var cel := Cel.at(CoachMoves.idle if _hero.has_coach else HeroMoves.idle, _tick, true)
	_canvas.draw_set_transform(Vector2(box.get_center().x, box.end.y - 50), 0.0, Vector2(9, 9))
	_hero.draw_look(_canvas, cel)
	_canvas.draw_set_transform(Vector2.ZERO)


func _draw_place(place: Place, chosen: bool) -> void:
	_draw_slot(place.box, chosen, place.from_pants)
	var middle := place.box.get_center()
	var corner := place.box.end - Vector2(12, 10)
	if place.weapon:
		WeaponPictures.draw(_canvas, place.weapon, middle, 3.0)
		var gun := place.weapon.gun
		_write_right(str(gun.bullets if gun else Hero.AXE_LIFE - place.weapon.axe_wear), corner)
		if _hero.held_weapon() and place.weapon not in _hero.stowed:
			_write("IN USE", place.box.position + Vector2(8, 20), 14, GOLD)
	elif place.supply == "sparda":
		WeaponPictures.draw_sparda(_canvas, middle, 1.5)
		_write("IN USE", place.box.position + Vector2(8, 20), 14, GOLD)
	elif place.supply == "coach":
		_draw_picture(CoachMoves.GLOVES, Rect2(0, 0, 16, 12), middle - Vector2(40, 30), 5.0)
		_write("IN USE", place.box.position + Vector2(8, 20), 14, GOLD)
	elif place.supply == "bandages" and _hero.bandages > 0:
		_draw_picture(WeaponPictures.BANDAGE, Rect2(6, 2, 22, 22), middle - Vector2(33, 36), 3.0)
		_write_right(str(_hero.bandages), corner)
	elif place.supply == "bullets" and _hero.bag_bullets > 0:
		_draw_picture(BulletPickup.SHEET, Rect2(0, 0, 9, 16), middle - Vector2(16, 34), 4.0)
		_write_right(str(_hero.bag_bullets), corner)


func _draw_slot(box: Rect2, chosen: bool, from_pants: bool) -> void:
	_canvas.draw_rect(box, Color("0b0b20"))
	var edge := Color.WHITE if chosen else Color("7d8a5a") if from_pants else Color("4a4c7c")
	_canvas.draw_rect(box, edge, false, 5.0 if chosen else 3.0)


func _write_right(text: String, end: Vector2) -> void:
	_write(text, end - Vector2(KeyIcons.bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, 0), 22, Color.WHITE)


func _draw_help(place: Place) -> void:
	var title := "Empty"
	var help := "Room for a pocket weapon." if place.from_pants else "Nothing here yet."
	if place.weapon:
		var gun := place.weapon.gun
		title = WeaponPictures.title_of(place.weapon)
		help = HELP["axe"] % (Hero.AXE_LIFE - place.weapon.axe_wear) if gun == null else HELP[gun.id]
		if gun and not gun.is_bazooka:
			help = help % [gun.bullets, gun.capacity]
	elif place.supply != "":
		title = "Sparda's Sword" if place.supply == "sparda" else "The Coach's Gloves" if place.supply == "coach" else place.supply.capitalize()
		help = HELP[place.supply]
	_write(title, Vector2(100, 634), 24, TEXT)
	_write(help, Vector2(100, 666), 19, SOFT, ThemeDB.fallback_font)


func _draw_keys(place: Place) -> void:
	var x := 830.0
	var actions: Array[Array] = [["I", "close"]]
	if _can_drop(place):
		actions.push_front(["D", "drop"])
	if _can_use(place):
		actions.push_front(["S", "use"])
	for action in actions:
		x += KeyIcons.draw_key(_canvas, action[0], Vector2(x, 618), 36) + 10.0
		_write(action[1], Vector2(x, 644), 20, SOFT)
		x += 72.0
