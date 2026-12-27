shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// Un rayo de luna: varias láminas cruzadas. UV.x cruza el rayo y UV.y va de la ventana al suelo.
uniform vec3 tono : source_color = vec3(0.5, 0.6, 1.0);
uniform float fuerza = 0.2;

varying vec3 mundo;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float vetas = 0.6 + 0.55 * ruido(vec2(UV.x * 9.0, UV.y * 0.8 + TIME * 0.03));
	float polvo = 0.75 + 0.4 * ruido(mundo.xy * 2.0 + mundo.z + TIME * vec2(0.07, -0.05));
	float de_canto = smoothstep(0.05, 0.6, abs(dot(NORMAL, VIEW)));
	float cerca = smoothstep(0.3, 1.6, -VERTEX.z);
	ALBEDO = tono * smoothstep(1.0, 0.35, x) * vetas * polvo * de_canto * cerca * (1.0 - UV.y * 0.75) * smoothstep(0.0, 0.04, UV.y) * smoothstep(1.0, 0.8, UV.y) * fuerza;
}
