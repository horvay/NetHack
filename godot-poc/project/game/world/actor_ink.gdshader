shader_type canvas_item;
// One pixel of contact shadow keeps a small silhouette distinct from
// similarly colored stone. Sample only this actor's public tile.
uniform bool spectral = false;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	vec2 x = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 y = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
	float above = texture(TEXTURE, UV - y).a;
	float sides = max(texture(TEXTURE, UV + x).a, texture(TEXTURE, UV - x).a);
	float below = texture(TEXTURE, UV + y).a;
	float edge = max(max(sides * 0.66, above * 0.86), below * 0.43);
	float shadow = edge * (1.0 - art.a);
	float alpha = art.a + shadow;
	vec3 ink = vec3(0.028, 0.040, 0.073);
	if (spectral) {
		// Glassy blue fill with a two-tone rim. Preserve the silhouette
		// even when warm, bright stairs are visible through the hero.
		float inner = 1.0 - min(min(above, below), min(texture(TEXTURE, UV + x).a, texture(TEXTURE, UV - x).a));
		float outer = max(max(above, below), sides / 0.66) * (1.0 - art.a);
		float value = dot(art.rgb, vec3(0.3, 0.6, 0.1));
		vec3 glass = mix(vec3(0.02, 0.13, 0.27), vec3(0.71, 0.98, 1.0), value);
		vec3 fill = mix(glass, vec3(0.02, 0.09, 0.19), inner);
		float body = art.a * mix(tint.a, 0.76, inner);
		float rim = outer * 0.9;
		COLOR = vec4((fill * body + vec3(0.44, 0.95, 1.0) * rim) / max(body + rim, 0.001), body + rim);
	} else {
		COLOR = vec4((art.rgb * art.a + ink * shadow) / max(alpha, 0.001), alpha) * tint;
	}
}
