shader_type canvas_item;

// A little spill from the fire and the lantern across the stone.
void fragment() {
	vec2 p = (UV - vec2(0.738, 0.735)) * vec2(2.0, 1.0);
	vec2 lamp = (UV - vec2(0.88, 0.774)) * vec2(2.0, 1.0);
	float flame = 0.62 + 0.22 * sin(TIME * 5.4) + 0.15 * cos(TIME * 13.1) + 0.08 * sin(TIME * 19.7);
	float light = 0.23 * flame * exp(-dot(p, p) * 20.0)
			+ (0.09 + 0.035 * sin(TIME * 3.9)) * exp(-dot(lamp, lamp) * 132.0);
	COLOR.rgb += vec3(1.0, 0.41, 0.07) * light;
}
