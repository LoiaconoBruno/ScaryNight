shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// El resplandor que rodea una llama o una bombilla: una mancha redonda que mira siempre a la cámara.
// El color va en COLOR. Con tiembla > 0 parpadea como una vela, cada una a su aire.
uniform float viva = 1.0;
uniform float tiembla = 0.0;

varying float fuerza;

void vertex() {
	vec3 sitio = MODEL_MATRIX[3].xyz;
	float ancho = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	// Se adelanta un poco: así no lo corta el mueble ni la pared que tiene detrás.
	MODELVIEW_MATRIX[3].xyz *= max(0.0, 1.0 - 0.35 * ancho / max(length(MODELVIEW_MATRIX[3].xyz), 0.01));
	VERTEX *= ancho;
	float fase = dot(sitio, vec3(7.1, 3.7, 5.3));
	float t = TIME + fase;
	fuerza = viva * mix(1.0, 0.84 + 0.1 * sin(t * 9.0) * sin(t * 5.3) + 0.08 * sin(t * 23.0), tiembla);
}

void fragment() {
	float lejos = length(UV - 0.5) * 2.0;
	float luz = pow(max(0.0, 1.0 - lejos), 2.6) + 0.35 * pow(max(0.0, 1.0 - lejos), 9.0);
	ALBEDO = COLOR.rgb * luz * fuerza;
	ALPHA = COLOR.a;
}
