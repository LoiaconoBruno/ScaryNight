shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

#include "res://juego/casa/comun.gdshaderinc"

// Techo. 0: casetones pintados, 1: noche estrellada, 2: escayola con grietas, 3: tablones.
uniform int tipo = 0;
uniform vec3 fondo : source_color = vec3(0.2, 0.13, 0.3);
uniform vec3 dibujo : source_color = vec3(0.4, 0.28, 0.5);
uniform vec3 oro : source_color = vec3(0.62, 0.45, 0.24);
uniform vec2 celda = vec2(1.6, 1.6);

varying vec3 punto;

float linea(float d, float gordo) { return smoothstep(gordo + fwidth(d), gordo * 0.5, abs(d)); }

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec3 lugar = punto - origen;
	vec2 uv = lugar.xz;
	vec3 color = fondo;
	vec3 brilla = vec3(0.0);
	if (tipo == 0) {
		// Una roseta en cada casetón, con ocho pétalos y borde dorado.
		vec2 q = (fract(uv / celda + 0.5) - 0.5) * celda;
		vec2 r = celda * 0.5 - abs(q);
		float borde = min(r.x, r.y);
		float a = atan(q.x, q.y), l = length(q) / min(celda.x, celda.y);
		float hoja = l - 0.17 - 0.08 * abs(cos(a * 4.0));
		color = fondo * (0.8 + 0.35 * smoothstep(0.1, 0.45, borde));
		color = mix(color, dibujo, smoothstep(0.012 + fwidth(l), 0.0, hoja));
		color = mix(color, oro, linea(hoja, 0.008) * 0.8);
		color = mix(color, oro, linea(l - 0.31, 0.007) * 0.7);
		color = mix(color, oro, smoothstep(0.05 + fwidth(l), 0.03, l));
		color = mix(color, oro, linea(borde - 0.2, 0.012) * 0.75);
	} else if (tipo == 1) {
		float nube = ruido(uv * 0.7) * 0.6 + ruido(uv * 1.9 + 4.0) * 0.4;
		color = mix(fondo, dibujo, smoothstep(0.35, 0.8, nube) * 0.7);
		vec2 g = uv * 2.6, id = floor(g);
		vec2 q = fract(g) - 0.5 - (vec2(azar(id), azar(id + 7.0)) - 0.5) * 0.7;
		float r = 0.02 + 0.06 * pow(azar(id + 3.0), 4.0), l = length(q);
		float guino = 0.65 + 0.35 * sin(TIME * (0.8 + azar(id + 2.0) * 2.0) + azar(id) * 40.0);
		float punta = smoothstep(r * 3.4, 0.0, l) * 0.35 + smoothstep(r, r * 0.4, l);
		brilla = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.86, 0.5), step(0.6, azar(id + 5.0))) * punta * guino * step(0.35, azar(id + 11.0));
	} else if (tipo == 2) {
		float g = abs(ruido(uv * 1.6 + 3.0) - 0.5) + abs(ruido(uv * 5.0) - 0.5) * 0.25;
		color *= 0.86 + 0.24 * ruido(uv * 3.0);
		color *= 1.0 - 0.55 * smoothstep(0.03, 0.0, g) * step(0.45, ruido(uv * 0.45 + 9.0));
		color *= 1.0 - 0.3 * smoothstep(0.5, 0.8, ruido(uv * 0.8 + 20.0));
	} else {
		float fila = floor(uv.x / 0.42);
		float veta = ruido(vec2(uv.x * 20.0, uv.y * 1.4 + fila * 9.0));
		color = mix(fondo, dibujo, veta * 0.6 + azar(vec2(fila, 2.0)) * 0.4);
		float junta = min(fract(uv.x / 0.42), 1.0 - fract(uv.x / 0.42));
		color *= mix(0.3, 1.0, smoothstep(0.0, 0.05 + fwidth(uv.x), junta));
	}
	color *= rincon(lugar, vec3(0.0, 1.0, 0.0));
	ALBEDO = color;
	ROUGHNESS = 0.95;
	EMISSION = color * luz_velas(lugar, vec3(0.0, -1.0, 0.0)) + brilla;
}
