shader_type sky;

uniform vec3 sun_dir = vec3(0.0, 0.14, -0.99);
uniform float u_pulse = 0.0;

void sky() {
	vec3 d = normalize(EYEDIR);
	float y = clamp(d.y, -0.2, 1.0);
	vec3 zenith = vec3(0.004, 0.008, 0.024);
	vec3 horizon = vec3(0.018, 0.034, 0.082);
	vec3 warm = vec3(0.45, 0.22, 0.14);

	vec3 col = mix(horizon, zenith, pow(max(y, 0.0), 0.55));
	float s = max(dot(d, normalize(sun_dir)), 0.0);
	col += warm * pow(s, 10.0) * 0.28;
	col += vec3(0.95, 0.82, 0.60) * smoothstep(0.997, 0.9996, s) * (0.9 + 0.4 * u_pulse);
	col = mix(col, zenith * 0.4, smoothstep(0.0, -0.15, y));
	COLOR = col;
}
