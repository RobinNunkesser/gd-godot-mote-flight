shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform float u_time = 0.0;
uniform float u_glow = 1.0;
uniform vec3 ring_color = vec3(0.45, 0.85, 1.0);

void fragment() {
	float pulse = 0.75 + 0.25 * sin(u_time * 3.0);
	ALBEDO = ring_color * u_glow * pulse * 1.8;
	ALPHA = 0.85;
}
