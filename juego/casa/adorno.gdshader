shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

#include "res://juego/casa/comun.gdshaderinc"

// Figuras y muebles. El color va pintado en cada punto, y en su cuarto canal, lo
// áspero que es: así una figura entera se dibuja de una vez. Un cero brilla solo.
uniform vec3 contorno : source_color = vec3(0.45, 0.4, 0.75);
uniform float perfil = 0.16;
uniform float lustre = 0.5;
uniform vec3 llama = vec3(1.0); // tiñe lo que brilla solo
uniform float baila = 0.0; // metros que sube y baja lo que flota
uniform float aletea = 0.0; // para lo que vuela con dos tapas
uniform float prisa = 1.0;

varying vec3 de_velas;

void vertex() {
	if (baila > 0.0) {
		float fase = TIME * 1.7 * prisa + MODEL_MATRIX[3].x * 3.1 + MODEL_MATRIX[3].z * 1.7;
		VERTEX.y += (abs(VERTEX.x) - 0.06) * sin(fase * 4.0) * aletea + sin(fase) * baila;
		VERTEX.x += sin(fase * 0.6) * baila * 0.6;
	}
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = a_lineal(COLOR.rgb);
	}
	vec3 lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origen;
	vec3 cara = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	de_velas = luz_velas(lugar, cara);
}

void fragment() {
	float sola = 1.0 - step(0.02, COLOR.a);
	float aspero = max(COLOR.a, 0.06);
	float canto = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	canto *= canto * canto;
	// Lo pulido refleja una habitación inventada: el oro parece oro.
	vec3 rebote = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float brillo = smoothstep(0.15, 0.95, sin(rebote.y * 5.0 + rebote.x * 2.0 + 0.7) * 0.5 + 0.5 * rebote.y + 0.25);
	float pulido = max(0.0, 0.52 - aspero) * 2.0 * lustre;
	ALBEDO = COLOR.rgb * (1.0 - sola);
	ROUGHNESS = aspero;
	SPECULAR = 0.4;
	EMISSION = COLOR.rgb * (sola * llama + (1.0 - sola) * (de_velas * (1.0 + pulido * brillo * 1.5) + contorno * (canto * perfil + pulido * brillo * 0.45)));
}
