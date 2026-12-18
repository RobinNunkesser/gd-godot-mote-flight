shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float u_time = 0.0;
uniform float u_boost = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - 0.5;
	float r2 = dot(d, d);
	vec2 ca = d * (0.0015 + 0.004 * u_boost) * r2;

	float cr = texture(screen_tex, uv + ca).r;
	float cg = texture(screen_tex, uv).g;
	float cb = texture(screen_tex, uv - ca).b;
	vec3 col = vec3(cr, cg, cb);

	// Soft vignette + subtle film grain
	col *= 1.0 - 0.42 * r2;
	float g = fract(sin(dot(uv * 1000.0 + u_time * 17.0, vec2(12.9898, 78.233))) * 43758.5453);
	col += (g - 0.5) * 0.014;
	COLOR = vec4(max(col, 0.0), 1.0);
}
