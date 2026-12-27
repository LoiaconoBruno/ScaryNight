shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

#include "res://juego/casa/comun.gdshaderinc"

// Molduras, vigas, columnas y peldaños. Con veta 0 parece piedra o escayola.
uniform vec3 tono : source_color = vec3(0.3, 0.19, 0.35);
uniform float veta = 1.0;
uniform float aspero = 0.6;
uniform float metal = 0.0; // 1: oro viejo

varying vec3 punto;
varying vec3 cara;

void vertex() {
	punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 a = abs(cara);
	vec2 uv = a.y > 0.6 ? punto.xz : (a.x > a.z ? punto.zy : punto.xy);
	float hilo = ruido(vec2(uv.x * 3.0, uv.y * 30.0)) * 0.6 + ruido(uv * 5.0) * 0.4;
	float grano = ruido(uv * 7.0) * 0.5 + ruido(uv * 19.0) * 0.5;
	vec3 color = tono * mix(0.86 + grano * 0.26, 0.78 + hilo * 0.42, veta);
	color *= 0.9 + 0.16 * cara.y;
	ALBEDO = color;
	ROUGHNESS = aspero;
	SPECULAR = 0.35;
	vec3 luz = luz_velas(punto - origen, normalize(cara));
	vec3 rebote = reflect(normalize(punto - CAMERA_POSITION_WORLD), normalize(cara));
	float brillo = smoothstep(0.15, 0.95, sin(rebote.y * 5.0 + rebote.x * 2.0 + 0.7) * 0.5 + 0.5 * rebote.y + 0.25) * metal;
	EMISSION = color * (luz * (1.0 + brillo * 1.5) + vec3(0.17, 0.15, 0.26) * brillo);
}
