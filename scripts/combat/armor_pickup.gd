class_name ArmorPickup
extends Node2D
## The firefighter jacket, the utility pants or the boxing gloves. He puts them on by walking over them.

const REACH := 10.0
const BOB_TICKS := 24
const PICTURES: Dictionary[String, Texture2D] = {
	Hero.JACKET: preload("res://assets/armor/jacket.png"), Hero.PANTS: preload("res://assets/armor/pants.png"),
	Hero.GLOVES: preload("res://assets/armor/gloves.png")}

var id := ""
var _tick := 0


func _init(p_id: String) -> void:
	id = p_id


func tick() -> void:
	_tick += 1
	queue_redraw()


func is_touching(hero: Hero) -> bool:
	return hero.on_ground() and absf(hero.position.x - position.x) <= REACH


func _draw() -> void:
	draw_texture(PICTURES[id], Vector2(-8, -17 - _tick / BOB_TICKS % 2))
