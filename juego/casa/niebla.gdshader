shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// Niebla baja que se arrastra por el suelo.
uniform vec3 tono : source_color = vec3(0.4, 0.5, 0.75);
uniform float espesa = 0.3;

varying vec3 punto;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = punto.xz * 0.55 + punto.y * 3.0;
	float n = ruido(p + vec2(TIME * 0.08, TIME * 0.05)) * 0.6 + ruido(p * 2.3 - vec2(TIME * 0.06, TIME * 0.1)) * 0.4;
	vec2 b = min(UV, 1.0 - UV);
	float borde = smoothstep(0.0, 0.12, min(b.x, b.y));
	float raso = 1.0 - pow(1.0 - abs(normalize(punto - CAMERA_POSITION_WORLD).y), 6.0) * 0.6;
	ALBEDO = tono;
	ALPHA = smoothstep(0.3, 0.85, n) * espesa * borde * raso * smoothstep(0.4, 2.2, length(VERTEX));
}
