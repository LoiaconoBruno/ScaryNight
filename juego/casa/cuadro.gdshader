shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

#include "res://juego/casa/comun.gdshaderinc"

// Un lienzo antiguo: el retrato, los hilos de la tela y las grietas del barniz.
uniform sampler2D lienzo : source_color, filter_linear_mipmap;
uniform vec2 trozo = vec2(0.0); // qué cuadro de la lámina
uniform vec2 partes = vec2(1.0);
uniform bool ovalado = false;

varying vec3 punto;
varying vec3 cara;

void vertex() {
	punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (ovalado && length(UV - 0.5) > 0.5) {
		discard;
	}
	vec3 color = texture(lienzo, (UV + trozo) / partes).rgb;
	vec2 p = UV * vec2(9.0, 12.0) + trozo * 13.0;
	float g = abs(ruido(p) - 0.5) + abs(ruido(p * 3.1) - 0.5) * 0.5;
	color *= 1.0 - 0.35 * smoothstep(0.05, 0.0, g);
	color *= 0.95 + 0.08 * sin(UV.x * 420.0) * sin(UV.y * 520.0);
	vec2 b = min(UV, 1.0 - UV);
	color *= mix(0.45, 1.0, smoothstep(0.0, 0.14, min(b.x, b.y)));
	ALBEDO = color;
	ROUGHNESS = 0.42;
	SPECULAR = 0.3;
	EMISSION = color * (luz_velas(punto - origen, cara) + 0.1);
}
