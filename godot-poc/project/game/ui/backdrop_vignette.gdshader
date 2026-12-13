shader_type canvas_item;
uniform bool title = false;
uniform bool citadel = false;
uniform bool still = false;

// The two paintings have different sources of light, in texture space.
// Add the flicker to the light only. The stonework stays perfectly still.
float fire(vec2 uv, vec2 at, float t) {
	vec2 delta = (uv - at) * vec2(1.77778, 1.0);
	float strength = 0.76 + 0.13 * sin(t * 6.5) + 0.09 * sin(t * 13.2 + 0.7) + 0.05 * cos(t * 24.7);
	return exp(-dot(delta, delta) * 71.0) * strength;
}

void fragment() {
	float t = still ? 0.0 : TIME;
	float flicker = citadel ? fire(UV, vec2(0.928, 0.68), t)
		: fire(UV, vec2(0.931, 0.438), t) + fire(UV, vec2(0.542, 0.46), t + 2.0);
	vec2 p = SCREEN_UV - 0.5;
	float edge = smoothstep(0.35, 0.81, length(p * vec2(1.0, 1.13)));
	float under_title = 1.0 - smoothstep(0.20, 0.60, SCREEN_UV.x);
	float shadow = title ? 0.02 + under_title * 0.66 : 0.71;
	if (!citadel && title) {
		shadow = max(shadow, 0.45);
	}
	vec3 night = vec3(0.012, 0.035, 0.053);
	vec3 light = COLOR.rgb + vec3(0.22, 0.093, 0.011) * flicker;
	COLOR.rgb = mix(light, night, mix(shadow, 0.96, edge * 0.82));
}
