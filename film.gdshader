shader_type canvas_item;
render_mode unshaded;

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float stamp = floor(TIME * 14.0);
	float fleck = grain(floor(FRAGCOORD.xy * 0.67) + stamp * vec2(23.0, 49.0));
	vec2 edge = (UV - 0.5) * vec2(1.8, 1.53);
	float vignette = smoothstep(0.40, 1.25, length(edge)) * 0.28;
	float scratch = step(0.995, grain(vec2(floor(UV.x * 750.0), floor(stamp * 0.13))));
	scratch *= smoothstep(0.28, 0.58, TIME - floor(TIME)) * 0.045;
	float light = max(0.0, fleck - 0.50) * 0.077 + scratch;
	float shade = max(0.0, 0.50 - fleck) * 0.114 + vignette;
	COLOR = vec4(mix(vec3(0.11, 0.067, 0.105), vec3(1.0, 0.89, 0.70), light / max(light + shade, 0.0001)), light + shade);
}
