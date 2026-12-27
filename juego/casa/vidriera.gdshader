shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// San Pato, en una vidriera iluminada por la luna.
uniform vec2 tam = vec2(1.6, 3.0);
uniform float fuerza = 1.0;

float azar(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float pato(vec2 q) {
	float d = length((q - vec2(-0.06, -0.12)) * vec2(1.0, 1.55)) - 0.3;
	d = min(d, length(q - vec2(0.17, 0.2)) - 0.14);
	return min(d, max(abs(q.y + 0.03 - (q.x + 0.34) * -0.55) - 0.05, max(-0.46 - q.x, q.x + 0.2)));
}

vec3 tinte(float h) { return 0.5 + 0.5 * cos(TAU * (h + vec3(0.0, 0.33, 0.67))); }

void fragment() {
	vec2 m = (UV - vec2(0.5, 1.0)) * vec2(tam.x, -tam.y);
	float hombro = tam.y - tam.x * 0.866;
	if (m.y > hombro && max(length(m - vec2(-tam.x * 0.5, hombro)), length(m - vec2(tam.x * 0.5, hombro))) > tam.x) {
		discard;
	}
	vec2 c = m - vec2(0.0, tam.y * 0.52);
	// Trozos de cristal: celdas irregulares.
	vec2 g = m / 0.26, id = floor(g), f = fract(g);
	float cerca = 9.0, segundo = 9.0;
	vec2 cual = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 v = vec2(float(x), float(y));
			vec2 q = v + 0.15 + 0.7 * vec2(azar(id + v), azar(id + v + 31.0)) - f;
			float d = dot(q, q);
			if (d < cerca) {
				segundo = cerca;
				cerca = d;
				cual = id + v;
			} else {
				segundo = min(segundo, d);
			}
		}
	}
	float plomo = sqrt(segundo) - sqrt(cerca);
	float a = atan(c.x, c.y), l = length(c);
	float rayos = step(0.0, sin(a * 12.0));
	vec3 color = mix(vec3(0.1, 0.12, 0.5), vec3(0.3, 0.12, 0.55), rayos) * (0.75 + 0.7 * azar(cual));
	color = mix(color, tinte(azar(cual + 4.0)) * vec3(0.8, 0.45, 0.75), step(0.95, l / (tam.x * 0.46)) * 0.75);
	float aro = abs(l - tam.x * 0.43) - 0.035;
	color = mix(color, vec3(1.0, 0.72, 0.22), smoothstep(0.01, 0.0, aro));
	vec2 q = c / (tam.x * 0.62);
	float halo = abs(length((q - vec2(0.17, 0.4)) * vec2(1.0, 2.6)) - 0.15) - 0.035;
	color = mix(color, vec3(1.0, 0.85, 0.35), smoothstep(0.02, 0.0, length(q - vec2(0.17, 0.2)) - 0.25) * 0.55);
	float ave = pato(q), pico = max(abs(q.y - 0.17) - 0.045, max(q.x - 0.46, 0.27 - q.x));
	color = mix(color, vec3(1.0, 0.98, 0.9) * (0.82 + 0.25 * azar(cual)), smoothstep(0.01, 0.0, ave));
	color = mix(color, vec3(1.0, 0.55, 0.12), smoothstep(0.01, 0.0, pico));
	color = mix(color, vec3(1.0, 0.8, 0.25), smoothstep(0.01, 0.0, halo));
	color = mix(color, vec3(0.05, 0.03, 0.12), smoothstep(0.01, 0.0, length(q - vec2(0.22, 0.24)) - 0.024));
	float contorno = min(min(abs(ave), abs(pico)), min(abs(aro), abs(halo)));
	color *= mix(0.08, 1.0, smoothstep(0.02, 0.07, plomo)) * mix(0.06, 1.0, smoothstep(0.008, 0.022, contorno));
	color *= 0.85 + 0.2 * sin(TIME * 0.5 + m.y);
	ALBEDO = color * fuerza;
}
