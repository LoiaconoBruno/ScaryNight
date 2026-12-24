shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

// 0: tablas, 1: baldosas de ajedrez, 2: alfombra, 3: pista de baile.
uniform int tipo = 0;
uniform vec3 uno : source_color = vec3(0.36, 0.22, 0.32);
uniform vec3 dos : source_color = vec3(0.2, 0.12, 0.24);
uniform float medida = 0.6;
uniform float pulso = 0.0;
uniform float giro = 0.0;

varying vec3 punto;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

vec3 tono(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 uv = punto.xz;
	vec3 color = uno;
	float brillo = 0.75;
	if (tipo == 0) {
		float fila = floor(uv.x / 0.22);
		vec2 q = vec2(uv.x / 0.22, uv.y / 2.1 + azar(vec2(fila, 3.0)) * 5.0);
		float tabla = azar(vec2(fila, floor(q.y)));
		float veta = ruido(vec2(uv.x * 34.0, uv.y * 2.0 + tabla * 40.0));
		color = mix(dos, uno, tabla * 0.6 + veta * 0.4);
		vec2 borde = min(fract(q), 1.0 - fract(q)) * vec2(0.22, 2.1);
		color *= mix(0.35, 1.0, smoothstep(0.0, 0.012 + fwidth(uv.x), min(borde.x, borde.y)));
		brillo = 0.55 + veta * 0.2;
	} else if (tipo == 1) {
		vec2 q = uv / medida;
		float par = mod(floor(q.x) + floor(q.y), 2.0);
		color = mix(uno, dos, par) * (0.88 + 0.2 * azar(floor(q)));
		vec2 borde = min(fract(q), 1.0 - fract(q)) * medida;
		color *= mix(0.45, 1.0, smoothstep(0.0, 0.01 + fwidth(uv.x), min(borde.x, borde.y)));
		color *= 1.0 - smoothstep(0.45, 0.8, ruido(uv * 1.3)) * 0.25;
		brillo = 0.35;
	} else if (tipo == 2) {
		vec2 q = fract(uv / medida) - 0.5;
		float d = abs(abs(q.x) + abs(q.y) - 0.32) - 0.05;
		d = min(d, length(q) - 0.1);
		color = mix(uno, dos, smoothstep(0.02 + fwidth(d), 0.0, d)) * (0.9 + 0.16 * azar(floor(uv * 90.0)));
		brillo = 1.0;
	} else {
		vec2 q = uv / medida;
		vec2 id = floor(q);
		vec2 borde = min(fract(q), 1.0 - fract(q)) * medida;
		float dentro = smoothstep(0.02, 0.06, min(borde.x, borde.y));
		float turno = azar(id + floor(giro) * 7.0);
		vec3 luz = tono(fract(turno + giro * 0.07));
		float fuerza = (0.1 + 0.75 * pulso) * step(0.45, turno);
		color = mix(dos, mix(uno, luz * 0.6, 0.4), dentro);
		EMISSION = luz * luz * fuerza * dentro;
		brillo = 0.3;
	}
	ALBEDO = color;
	ROUGHNESS = brillo;
	SPECULAR = 0.35;
}
