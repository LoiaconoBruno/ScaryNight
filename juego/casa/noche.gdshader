shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// Lo que se ve por una ventana: la luna, nubes, árboles pelados, murciélagos y tormenta.
// El cielo está de verdad lejos: al moverse, cambia como cambiaría fuera.
uniform vec2 tam = vec2(1.2, 2.4); // ancho y alto del cristal
uniform float frente = 0.0; // hacia dónde da la ventana, en radianes
uniform vec2 luna = vec2(0.1, 0.3);
uniform vec3 abajo : source_color = vec3(0.3, 0.32, 0.62);
uniform vec3 arriba : source_color = vec3(0.05, 0.06, 0.2);
uniform bool ojival = true;
uniform float tormenta = 1.0;

varying vec3 punto;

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

float murcielago(vec2 q, float ala) {
	q.x = abs(q.x);
	float d = length(q * vec2(1.6, 1.0)) - 0.16;
	float y = q.y - ala * q.x * 0.7;
	float panza = 0.13 - 0.1 * abs(sin(q.x * 9.0)) - q.x * 0.1;
	return min(d, max(max(y - 0.12 + q.x * 0.1, -y - panza), q.x - 0.72));
}

void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 m = (UV - vec2(0.5, 1.0)) * vec2(tam.x, -tam.y);
	if (ojival) {
		float hombro = tam.y - tam.x * 0.866;
		if (m.y > hombro && max(length(m - vec2(-tam.x * 0.5, hombro)), length(m - vec2(tam.x * 0.5, hombro))) > tam.x) {
			discard;
		}
	}
	vec3 rumbo = normalize(punto - CAMERA_POSITION_WORLD);
	float giro = atan(rumbo.x, -rumbo.z) - frente;
	giro -= TAU * round(giro / TAU);
	vec2 p = vec2(giro, rumbo.y);
	vec3 color = mix(abajo, arriba, smoothstep(-0.05, 0.6, p.y));
	// Estrellas.
	vec2 g = p * 26.0, id = floor(g);
	vec2 e = fract(g) - 0.5 - (vec2(azar(id), azar(id + 5.0)) - 0.5) * 0.8;
	color += vec3(0.8, 0.85, 1.0) * smoothstep(0.09, 0.0, length(e)) * step(0.72, azar(id + 2.0)) * (0.6 + 0.4 * sin(TIME * 2.0 + azar(id) * 30.0));
	// La luna duerme con una sonrisa.
	vec2 l = (p - luna) / 0.115;
	float lejos = length(l);
	color += vec3(0.5, 0.55, 0.85) * exp(-lejos * 0.9) * 0.75;
	vec3 cara = mix(vec3(1.0, 0.97, 0.84), vec3(0.8, 0.78, 0.8), smoothstep(0.45, 0.75, ruido(l * 2.6 + 3.0)) * 0.6);
	float ojos = abs(length(vec2(abs(l.x) - 0.36, l.y - 0.2)) - 0.17) + step(0.18, l.y) * 9.0;
	float boca = abs(length(l - vec2(0.0, 0.02)) - 0.52) + step(-0.3, l.y) * 9.0;
	cara = mix(cara, vec3(0.42, 0.38, 0.55), smoothstep(0.075, 0.035, min(ojos, boca)));
	cara = mix(cara, vec3(0.98, 0.72, 0.7), smoothstep(0.17, 0.05, length(vec2(abs(l.x) - 0.6, l.y + 0.1))) * 0.6);
	color = mix(color, cara, smoothstep(1.0, 0.95, lejos));
	// Nubes que cruzan por delante.
	vec2 n = vec2(p.x * 2.6 - TIME * 0.025, p.y * 7.0);
	float nube = ruido(n) * 0.55 + ruido(n * 2.3 + 7.0) * 0.3 + ruido(n * 5.0) * 0.15;
	nube = smoothstep(0.48, 0.78, nube) * smoothstep(0.0, 0.16, p.y);
	color = mix(color, mix(vec3(0.17, 0.17, 0.36), vec3(0.62, 0.62, 0.88), exp(-lejos * 0.55)), nube * 0.8);
	// Un relámpago de vez en cuando.
	float turno = floor(TIME / 11.0 + frente), t = fract(TIME / 11.0 + frente) * 11.0;
	float fogonazo = tormenta * step(0.45, azar(vec2(turno, 4.0))) * (exp(-t * 5.0) + 0.7 * exp(-abs(t - 0.28) * 16.0));
	color += vec3(0.6, 0.62, 0.95) * fogonazo * (0.35 + nube);
	// Tres murciélagos que pasan.
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		float viaje = fract(TIME * (0.035 + k * 0.011) + k * 0.37) * 3.0 - 1.5;
		vec2 b = (p - vec2(viaje, 0.2 + 0.09 * k + 0.05 * sin(TIME * 1.4 + k * 2.0))) / (0.05 - k * 0.008);
		color = mix(color, vec3(0.04, 0.03, 0.11), smoothstep(0.05, -0.02, murcielago(b, sin(TIME * 13.0 + k * 2.0))));
	}
	// Colinas y árboles sin hojas.
	float suelo = 0.02 + 0.07 * ruido(vec2(p.x * 3.0, 1.0));
	float copa = suelo + 0.13 * pow(abs(sin(p.x * 9.0 + ruido(vec2(p.x * 4.0, 5.0)) * 5.0)), 14.0) + 0.045 * ruido(vec2(p.x * 60.0, 2.0)) * step(0.35, ruido(vec2(p.x * 7.0, 8.0)));
	color = mix(color, vec3(0.05, 0.05, 0.14) + fogonazo * 0.1, smoothstep(copa + 0.006, copa - 0.006, p.y));
	// Plomos del cristal, en rombos, y un poco de polvo en los bordes.
	vec2 v = vec2(m.x + m.y * 0.62, m.x - m.y * 0.62) / 0.24;
	vec2 celda = floor(v);
	vec2 plomo = min(fract(v), 1.0 - fract(v));
	color *= 0.86 + 0.26 * azar(celda + 3.0);
	color = mix(color, color * vec3(1.05, 0.72, 0.8), step(0.9, azar(celda)));
	color = mix(color, color * vec3(0.7, 1.05, 0.86), step(0.93, azar(celda + 8.0)));
	color *= mix(0.12, 1.0, smoothstep(0.02, 0.02 + fwidth(v.x) + 0.02, min(plomo.x, plomo.y)));
	ALBEDO = color * 0.92;
}
