shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;

uniform float u_time = 0.0;
uniform vec3 u_center = vec3(0.0);

varying vec3 v_col;
varying vec2 v_uv;

uint pcg(uint v) {
	uint s = v * 747796405u + 2891336453u;
	uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
	return (w >> 22u) ^ w;
}

vec4 hash4(uint n) {
	uint a = pcg(n);
	uint b = pcg(a + 0x9E3779B9u);
	uint c = pcg(b + 0x85EBCA6Bu);
	uint d = pcg(c + 0xC2B2AE35u);
	return vec4(float(a), float(b), float(c), float(d)) * (1.0 / 4294967296.0);
}

void vertex() {
	vec4 r = hash4(uint(INSTANCE_ID));
	vec3 box = vec3(72.0, 32.0, 72.0);
	vec3 base = (r.xyz - 0.5) * box;
	// Wrap particles around the moving bird/camera center
	vec3 rel = mod(base - u_center + 0.5 * box, box) - 0.5 * box;
	rel.y += sin(u_time * 0.6 + r.w * 20.0) * 0.4;
	vec3 wp = u_center + rel;

	vec4 vp = VIEW_MATRIX * vec4(wp, 1.0);
	float dist = -vp.z;
	float px2view = dist * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	float rad_px = (1.1 + 1.4 * r.w) * (VIEWPORT_SIZE.y / 720.0);

	vec3 edge = abs(rel) / (0.5 * box);
	float fade = smoothstep(1.0, 0.72, max(edge.x, max(edge.y, edge.z)));
	bool culled = dist < 0.8 || fade <= 0.001;
	VERTEX = culled ? vec3(0.0, 0.0, 10.0) : vp.xyz + vec3(VERTEX.xy * rad_px * px2view, 0.0);

	vec3 c0 = vec3(0.32, 0.62, 0.98);
	vec3 c1 = vec3(0.95, 0.78, 0.52);
	v_col = mix(c0, c1, r.w) * fade * (0.22 + 0.14 * sin(u_time * 1.8 + r.x * 30.0));
	v_uv = VERTEX.xy;
}

void fragment() {
	float d = length(v_uv);
	float a = smoothstep(1.0, 0.15, d);
	ALBEDO = v_col;
	ALPHA = a;
}
