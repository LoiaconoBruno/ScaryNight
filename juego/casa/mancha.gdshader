shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// El dibujo que deja en el suelo la luz de una ventana ojival, con sus barrotes.
uniform vec3 tono : source_color = vec3(0.5, 0.6, 1.0);
uniform float fuerza = 0.3;

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 2.0, UV.y); // y: 0 en la punta, 1 en la base
	float medio = p.y < 0.4 ? 0.92 * sqrt(max(p.y / 0.4, 0.0)) : 0.92;
	float dentro = smoothstep(0.0, 0.16, medio - abs(p.x)) * smoothstep(1.0, 0.9, p.y);
	float barras = smoothstep(0.02, 0.1, abs(p.x)) * smoothstep(0.012, 0.05, abs(p.y - 0.42)) * smoothstep(0.012, 0.05, abs(p.y - 0.72));
	vec2 v = vec2(p.x + p.y * 2.2, p.x - p.y * 2.2) * 2.4;
	vec2 plomo = min(fract(v), 1.0 - fract(v));
	float rombos = 0.7 + 0.3 * smoothstep(0.03, 0.14, min(plomo.x, plomo.y));
	ALBEDO = tono * dentro * barras * rombos * fuerza;
}
