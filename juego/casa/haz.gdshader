shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// El aire iluminado por una linterna, un foco o la luna. UV.y va de la boca (0) al final (1).
uniform vec3 tono : source_color = vec3(1.0, 0.94, 0.79);
uniform float fuerza = 0.3;
uniform float dureza = 1.6;

varying vec3 mundo;

float azar(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

float ruido(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 a = vec4(azar(i), azar(i + vec3(1, 0, 0)), azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)));
	vec4 b = vec4(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)));
	vec4 c = mix(a, b, f.z);
	return mix(mix(c.x, c.y, f.x), mix(c.z, c.w, f.x), f.y);
}

void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float borde = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), dureza);
	float polvo = 0.72 + 0.5 * ruido(mundo * 2.6 + vec3(TIME * 0.12, TIME * -0.07, TIME * 0.09));
	float cae = (1.0 - UV.y) * (1.0 - UV.y);
	// De muy cerca desaparece: nadie quiere niebla en los ojos.
	float cerca = smoothstep(0.25, 1.2, -VERTEX.z);
	ALBEDO = tono * borde * cae * polvo * cerca * fuerza;
}
