shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float u_time = 0.0;
uniform float u_swell = 0.5;
uniform vec3 sun_dir = vec3(0.0, 0.14, -0.99);

varying vec3 v_world_pos;

float wave_h(vec2 p, float t) {
	float h = 0.0;
	h += 0.35 * sin(dot(p, vec2(0.16, 0.11)) + t * 1.1);
	h += 0.22 * sin(dot(p, vec2(-0.24, 0.18)) + t * 1.45);
	h += 0.12 * sin(dot(p, vec2(0.38, -0.29)) + t * 2.1);
	h += 0.06 * sin(dot(p, vec2(-0.55, -0.42)) + t * 2.7);
	return h * (0.65 + 0.65 * u_swell);
}

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	wp.y += wave_h(wp.xz, u_time);
	v_world_pos = wp.xyz;
	VERTEX = (inverse(MODEL_MATRIX) * wp).xyz;
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float e = 0.35;
	float hc = wave_h(p, u_time);
	float hx = wave_h(p + vec2(e, 0.0), u_time);
	float hz = wave_h(p + vec2(0.0, e), u_time);
	vec3 n = normalize(vec3(hc - hx, e, hc - hz));
	vec3 v = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	float fresnel = 0.04 + 0.96 * pow(1.0 - max(dot(n, v), 0.0), 4.5);

	vec3 r = reflect(-v, n);
	vec3 sky_col = mix(vec3(0.018, 0.034, 0.082), vec3(0.004, 0.008, 0.024), clamp(r.y, 0.0, 1.0));
	float sun_spec = pow(max(dot(r, normalize(sun_dir)), 0.0), 140.0);
	vec3 deep = vec3(0.003, 0.007, 0.018);
	vec3 col = mix(deep, sky_col, fresnel * 0.85) + vec3(1.0, 0.72, 0.42) * sun_spec * 0.85;

	float dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float fog = 1.0 - exp(-dist * 0.0036);
	col = mix(col, vec3(0.018, 0.034, 0.082), clamp(fog, 0.0, 1.0));
	ALBEDO = col;
}
