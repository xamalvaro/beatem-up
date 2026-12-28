shader_type canvas_item;
// Takes the color out of whatever uses it.

uniform float gray : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(dot(COLOR.rgb, vec3(0.3, 0.55, 0.15))) * 0.8, gray);
}
