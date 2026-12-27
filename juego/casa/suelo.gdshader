shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

#include "res://juego/casa/comun.gdshaderinc"

// 0: tablas, 1: baldosas de ajedrez, 2: alfombra, 3: pista de baile, 4: espiga, 5: mármol con rombos.
uniform int tipo = 0;
uniform vec3 uno : source_color = vec3(0.36, 0.22, 0.32);
uniform vec3 dos : source_color = vec3(0.2, 0.12, 0.24);
uniform float medida = 0.6;
uniform float pulso = 0.0;
uniform float giro = 0.0;
// Cuánto se reflejan las velas: de 0 a 1.
uniform float pulido = 0.35;

varying vec3 punto;

vec3 tono(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 uv = punto.xz;
	vec3 color = uno;
	vec3 sola = vec3(0.0);
	float brillo = 0.75, espejo = pulido;
	if (tipo == 0) {
		float fila = floor(uv.x / 0.22);
		vec2 q = vec2(uv.x / 0.22, uv.y / 2.1 + azar(vec2(fila, 3.0)) * 5.0);
		float tabla = azar(vec2(fila, floor(q.y)));
		float veta = ruido(vec2(uv.x * 34.0, uv.y * 2.0 + tabla * 40.0));
		color = mix(dos, uno, tabla * 0.6 + veta * 0.4);
		vec2 borde = min(fract(q), 1.0 - fract(q)) * vec2(0.22, 2.1);
		float junta = smoothstep(0.0, 0.012 + fwidth(uv.x), min(borde.x, borde.y));
		color *= mix(0.35, 1.0, junta);
		vec2 clavo = vec2(abs(borde.x - 0.045), borde.y - 0.06);
		color *= 1.0 - 0.5 * smoothstep(0.011, 0.006, length(clavo));
		brillo = 0.55 + veta * 0.2;
		espejo *= (0.45 + 0.75 * tabla) * junta;
	} else if (tipo == 1) {
		vec2 q = uv / medida;
		float par = mod(floor(q.x) + floor(q.y), 2.0);
		color = mix(uno, dos, par) * (0.88 + 0.2 * azar(floor(q)));
		float g = abs(ruido(uv * 1.7 + floor(q) * 3.0) - 0.5) + abs(ruido(uv * 6.0) - 0.5) * 0.3;
		color *= 1.0 + mix(-0.2, 0.5, par) * smoothstep(0.07, 0.0, g);
		vec2 borde = min(fract(q), 1.0 - fract(q)) * medida;
		float junta = smoothstep(0.0, 0.01 + fwidth(uv.x), min(borde.x, borde.y));
		color *= mix(0.45, 1.0, junta);
		color *= 1.0 - smoothstep(0.45, 0.8, ruido(uv * 1.3)) * 0.25;
		brillo = 0.35;
		espejo *= junta * 1.2;
	} else if (tipo == 2) {
		vec2 q = fract(uv / medida) - 0.5;
		float d = abs(abs(q.x) + abs(q.y) - 0.32) - 0.05;
		d = min(d, length(q) - 0.1);
		color = mix(uno, dos, smoothstep(0.02 + fwidth(d), 0.0, d)) * (0.9 + 0.16 * azar(floor(uv * 90.0)));
		brillo = 1.0;
		espejo = 0.0;
	} else if (tipo == 3) {
		vec2 q = uv / medida;
		vec2 id = floor(q);
		vec2 borde = min(fract(q), 1.0 - fract(q)) * medida;
		float dentro = smoothstep(0.02, 0.06, min(borde.x, borde.y));
		float turno = azar(id + floor(giro) * 7.0);
		vec3 luz = tono(fract(turno + giro * 0.07));
		float fuerza = (0.1 + 0.75 * pulso) * step(0.45, turno);
		color = mix(dos, mix(uno, luz * 0.6, 0.4), dentro);
		// La bombilla de cada baldosa se nota en el centro.
		float bombilla = 0.62 + 0.5 * smoothstep(0.75, 0.0, length(fract(q) - 0.5));
		sola = luz * luz * fuerza * dentro * bombilla;
		brillo = 0.3;
		espejo *= 1.4;
	} else if (tipo == 4) {
		// Espiga: tablillas cruzadas que forman zigzags.
		float ancho = 0.13;
		vec2 q = uv / ancho;
		float k = mod(floor(q.x) - floor(q.y), 8.0);
		bool tumbada = k < 4.0;
		vec2 id = tumbada ? vec2(floor(q.x) - k, floor(q.y)) : vec2(floor(q.x), floor(q.y) - (7.0 - k));
		vec2 dentro = tumbada ? vec2((k + fract(q.x)) / 4.0, fract(q.y)) : vec2((7.0 - k + fract(q.y)) / 4.0, fract(q.x));
		float tabla = azar(id + (tumbada ? 0.0 : 50.0));
		vec2 largo = tumbada ? uv : uv.yx;
		float veta = ruido(vec2(largo.x * 5.0 + tabla * 30.0, largo.y * 46.0));
		color = mix(dos, uno, 0.18 + tabla * 0.5 + veta * 0.36) * (tumbada ? 1.0 : 0.88);
		vec2 borde = min(dentro, 1.0 - dentro) * vec2(ancho * 4.0, ancho);
		float junta = smoothstep(0.0, 0.007 + fwidth(uv.x), min(borde.x, borde.y));
		color *= mix(0.4, 1.0, junta);
		brillo = 0.42 + veta * 0.2;
		espejo *= (0.55 + 0.7 * tabla) * junta;
	} else {
		// Losas claras con un rombo oscuro en cada cruce.
		vec2 q = uv / medida;
		vec2 r = abs(fract(q + 0.5) - 0.5);
		float rombo = r.x + r.y - 0.17;
		float g = abs(ruido(uv * 1.1 + 5.0) - 0.5) + abs(ruido(uv * 4.3) - 0.5) * 0.35;
		vec3 losa = uno * (0.9 + 0.16 * azar(floor(q)));
		losa *= 1.0 - 0.42 * smoothstep(0.075, 0.0, g);
		color = mix(losa, dos, smoothstep(fwidth(rombo), 0.0, rombo));
		vec2 borde = min(fract(q), 1.0 - fract(q)) * medida;
		float junta = min(smoothstep(0.0, 0.008 + fwidth(uv.x), min(borde.x, borde.y) + step(rombo, 0.0)), smoothstep(0.0, 0.012 + fwidth(rombo), abs(rombo)));
		color *= mix(0.5, 1.0, junta);
		brillo = 0.28;
		espejo *= junta * 1.3;
	}
	vec3 lugar = punto - origen;
	color *= rincon(lugar, vec3(0.0, 1.0, 0.0));
	vec3 mira = normalize(punto - CAMERA_POSITION_WORLD);
	float raso = pow(1.0 - abs(mira.y), 2.0);
	vec3 rebota = vec3(mira.x, abs(mira.y), mira.z);
	ALBEDO = color;
	ROUGHNESS = brillo;
	SPECULAR = 0.35;
	EMISSION = color * luz_velas(lugar, vec3(0.0, 1.0, 0.0)) + sola;
	if (espejo > 0.001) {
		EMISSION += reflejo_velas(lugar, rebota, 0.9) * (0.25 + color) * espejo * (0.12 + 0.5 * raso);
	}
}
