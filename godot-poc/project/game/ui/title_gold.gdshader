shader_type canvas_item;
// Colour the Cinzel letterforms in the space of the label, so resizing the
// menu never changes the position of the bright bevel on the wordmark.
uniform float height = 140.0;
varying float fraction;

void vertex() {
	fraction = VERTEX.y / height;
}

void fragment() {
	float y = smoothstep(0.16, 0.83, fraction);
	vec3 bronze = vec3(0.76, 0.45, 0.17);
	vec3 cream = vec3(1.0, 0.95, 0.78);
	vec3 metal = mix(vec3(1.0, 0.78, 0.40), cream, smoothstep(0.0, 0.40, y));
	metal = mix(metal, bronze, smoothstep(0.41, 0.84, y));
	metal = mix(metal, vec3(1.0, 0.84, 0.54), smoothstep(0.81, 1.0, y));
	COLOR.rgb *= metal;
}
