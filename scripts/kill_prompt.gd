class_name KillPrompt
extends Node2D
## The E key over a glowing zombie. It lights up once the hero can use it.

const KEY_SIZE := 11.0
const TOO_FAR := 0.45
const ABOVE_HEAD := 16.0

var _arena: Arena
var _tick := 0


func _init(arena: Arena) -> void:
	_arena = arena
	z_index = 3


func tick() -> void:
	_tick += 1
	var zombie := _arena.glowing_zombie()
	var was_visible := visible
	visible = zombie != null
	if zombie:
		var is_ready := _arena.hero.can_special_kill()
		position = zombie.position + Vector2(0, -ABOVE_HEAD - zombie.height - (_tick / 8 % 2 if is_ready else 0))
		modulate.a = 1.0 if is_ready else TOO_FAR
		if not was_visible:
			reset_physics_interpolation()
		queue_redraw()


func _draw() -> void:
	KeyIcons.draw_key(self, "E", Vector2(-KeyIcons.width_of("E", KEY_SIZE) / 2.0, 0), KEY_SIZE)
