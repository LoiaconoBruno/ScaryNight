// Lo que comparten las paredes, los suelos, los techos y los muebles de una sala.
// Las velas de adorno alumbran desde aquí: no gastan luces de verdad.
uniform vec3 origen = vec3(0.0); // dónde empieza la sala
uniform vec3 medidas = vec3(0.0); // ancho, alto y largo
uniform int velas_n = 0;
uniform vec4 velas[16]; // sitio dentro de la sala, y alcance
uniform vec4 velas_tono[16]; // color por fuerza, y cuánto tiembla
uniform float velas_vivas = 1.0;

float azar(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

// Un seno de vuelta entera, calcado sin usar sin(): se pide por cada vela y cada punto.
float onda(float vueltas) {
	float x = abs(fract(vueltas) * 2.0 - 1.0);
	return x * x * (6.0 - 4.0 * x) - 1.0;
}

float tiembla_vela(float fase, float cuanto) {
	float t = TIME + fase * 1.7;
	return 1.0 - cuanto * (0.13 + 0.1 * onda(t * 1.4324) * onda(t * 0.8435) + 0.06 * onda(t * 3.6606));
}

vec3 luz_velas(vec3 p, vec3 n) {
	vec3 suma = vec3(0.0);
	for (int i = 0; i < velas_n; i++) {
		vec3 d = velas[i].xyz - p;
		float lejos = dot(d, d);
		float q = lejos / (velas[i].w * velas[i].w);
		if (q < 1.0) {
			float cae = (1.0 - q) * (1.0 - q) / (1.0 + 5.0 * q);
			float frente = 0.3 + 0.7 * max(dot(n, d) * inversesqrt(lejos + 0.0004), 0.0);
			suma += velas_tono[i].rgb * (cae * frente * tiembla_vela(float(i), velas_tono[i].a));
		}
	}
	return suma * velas_vivas;
}

// Las llamas que se ven reflejadas en un suelo pulido. Lejos del reflejo no hay nada que sumar.
vec3 reflejo_velas(vec3 p, vec3 rumbo, float gordo) {
	vec3 suma = vec3(0.0);
	for (int i = 0; i < velas_n; i++) {
		vec3 d = velas[i].xyz - p;
		float a = dot(d, rumbo);
		if (a > 0.01) {
			vec3 falta = d - rumbo * a;
			falta.y *= 0.45;
			float ancho = gordo * (0.12 + 0.05 * a);
			float e = dot(falta, falta) / (ancho * ancho);
			if (e < 9.0) {
				suma += velas_tono[i].rgb * (exp(-e) * tiembla_vela(float(i), velas_tono[i].a));
			}
		}
	}
	return suma * velas_vivas;
}

// Los rincones quedan más oscuros, como en una habitación de verdad.
float rincon(vec3 p, vec3 n) {
	if (medidas.x <= 0.0) {
		return 1.0;
	}
	vec3 a = abs(n);
	float s = 1.0;
	s *= 1.0 - 0.45 * (1.0 - step(0.5, a.x)) * exp(-max(medidas.x * 0.5 - abs(p.x), 0.0) * 2.4);
	s *= 1.0 - 0.45 * (1.0 - step(0.5, a.z)) * exp(-max(medidas.z * 0.5 - abs(p.z + medidas.z * 0.5), 0.0) * 2.4);
	s *= 1.0 - 0.5 * (1.0 - step(0.5, a.y)) * exp(-max(medidas.y - p.y, 0.0) * 1.7);
	s *= 1.0 - 0.4 * (1.0 - step(0.5, a.y)) * exp(-max(p.y, 0.0) * 3.2);
	return s;
}

vec3 a_lineal(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}
