shader_type canvas_item;
// A distant vaulted abyss under the cutaway, with cold, drifting mist.
// The cavern stays at the edges of the screen, independent of dungeon layout.

uniform bool still = false;
uniform bool high_contrast = false;
uniform sampler2D cavern : source_color, filter_nearest, repeat_disable;
uniform vec3 deep : source_color = vec3(0.012, 0.029, 0.046);
uniform vec3 stone : source_color = vec3(0.065, 0.104, 0.126);
uniform vec3 mist : source_color = vec3(0.072, 0.191, 0.209);

float hash(vec2 p) {
	vec3 n = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	n += dot(n, n.yzx + 33.33);
	return fract((n.x + n.y) * n.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p = mat2(vec2(1.66, 1.24), vec2(-1.24, 1.66)) * p;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	float t = still ? 0.0 : TIME;
	vec2 p = (UV - vec2(0.5)) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	float rock = fbm(p * vec2(8.0, 5.0) + 5.0);
	float veil = fbm(p * 3.2 + vec2(t * 0.016, -t * 0.009) + rock * 0.6);
	float strata = smoothstep(0.25, 0.83, rock) * (0.48 + 0.45 * rock);
	float cloud = smoothstep(0.34, 0.85, veil) * (0.4 + 0.7 * rock);
	vec3 color = mix(mix(deep, stone, strata), mist, cloud * 0.87);
	// Keep the landmarks outside the playable plane. A narrow veil over
	// the centre lets tiny candle flames survive at the sides of the frame.
	vec2 edge_distance = abs(UV - 0.5);
	float rim = smoothstep(0.16, 0.49, max(edge_distance.x, edge_distance.y * 0.92));
	vec3 ruins = texture(cavern, UV).rgb;
	float ember = smoothstep(0.2, 0.58, ruins.r - ruins.b);
	ruins = min(ruins, mix(vec3(0.38, 0.55, 0.60), vec3(0.9, 0.58, 0.29), ember));
	ruins *= 0.94 + ember * (0.08 * sin(t * 5.2 + rock * 20.0) + 0.09);
	color = color * (0.46 + 0.16 * veil) + ruins * mix(0.22, 0.94, rim);
	// A few tiny dust motes, never the size or shape of an item.
	vec2 dust = (p + vec2(0.001, 0.004) * t) * 10.5;
	vec2 grid = floor(dust);
	float r = hash(grid);
	vec2 local = fract(dust) - 0.15 - vec2(hash(grid + 4.3), hash(grid - 4.1)) * 0.7;
	float mote = 1.0 - smoothstep(0.003, 0.022, length(local));
	color += vec3(0.84, 0.78, 0.5) * mote * step(0.64, r) * (0.22 + 0.17 * sin(t * 0.8 + r * 62.8));
	float vignette = 1.0 - smoothstep(0.31, 0.82, length((UV - vec2(0.5)) * vec2(1.24, 1.45)));
	color *= mix(0.71, 1.0, vignette);
	if (high_contrast) { color = deep; }
	color += (hash(FRAGCOORD.xy) - 0.5) * 0.012;
	COLOR = vec4(color, 1.0);
}
