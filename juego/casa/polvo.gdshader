shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// Motas que flotan por toda la sala. INSTANCE_CUSTOM: sitio (de 0 a 1) y prisa.
uniform vec3 caja = vec3(10.0, 4.0, 10.0);
uniform vec3 tono : source_color = vec3(0.7, 0.75, 1.0);
uniform float fuerza = 0.5;

varying float viva;

void vertex() {
	vec3 azar = INSTANCE_CUSTOM.xyz;
	float t = TIME * (0.25 + INSTANCE_CUSTOM.w * 0.5);
	vec3 p = fract(azar + vec3(t * 0.021, -t * 0.013, t * 0.017) * (0.5 + azar.yzx));
	p += 0.02 * vec3(sin(t * 1.3 + azar.x * 40.0), sin(t * 0.9 + azar.y * 40.0), cos(t * 1.1 + azar.z * 40.0));
	vec3 sitio = (p - vec3(0.5, 0.0, 1.0)) * caja;
	vec4 centro = VIEW_MATRIX * MODEL_MATRIX * vec4(sitio, 1.0);
	float lejos = -centro.z;
	float gordo = 0.012 + 0.016 * azar.z;
	MODELVIEW_MATRIX = mat4(1.0);
	VERTEX = centro.xyz + vec3(VERTEX.xy * gordo, 0.0);
	viva = smoothstep(0.4, 1.4, lejos) * (0.5 + 0.5 * sin(t * 2.0 + azar.x * 60.0)) * smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.9, p.y);
}

void fragment() {
	float l = max(0.0, 1.0 - length(UV - 0.5) * 2.0);
	ALBEDO = tono * l * l * viva * fuerza;
}
