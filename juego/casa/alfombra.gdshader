shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

#include "res://juego/casa/comun.gdshaderinc"

// Una alfombra entera, con orla, medallones y flecos. Se pinta sobre un plano.
uniform vec2 tam = vec2(1.0, 3.0); // media anchura y medio largo, en metros
uniform bool redonda = false;
uniform vec3 uno : source_color = vec3(0.48, 0.14, 0.31);
uniform vec3 dos : source_color = vec3(0.78, 0.54, 0.29);
uniform vec3 tres : source_color = vec3(0.24, 0.1, 0.3);
uniform float celda = 0.95;

varying vec3 punto;

float raya(float d, float gordo) { return smoothstep(gordo + fwidth(d), gordo * 0.6, abs(d)); }

float rosa(vec2 q, float n) {
	float a = atan(q.x, q.y);
	return length(q) - 0.7 - 0.22 * cos(a * n);
}

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * tam;
	vec2 r = tam - abs(p);
	float borde = redonda ? tam.x - length(p) : min(r.x, r.y);
	vec3 color;
	if (redonda) {
		if (borde < 0.0) {
			discard;
		}
		float a = atan(p.x, p.y), l = length(p) / tam.x;
		color = mix(uno, tres, smoothstep(0.01, -0.01, rosa(p / (tam.x * 0.42), 8.0)));
		color = mix(color, dos, raya(rosa(p / (tam.x * 0.42), 8.0), 0.03));
		color = mix(color, dos, smoothstep(0.02, 0.0, rosa(p / (tam.x * 0.17), 6.0)));
		float petalo = abs(l - 0.7) - 0.07 - 0.045 * cos(a * 16.0);
		color = mix(color, tres, smoothstep(0.012, 0.0, petalo));
		color = mix(color, dos, raya(petalo, 0.012));
	} else {
		if (borde < 0.0) {
			discard;
		}
		if (r.y < 0.085) { // flecos
			if (abs(fract(p.x / 0.045) - 0.5) > 0.32 || r.y < 0.02 * azar(vec2(floor(p.x / 0.045), sign(p.y)))) {
				discard;
			}
		}
		vec2 dentro = tam - vec2(0.42, 0.5);
		vec2 veces = max(round(dentro * 2.0 / celda), vec2(1.0));
		vec2 paso = dentro * 2.0 / veces;
		vec2 q = (fract((p + dentro) / paso) - 0.5) * paso / min(paso.x, paso.y);
		color = uno;
		float d = abs(q.x) + abs(q.y) - 0.36;
		color = mix(color, tres, smoothstep(0.012 + fwidth(d), 0.0, d));
		color = mix(color, dos, raya(d, 0.035));
		float f = rosa(q / 0.19, 6.0);
		color = mix(color, dos, smoothstep(0.05 + fwidth(f), 0.0, f));
		color = mix(color, uno * 1.2, smoothstep(0.02 + fwidth(q.x), 0.0, length(q) - 0.05));
		vec2 e = 0.5 * paso / min(paso.x, paso.y) - abs(q);
		vec2 lejos = tam - vec2(0.42, 0.5) - abs(p);
		color = mix(color, dos * 0.85, smoothstep(0.02 + fwidth(q.x), 0.0, abs(length(e) - 0.1) - 0.02) * step(0.2, min(lejos.x, lejos.y)));
		if (borde < 0.36) {
			// La orla: una greca que da la vuelta entera.
			float s = r.x < r.y ? p.y : p.x;
			vec2 g = vec2(fract(s / 0.24) - 0.5, (borde - 0.21) / 0.24);
			color = tres;
			float m = abs(g.x) + abs(g.y) * 1.2 - 0.36;
			color = mix(color, uno * 1.15, smoothstep(0.03 + fwidth(g.x), 0.0, m));
			color = mix(color, dos, raya(m, 0.045));
			color = mix(color, dos, smoothstep(0.02 + fwidth(g.x), 0.0, length(g) - 0.09));
		}
	}
	color = mix(color, dos, raya(borde - 0.345, 0.012));
	color = mix(color, dos, raya(borde - 0.1, 0.011));
	color = mix(color, dos * 0.8, step(borde, redonda ? 0.03 : 0.0));
	color *= 0.86 + 0.2 * azar(floor(p * 70.0));
	color *= 1.0 - 0.18 * smoothstep(0.45, 0.8, ruido(p * 1.6 + 3.0));
	vec3 lugar = punto - origen;
	color *= rincon(lugar, vec3(0.0, 1.0, 0.0));
	ALBEDO = color;
	ROUGHNESS = 1.0;
	EMISSION = color * luz_velas(lugar, vec3(0.0, 1.0, 0.0));
}
