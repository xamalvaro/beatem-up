class_name HeroClothes
extends RefCounted
## The jacket, the pants and the boxing gloves, as layers over each sheet of the hero.

const PANTS: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/armor/pants/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/armor/pants/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/armor/pants/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/armor/pants/parry.png"),
	HeroMoves.BOXING: preload("res://assets/armor/pants/boxing.png"),
	HeroMoves.CARRYING: preload("res://assets/armor/pants/carrying.png"),
	HeroMoves.BANDAGING: preload("res://assets/armor/pants/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/armor/pants/special_kills.png"),
	HeroMoves.CHIEF_KILL: preload("res://assets/chief/finish/pants.png"),
	HeroMoves.AIM: preload("res://assets/armor/pants/aim.png"),
	HeroMoves.WHIRLWIND: preload("res://assets/armor/pants/axe_whirlwind.png"),
	HeroMoves.CHOP: preload("res://assets/armor/pants/falling_chop.png"),
	HeroMoves.HANDGUN_HIT: preload("res://assets/armor/pants/handgun_hit.png"),
	HeroMoves.RIFLE_HIT: preload("res://assets/armor/pants/rifle_hit.png"),
	HeroMoves.SWINGS: preload("res://assets/armor/pants/swings.png"),
}
const JACKET: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/armor/jacket/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/armor/jacket/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/armor/jacket/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/armor/jacket/parry.png"),
	HeroMoves.BOXING: preload("res://assets/armor/jacket/boxing.png"),
	HeroMoves.CARRYING: preload("res://assets/armor/jacket/carrying.png"),
	HeroMoves.BANDAGING: preload("res://assets/armor/jacket/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/armor/jacket/special_kills.png"),
	HeroMoves.CHIEF_KILL: preload("res://assets/chief/finish/jacket.png"),
	HeroMoves.AIM: preload("res://assets/armor/jacket/aim.png"),
	HeroMoves.WHIRLWIND: preload("res://assets/armor/jacket/axe_whirlwind.png"),
	HeroMoves.CHOP: preload("res://assets/armor/jacket/falling_chop.png"),
	HeroMoves.HANDGUN_HIT: preload("res://assets/armor/jacket/handgun_hit.png"),
	HeroMoves.RIFLE_HIT: preload("res://assets/armor/jacket/rifle_hit.png"),
	HeroMoves.SWINGS: preload("res://assets/armor/jacket/swings.png"),
}
## His boxing drawings have gloves of their own.
const GLOVES: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/armor/gloves/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/armor/gloves/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/armor/gloves/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/armor/gloves/parry.png"),
	HeroMoves.CARRYING: preload("res://assets/armor/gloves/carrying.png"),
	HeroMoves.BANDAGING: preload("res://assets/armor/gloves/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/armor/gloves/special_kills.png"),
	HeroMoves.AIM: preload("res://assets/armor/gloves/aim.png"),
	HeroMoves.WHIRLWIND: preload("res://assets/armor/gloves/axe_whirlwind.png"),
	HeroMoves.CHOP: preload("res://assets/armor/gloves/falling_chop.png"),
	HeroMoves.HANDGUN_HIT: preload("res://assets/armor/gloves/handgun_hit.png"),
	HeroMoves.RIFLE_HIT: preload("res://assets/armor/gloves/rifle_hit.png"),
	HeroMoves.SWINGS: preload("res://assets/armor/gloves/swings.png"),
}
## Leaves the strap for the big weapon visible.
const JACKET_WITH_STRAP: Dictionary[Texture2D, Texture2D] = {
	HeroMoves.BODY: preload("res://assets/armor/jacket_with_strap/Player_Concept_3.png"),
	HeroMoves.NEW: preload("res://assets/armor/jacket_with_strap/hero_moves.png"),
	HeroMoves.SPIN: preload("res://assets/armor/jacket_with_strap/spinning_sweep.png"),
	HeroMoves.PARRY: preload("res://assets/armor/jacket_with_strap/parry.png"),
	HeroMoves.BOXING: preload("res://assets/armor/jacket_with_strap/boxing.png"),
	HeroMoves.CARRYING: preload("res://assets/armor/jacket_with_strap/carrying.png"),
	HeroMoves.BANDAGING: preload("res://assets/armor/jacket_with_strap/bandaging.png"),
	HeroMoves.KILLS: preload("res://assets/armor/jacket_with_strap/special_kills.png"),
	HeroMoves.CHIEF_KILL: preload("res://assets/chief/finish/jacket_with_strap.png"),
}


static func layers(sheet: Texture2D, armor: Array[String], has_strap: bool) -> Array[Texture2D]:
	var all: Array[Texture2D] = [HeroMoves.STRAPPED.get(sheet, sheet) if has_strap else sheet]
	if Hero.PANTS in armor and PANTS.has(sheet):
		all.append(PANTS[sheet])
	if Hero.JACKET in armor and JACKET.has(sheet):
		all.append(JACKET_WITH_STRAP.get(sheet, JACKET[sheet]) if has_strap else JACKET[sheet])
	if Hero.GLOVES in armor and GLOVES.has(sheet):
		all.append(GLOVES[sheet])
	return all
