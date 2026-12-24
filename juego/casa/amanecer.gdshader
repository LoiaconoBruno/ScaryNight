shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_front;

// El cielo de la mañana, pintado por dentro de una bola enorme que rodea la calle.
// El sol sale por detrás de la casa de Doña Pura: giro y altura, en radianes.
uniform vec2 sol = vec2(0.42, 0.2);

varying vec3 punto;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { punto = VERTEX; }

void fragment() {
	vec3 rumbo = normalize(punto);
	vec2 p = vec2(atan(rumbo.x, -rumbo.z), rumbo.y);
	vec3 color = mix(vec3(1.0, 0.86, 0.6), vec3(1.0, 0.62, 0.52), smoothstep(-0.02, 0.26, p.y));
	color = mix(color, vec3(0.5, 0.42, 0.74), smoothstep(0.18, 0.75, p.y));
	float lejos = length(p - sol);
	color += vec3(0.5, 0.3, 0.08) * exp(-lejos * 4.5) * 0.8;
	color = mix(color, vec3(1.0, 0.97, 0.8), smoothstep(0.088, 0.082, lejos));
	// Nubes alargadas, con la panza encendida.
	vec2 q = vec2(p.x * 5.0 + TIME * 0.01, p.y * 20.0);
	float nube = ruido(q) * 0.6 + ruido(q * 2.1 + 4.0) * 0.4;
	nube = smoothstep(0.55, 0.72, nube) * smoothstep(0.06, 0.2, p.y) * smoothstep(3.1, 2.4, abs(p.x));
	color = mix(color, mix(vec3(1.0, 0.9, 0.78), vec3(0.86, 0.6, 0.74), smoothstep(0.15, 0.6, p.y)), nube * 0.85);
	color = min(color, vec3(1.0));
	ALBEDO = color * color;
}
