shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

#include "res://juego/casa/comun.gdshaderinc"

// Pared: zócalo de madera abajo, papel pintado antiguo en medio y cenefa arriba.
uniform vec3 fondo : source_color = vec3(0.25, 0.14, 0.36);
uniform vec3 dibujo : source_color = vec3(0.34, 0.2, 0.47);
uniform vec3 madera : source_color = vec3(0.24, 0.15, 0.27);
uniform vec3 oro : source_color = vec3(0.62, 0.45, 0.24);
uniform float zocalo = 1.0;
uniform float grande = 0.62;
// 0: damasco, 1: rayas con flores, 2: azulejos y papel, 3: lunas y estrellas, 4: plumas.
uniform int estilo = 0;
uniform float cenefa = 0.42;

varying vec3 punto;
varying vec3 cara;

float flor(vec2 q) {
	q.x = abs(q.x);
	float d = length(q * vec2(2.0, 1.0) - vec2(0.0, 0.12)) - 0.42;
	d = max(d, -(length(q * vec2(2.4, 1.1) - vec2(0.0, 0.16)) - 0.22));
	d = min(d, length((q - vec2(0.42, 0.0)) * vec2(1.0, 1.7)) - 0.2);
	d = min(d, length((q - vec2(0.27, -0.44)) * vec2(1.0, 2.2)) - 0.17);
	d = min(d, length(q - vec2(0.0, 0.72)) - 0.09);
	return min(d, length(q - vec2(0.0, -0.66)) - 0.13);
}

float cuatro(vec2 q) { // florecita de cuatro pétalos
	q = abs(q);
	return min(min(length(q - vec2(0.13, 0.0)), length(q - vec2(0.0, 0.13))) - 0.1, length(q) - 0.05);
}

float estrella(vec2 q, float r) {
	float a = atan(q.x, q.y);
	float s = mod(a + PI / 5.0, TAU / 5.0) - PI / 5.0;
	return length(q) * cos(s) * (1.0 + 0.9 * abs(s)) - r;
}

float pato(vec2 q) { // un pato de perfil, que mira a la derecha
	float d = length((q - vec2(-0.06, -0.12)) * vec2(1.0, 1.55)) - 0.3;
	d = min(d, length(q - vec2(0.17, 0.2)) - 0.14);
	d = min(d, max(abs(q.y - 0.17) - 0.045, max(q.x - 0.44, 0.2 - q.x)));
	return min(d, max(abs(q.y + 0.03 - (q.x + 0.34) * -0.55) - 0.05, max(-0.46 - q.x, q.x + 0.2)));
}

vec3 papel_en(vec2 uv, inout float relieve) {
	vec3 color = fondo;
	if (estilo == 1) {
		float x = uv.x / (grande * 0.75);
		float raya = step(0.5, fract(x));
		color = fondo * mix(0.82, 1.08, raya);
		float linea = abs(abs(fract(x * 2.0) - 0.5) - 0.44) / 2.0;
		color = mix(color, oro, smoothstep(0.012 + fwidth(x), 0.0, linea) * 0.55);
		vec2 q = vec2(fract(x * 2.0) - 0.5, fract(uv.y / (grande * 0.75) + floor(x * 2.0) * 0.5) - 0.5);
		float d = cuatro(q * 1.3);
		color = mix(color, dibujo * 1.15, smoothstep(fwidth(d) + 0.02, 0.0, d) * (1.0 - raya * 0.5));
	} else if (estilo == 3) {
		vec2 g = uv / (grande * 0.8);
		vec2 id = floor(g);
		vec2 q = fract(g) - 0.5 - (vec2(azar(id), azar(id + 9.0)) - 0.5) * 0.45;
		float cual = azar(id + 3.0);
		float d = estrella(q, 0.05 + 0.07 * azar(id + 5.0));
		if (cual > 0.8) {
			d = max(length(q) - 0.17, -(length(q - vec2(0.07, 0.03)) - 0.14));
		}
		float dentro = smoothstep(fwidth(d) + 0.01, 0.0, d);
		color = mix(fondo * (0.94 + 0.1 * step(0.5, fract(uv.x / 0.46))), mix(dibujo, oro, step(0.62, cual)), dentro);
		relieve = dentro * step(0.62, cual);
	} else if (estilo == 4) {
		vec2 g = uv / (grande * vec2(0.5, 0.42));
		float fila = floor(g.y);
		vec2 q = vec2(fract(g.x + 0.5 * mod(fila, 2.0)) - 0.5, fract(g.y));
		float d = length(q - vec2(0.0, 1.0)) - 0.62;
		float ancho = fwidth(g.x) + 0.02;
		color = mix(fondo, dibujo, smoothstep(0.75, 0.0, abs(d + 0.25)) * 0.7);
		color = mix(color, oro, smoothstep(ancho, 0.0, abs(d) - 0.012) * 0.6);
		color = mix(color, dibujo * 1.2, smoothstep(ancho, 0.0, length((q - vec2(0.0, 0.62)) * vec2(1.6, 1.0)) - 0.1));
	} else {
		vec2 celda = vec2(grande, grande * 1.35);
		vec2 q = (fract(uv / celda) - 0.5) * 2.0;
		float o = abs(q.x) - 0.5 - 0.47 * cos(PI * q.y);
		float cae = sqrt(1.0 + 2.2 * sin(PI * q.y) * sin(PI * q.y));
		float ancho = fwidth(q.x) + 0.015;
		color = mix(fondo * 0.86, fondo * 1.08, smoothstep(ancho, -ancho, o / cae));
		float d = flor(q * 1.55);
		color = mix(color, dibujo, smoothstep(fwidth(d) + 0.03, -0.02, d));
		vec2 r = (fract(uv / celda + 0.5) - 0.5) * 2.0;
		float e = cuatro(r * 0.85);
		color = mix(color, dibujo, smoothstep(fwidth(e) + 0.02, 0.0, e));
		float linea = abs(o / cae);
		color = mix(color, oro, smoothstep(0.035 + ancho, 0.02, linea) * 0.5);
		color = mix(color, oro, smoothstep(fwidth(d) + 0.02, 0.0, abs(d) - 0.012) * 0.28);
	}
	float mancha = ruido(uv * 0.9 + 7.0) * ruido(uv * 2.7);
	return color * (1.0 - smoothstep(0.35, 0.8, mancha) * 0.3);
}

vec3 azulejo(vec2 uv, inout vec2 empuja) {
	vec2 g = uv / 0.24;
	vec2 id = floor(g), q = fract(g) - 0.5;
	float junta = 0.5 - max(abs(q.x), abs(q.y));
	vec2 r = abs(q);
	float d = abs(length(r - 0.5) - 0.3) - 0.045;
	d = min(d, abs(r.x + r.y - 0.16) - 0.03);
	vec3 color = mix(vec3(0.62, 0.66, 0.6), dibujo * 1.5, smoothstep(fwidth(g.x) + 0.02, 0.0, d));
	color *= 0.84 + 0.22 * azar(id);
	float roto = step(0.93, azar(id + 21.0));
	color = mix(color, color * 0.45, roto * smoothstep(0.05, 0.0, abs(q.x * 0.7 + q.y * 0.5 + 0.12 * sin(q.x * 17.0))));
	empuja = -sign(q) * step(abs(q.yx), abs(q.xy)) * smoothstep(0.09, 0.02, junta) * 0.7;
	return color * mix(0.35, 1.0, smoothstep(0.0, 0.035 + fwidth(g.x), junta));
}

void vertex() {
	punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	bool de_lado = abs(cara.x) > 0.5;
	vec2 uv = de_lado ? punto.zy : punto.xy;
	vec3 color;
	vec2 empuja = vec2(0.0); // hacia dónde se inclina la superficie: así el relieve responde a las luces
	float relieve = 0.0;
	float alto = medidas.y;
	if (uv.y < zocalo) {
		vec2 q = vec2(fract(uv.x / 0.7) - 0.5, (uv.y - zocalo * 0.5) / 0.7);
		vec2 medio = vec2(0.37, zocalo * 0.5 / 0.7 - 0.2);
		vec2 borde = abs(q) - medio;
		float d = max(borde.x, borde.y);
		float ancho = fwidth(q.x) + 0.004;
		float veta = ruido(vec2(uv.x * 26.0, uv.y * 2.2)) * 0.24 + 0.84;
		color = madera * veta * mix(1.0, 1.14, smoothstep(ancho, -ancho, d + 0.07));
		// Marco hundido y panel levantado, cada uno con su bisel.
		float hondo = smoothstep(0.028, 0.0, abs(d + 0.014)), sube = smoothstep(0.026, 0.0, abs(d + 0.07));
		vec2 hacia = borde.x > borde.y ? vec2(sign(q.x), 0.0) : vec2(0.0, sign(q.y));
		empuja = hacia * (sube - hondo) * 0.9;
		color *= 1.0 + dot(hacia, vec2(0.0, 1.0)) * (sube - hondo) * 0.45;
		color *= 1.0 - smoothstep(ancho + 0.006, 0.0, abs(d)) * 0.5;
	} else if (estilo == 2 && uv.y < 2.05) {
		color = azulejo(uv, empuja);
	} else {
		color = papel_en(uv, relieve);
		if (alto > 0.0 && cenefa > 0.0) {
			float y = (alto - 0.3 - uv.y) / cenefa;
			if (y > 0.0 && y < 1.0) {
				vec2 q = vec2(fract(uv.x / (cenefa * 1.5)) - 0.5, 0.5 - y);
				float cual = mod(floor(uv.x / (cenefa * 1.5)), 4.0);
				vec2 r = vec2(q.x * 1.5, q.y);
				float d = cual < 0.5 ? pato(r * 1.25) : max(length(r) - 0.24, -(length(r) - 0.17));
				d = cual < 0.5 ? d : min(d, cuatro(r * 1.6));
				float ancho = fwidth(r.x) + 0.012;
				color = mix(fondo * 0.62, dibujo * 1.12, smoothstep(ancho, 0.0, d));
				float linea = min(abs(y - 0.07), abs(y - 0.93));
				color = mix(color, oro, smoothstep(0.03 + ancho, 0.02, linea) * 0.8);
			}
		}
	}
	vec3 lugar = punto - origen;
	vec3 n = normalize(cara);
	if (dot(empuja, empuja) > 0.0) {
		n = normalize(n + (de_lado ? vec3(0.0, empuja.y, empuja.x) : vec3(empuja, 0.0)));
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
	}
	color *= rincon(lugar, normalize(cara));
	ALBEDO = color;
	ROUGHNESS = 0.95;
	EMISSION = color * (luz_velas(lugar, n) + relieve * 0.35);
}
