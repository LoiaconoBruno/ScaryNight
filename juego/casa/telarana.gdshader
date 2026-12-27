shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// Una telaraña de rincón. La esquina está en UV (0, 0).
void fragment() {
	vec2 p = UV;
	float a = atan(p.y, p.x) / (PI * 0.5);
	float radios = 6.0;
	float k = fract(a * radios) - 0.5;
	float comba = 1.0 + 0.16 * (0.25 - k * k) * 4.0;
	float r = length(p) * comba;
	float ancho = fwidth(r) + 0.004;
	float hilo = smoothstep(0.012 + ancho, 0.004, abs(fract(r * 6.0 + 0.5) - 0.5) / 6.0);
	float al_lado = abs(abs(k) - 0.5) / radios * length(p) * PI * 0.5;
	hilo = max(hilo, smoothstep(0.012 + ancho, 0.003, al_lado));
	float fin = 1.0 - smoothstep(0.86, 1.0, r);
	ALBEDO = vec3(0.78, 0.8, 0.95);
	ALPHA = hilo * fin * 0.42 * smoothstep(0.02, 0.1, length(p));
}
