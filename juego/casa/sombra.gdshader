shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;

// La sombra blanda que deja un mueble en el suelo donde se apoya.
void fragment() {
	vec2 q = max(abs(UV - 0.5) * 2.0 - 0.45, 0.0) / 0.55;
	float s = max(0.0, 1.0 - length(q));
	ALBEDO = vec3(0.02, 0.01, 0.05);
	ALPHA = s * s * 0.62;
}
