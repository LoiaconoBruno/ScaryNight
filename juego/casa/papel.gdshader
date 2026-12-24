shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

// Pared con zócalo de madera abajo y papel pintado antiguo arriba.
uniform vec3 fondo : source_color = vec3(0.25, 0.14, 0.36);
uniform vec3 dibujo : source_color = vec3(0.34, 0.2, 0.47);
uniform vec3 madera : source_color = vec3(0.24, 0.15, 0.27);
uniform float zocalo = 1.0;
uniform float grande = 0.62;

varying vec3 punto;
varying vec3 cara;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

float flor(vec2 q) {
	q.x = abs(q.x);
	float d = length(q * vec2(2.0, 1.0) - vec2(0.0, 0.12)) - 0.42;
	d = max(d, -(length(q * vec2(2.4, 1.1) - vec2(0.0, 0.16)) - 0.22));
	d = min(d, length((q - vec2(0.42, 0.0)) * vec2(1.0, 1.7)) - 0.2);
	d = min(d, length((q - vec2(0.27, -0.44)) * vec2(1.0, 2.2)) - 0.17);
	d = min(d, length(q - vec2(0.0, 0.72)) - 0.09);
	return min(d, length(q - vec2(0.0, -0.66)) - 0.13);
}

void vertex() {
	punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = abs((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = cara.x > 0.5 ? punto.zy : punto.xy;
	vec3 color;
	if (uv.y < zocalo) {
		vec2 q = vec2(fract(uv.x / 0.7) - 0.5, (uv.y - zocalo * 0.5) / 0.7);
		vec2 borde = abs(q) - vec2(0.33, zocalo * 0.36);
		float d = max(borde.x, borde.y);
		float hueco = smoothstep(0.012, 0.0, abs(d)) * 0.55 + smoothstep(0.0, -0.05, d) * 0.14;
		float veta = ruido(vec2(uv.x * 26.0, uv.y * 2.2)) * 0.22 + 0.86;
		color = madera * veta * (1.0 - hueco);
		color *= mix(0.55, 1.0, smoothstep(0.0, 0.16, uv.y));
	} else {
		vec2 celda = vec2(grande, grande * 1.3);
		vec2 g = uv / celda;
		g.y += mod(floor(g.x), 2.0) * 0.5;
		float d = flor((fract(g) - 0.5) * 2.0);
		float ancho = fwidth(d) + 0.02;
		float raya = smoothstep(0.03 + fwidth(g.x), 0.0, abs(fract(g.x) - 0.5) - 0.47) ;
		color = mix(fondo, dibujo, max(smoothstep(ancho, -ancho, d), raya * 0.0));
		float mancha = ruido(uv * 0.9 + 7.0) * ruido(uv * 2.7);
		color *= 1.0 - smoothstep(0.35, 0.8, mancha) * 0.26;
	}
	ALBEDO = color;
	ROUGHNESS = 0.95;
}
