shader_type canvas_item;
// Frame the role painting as a portrait. Hands and carried gear are
// shown by live equipment slots around it.
uniform vec3 framing = vec3(0.5, 0.55, 0.0);
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec2 offset = UV - 0.5;
	float radius = length(offset);
	float aa = max(fwidth(radius), 0.001);
	float alpha = 1.0 - smoothstep(0.457 - aa, 0.457 + aa, radius);
	vec2 source = vec2(framing.x, framing.z + framing.y * 0.46) + offset * framing.y;
	vec4 figure = texture(TEXTURE, clamp(source, vec2(0.0), vec2(1.0)));
	vec3 ink = mix(vec3(0.040, 0.090, 0.135), vec3(0.14, 0.37, 0.37),
		1.0 - smoothstep(0.08, 0.72, length(offset + vec2(0.17, 0.1))));
	vec3 result = mix(ink, figure.rgb, figure.a);
	result *= 1.0 - 0.40 * smoothstep(0.30, 0.55, radius);
	vec3 brass = mix(vec3(0.46, 0.29, 0.13), vec3(0.95, 0.81, 0.50), UV.x * 0.6 + (1.0 - UV.y) * 0.4);
	float rim = smoothstep(0.443 - aa, 0.443 + aa, radius);
	result = mix(result, brass, rim);
	COLOR = vec4(result, alpha) * tint;
}
