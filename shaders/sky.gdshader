shader_type sky;

uniform vec3 sun_dir = vec3(0.0, 0.16, -0.98);
uniform float u_pulse = 0.0;

void sky() {
	vec3 d = normalize(EYEDIR);
	float y = clamp(d.y, -0.2, 1.0);
	vec3 zenith = vec3(0.01, 0.02, 0.06);
	vec3 horizon = vec3(0.04, 0.08, 0.18);
	vec3 warm = vec3(0.85, 0.40, 0.22);

	vec3 col = mix(horizon, zenith, pow(max(y, 0.0), 0.55));
	float s = max(dot(d, normalize(sun_dir)), 0.0);
	col += warm * pow(s, 8.0) * 0.35;
	col += vec3(1.0, 0.85, 0.62) * smoothstep(0.9965, 0.9994, s) * (1.4 + 0.5 * u_pulse);
	col = mix(col, zenith * 0.5, smoothstep(0.0, -0.15, y));
	COLOR = col;
}
