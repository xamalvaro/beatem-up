class_name WeaponPictures
extends RefCounted
## Pictures and names of what he carries, for the weapon bar and the bag.

const BANDAGE: Texture2D = preload("res://assets/item animations/Bandage.png")
const AXE_PART := Rect2(4, 2, 26, 26)
const SPARDA_PART := Rect2(35, 52, 25, 44)


static func draw(canvas: CanvasItem, weapon: CarriedWeapon, middle: Vector2, zoom: float) -> void:
	var sheet := AxePickup.SHEET
	var part := AXE_PART
	if weapon.gun:
		sheet = GunPickup.SHEET
		part = Rect2(weapon.gun.picture * 32, 0, 32, 16)
		if not weapon.gun.is_big:
			part.size = Vector2(16, 11)
	canvas.draw_texture_rect_region(sheet, Rect2(middle - part.size * zoom / 2.0, part.size * zoom), part)


static func draw_sparda(canvas: CanvasItem, middle: Vector2, zoom: float) -> void:
	canvas.draw_texture_rect_region(SpardaMoves.ON_BACK, Rect2(middle - SPARDA_PART.size * zoom / 2.0, SPARDA_PART.size * zoom), SPARDA_PART)


static func title_of(weapon: CarriedWeapon) -> String:
	return weapon.gun.title if weapon.gun else "Fireman axe"
