shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// Una ventana encendida, vista desde la calle: cortinas, un aplique y quien se asoma.
uniform vec2 tam = vec2(1.3, 2.3); // ancho y alto del cristal
uniform int quien = 0; // 0: nadie. 1: un pato. 2: un fantasma. 3: alguien con cuernos.
uniform float fuerza = 1.0;
uniform float fase = 0.0;

float bola(vec2 p, vec2 centro, float radio) { return length(p - centro) - radio; }

float silueta(vec2 p) {
	float t = TIME * 1.3 + fase * 7.0;
	p.x += sin(t * 0.5) * 0.05;
	if (quien == 1) {
		float d = length((p - vec2(-0.04, 0.12)) * vec2(1.0, 1.25)) - 0.3;
		d = min(d, bola(p, vec2(0.12, 0.6), 0.17));
		return min(d, max(abs(p.y - 0.58) - 0.05, max(p.x - 0.42, 0.2 - p.x)));
	}
	if (quien == 2) {
		p.y -= 0.08 + 0.04 * sin(t);
		float d = max(bola(p, vec2(0.0, 0.62), 0.3), 0.62 - p.y);
		d = min(d, max(max(abs(p.x) - 0.3, p.y - 0.63), 0.12 + 0.05 * sin(p.x * 21.0 + t) - p.y));
		float ojos = min(length((vec2(abs(p.x), p.y) - vec2(0.11, 0.66)) * vec2(1.0, 0.7)) - 0.045, bola(p, vec2(0.0, 0.5), 0.05));
		return max(d, -ojos);
	}
	// Con cuernos, y saludando con una mano.
	float d = min(bola(p, vec2(0.0, 0.72), 0.2), max(abs(p.x) - 0.3 + p.y * 0.12, p.y - 0.52));
	vec2 c = vec2(abs(p.x) - 0.15, p.y - 0.94);
	d = min(d, max(abs(c.x - c.y * 0.35) - 0.05 + c.y * 0.25, max(-c.y - 0.1, c.y - 0.16)));
	float brazo = 0.5 + 0.35 * sin(t * 3.0);
	vec2 mano = vec2(0.3, 0.42) + vec2(sin(brazo), cos(brazo)) * 0.42;
	vec2 a = p - vec2(0.24, 0.4), b = mano - vec2(0.24, 0.4);
	d = min(d, length(a - b * clamp(dot(a, b) / dot(b, b), 0.0, 1.0)) - 0.055);
	return min(d, bola(p, mano, 0.085));
}

void fragment() {
	vec2 m = (UV - vec2(0.5, 1.0)) * vec2(tam.x, -tam.y);
	float hombro = tam.y - tam.x * 0.866;
	if (m.y > hombro && max(length(m - vec2(-tam.x * 0.5, hombro)), length(m - vec2(tam.x * 0.5, hombro))) > tam.x) {
		discard;
	}
	float tiembla = 0.93 + 0.05 * sin(TIME * 7.0 + fase * 20.0) * sin(TIME * 4.3 + fase * 9.0);
	vec2 luz = vec2(0.1 * sin(fase * 30.0), tam.y * 0.62);
	vec3 color = mix(vec3(1.0, 0.62, 0.24), vec3(1.0, 0.9, 0.55), exp(-length(m - luz) * 1.5));
	// Rayas del papel de dentro.
	color *= 0.94 + 0.06 * step(0.0, sin(m.x * 34.0));
	if (quien > 0) {
		color = mix(color, vec3(0.2, 0.08, 0.2), smoothstep(0.012, -0.012, silueta(m)));
	}
	// Cortinas recogidas a los lados.
	float abre = tam.x * (0.17 + 0.25 * smoothstep(tam.y * 0.42, tam.y * 1.05, m.y) + 0.07 * smoothstep(tam.y * 0.4, 0.0, m.y));
	float tela = tam.x * 0.5 - abs(m.x);
	vec3 pano = vec3(0.62, 0.16, 0.2) * (0.75 + 0.35 * sin(m.x * 60.0 + m.y * 3.0));
	color = mix(color, pano, smoothstep(0.015, -0.015, tela - abre));
	ALBEDO = color * fuerza * tiembla;
}
