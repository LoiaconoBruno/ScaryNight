shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

#include "res://juego/casa/comun.gdshaderinc"

// Terciopelo: cortinas, doseles y telones. UV.y es la altura desde el bajo, en metros.
uniform vec3 tono : source_color = vec3(0.5, 0.1, 0.2);
uniform vec3 borde : source_color = vec3(0.8, 0.6, 0.3);
uniform float greca = 0.07; // alto de la cinta dorada; 0 la quita
uniform float dibujo = 0.35;

varying vec3 punto;
varying vec3 cara;

void vertex() {
	punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(cara) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 color = tono * (0.86 + 0.22 * ruido(UV * vec2(60.0, 9.0)));
	// Flores de lis tejidas en el mismo color.
	vec2 q = UV / 0.3;
	q.x += 0.5 * mod(floor(q.y), 2.0);
	vec2 c = fract(q) - 0.5;
	c.x = abs(c.x);
	float lis = min(length(c * vec2(2.4, 1.0) - vec2(0.0, 0.06)) - 0.2, min(length((c - vec2(0.15, 0.02)) * vec2(1.5, 1.0)) - 0.085, max(abs(c.y + 0.09) - 0.022, c.x - 0.16)));
	color *= 1.0 + dibujo * smoothstep(0.02, -0.02, lis);
	if (greca > 0.0) {
		float flecos = step(UV.y, greca * 0.75) * step(0.42, fract(UV.x * 42.0));
		float cinta = step(greca * 0.75, UV.y) * step(UV.y, greca * 1.7);
		float rombo = smoothstep(0.5, 0.42, abs(fract(UV.x * 9.0) - 0.5) + abs((UV.y - greca * 1.22) / greca) * 0.9);
		color = mix(color, borde * (0.75 + 0.35 * rombo), cinta);
		color = mix(color, borde * 0.7, flecos);
	}
	ALBEDO = color;
	ROUGHNESS = 1.0;
	float canto = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = color * (luz_velas(punto - origen, n) + vec3(0.42, 0.36, 0.55) * canto * canto * 0.55);
}
