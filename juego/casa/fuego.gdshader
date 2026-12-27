shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// Llamas de chimenea, a pinceladas. UV.y = 1 es la leña.
uniform vec3 dentro : source_color = vec3(1.0, 0.86, 0.45);
uniform vec3 fuera : source_color = vec3(1.0, 0.36, 0.1);
uniform float fase = 0.0;
uniform float fuerza = 1.0;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float t = TIME * 1.7 + fase * 9.0;
	float n = ruido(vec2(p.x * 3.0 + fase * 5.0, p.y * 2.4 - t)) * 0.65 + ruido(vec2(p.x * 7.0, p.y * 5.0 - t * 1.8)) * 0.35;
	float alto = (0.95 - 0.75 * p.x * p.x) * (0.55 + 0.75 * n);
	float d = alto - p.y;
	float cuerpo = smoothstep(0.0, 0.07, d) * smoothstep(1.0, 0.75, abs(p.x));
	float nucleo = smoothstep(0.18, 0.5, d);
	ALBEDO = (fuera * cuerpo * 0.85 + dentro * nucleo * 0.75) * smoothstep(0.0, 0.05, p.y) * fuerza;
}
