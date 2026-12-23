extends Node
# Lee un JSON con fotos: modelos, cámara, luces y salida.
var cache := {}

func _ready() -> void:
	# Modo servidor: espera trabajos y se cierra solo tras 25 minutos sin uso.
	RenderingServer.render_loop_enabled = false
	Engine.max_fps = 20
	var base := ProjectSettings.globalize_path("res://")
	var ultimo := Time.get_ticks_msec()
	print("estudio abierto")
	while Time.get_ticks_msec() - ultimo < 1500000:
		if FileAccess.file_exists(base + "trabajo.json"):
			var fotos = JSON.parse_string(FileAccess.get_file_as_string(base + "trabajo.json"))
			DirAccess.remove_absolute(base + "trabajo.json"); cache.clear()
			var t := Time.get_ticks_msec(); var r := ""
			for f in fotos:
				await foto(f); r += "foto %s (%d ms)\n" % [f.salida.get_file(), Time.get_ticks_msec() - t]
			var h := FileAccess.open(base + "hecho.txt", FileAccess.WRITE); h.store_string(r); h.close()
			ultimo = Time.get_ticks_msec()
		await get_tree().create_timer(0.1).timeout
	get_tree().quit()

func v3(a) -> Vector3: return Vector3(a[0], a[1], a[2])
func col(h: String) -> Color: return Color(h)

func carga(ruta: String) -> Array:
	if not cache.has(ruta):
		var b := FileAccess.get_file_as_bytes(ruta); var n := b.decode_u32(0); var o := 4 + n
		var gs: Array = JSON.parse_string(b.slice(4, o).get_string_from_utf8()); var res := []
		for q in gs:
			var ar := []; ar.resize(Mesh.ARRAY_MAX)
			ar[Mesh.ARRAY_VERTEX] = b.slice(o + int(q.p[0]), o + int(q.p[0]) + int(q.p[1])).to_vector3_array()
			ar[Mesh.ARRAY_NORMAL] = b.slice(o + int(q.n[0]), o + int(q.n[0]) + int(q.n[1])).to_vector3_array()
			ar[Mesh.ARRAY_COLOR] = b.slice(o + int(q.c[0]), o + int(q.c[0]) + int(q.c[1])).to_color_array()
			ar[Mesh.ARRAY_INDEX] = b.slice(o + int(q.i[0]), o + int(q.i[0]) + int(q.i[1])).to_int32_array()
			var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); res.append([m, q.mat])
		cache[ruta] = res
	return cache[ruta]

func figura(o: Dictionary) -> Node3D:
	var r := Node3D.new()
	for q in carga(o.glb):
		var n := MeshInstance3D.new(); n.mesh = q[0]; r.add_child(n); var mt: Dictionary = q[1]
		var e: float = mt.get("e", 0.0) * o.get("luzpropia", 1.0); var a: float = mt.get("a", 1.0)
		if o.get("silueta", "") != "":
			var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = col(o.silueta); n.material_override = s
		elif o.get("arcilla", "") != "":
			if a < 0.99: n.visible = false
			var g := StandardMaterial3D.new(); g.albedo_color = col(o.arcilla); g.roughness = 0.82; g.rim_enabled = true; g.rim = 0.35; g.rim_tint = 0.4; n.material_override = g
		elif e > 0.0 or a < 0.99:
			n.material_override = brillo(e, a)
			if a < 0.99: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = mt.get("r", 0.62); m.metallic = mt.get("m", 0.0)
			m.rim_enabled = true; m.rim = o.get("borde", 0.35); m.rim_tint = 0.55; n.material_override = m
	return r

func brillo(e: float, a: float) -> ShaderMaterial:
	var s := Shader.new()
	s.code = "shader_type spatial;\n%s\nuniform float e; uniform float a;\nvoid fragment(){ALBEDO=COLOR.rgb; EMISSION=COLOR.rgb*e; ROUGHNESS=.5; %s}" % ["render_mode blend_mix, depth_prepass_alpha;" if a < 0.99 else "", "ALPHA=a;" if a < 0.99 else ""]
	var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("e", e); m.set_shader_parameter("a", a); return m

func plano(o: Dictionary) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(o.tam[0], o.tam[1]); n.mesh = q
	var s := Shader.new(); s.code = FileAccess.get_file_as_string("res://" + String(o.material))
	var m := ShaderMaterial.new(); m.shader = s; n.material_override = m
	for k in o.get("valores", {}): m.set_shader_parameter(k, o.valores[k])
	n.position = v3(o.pos); n.rotation_degrees = v3(o.get("giro", [0, 0, 0])); return n

func foto(f: Dictionary) -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(f.tam[0], f.tam[1]); sv.own_world_3d = true; sv.use_taa = f.get("taa", true); sv.msaa_3d = Viewport.MSAA_2X if sv.use_taa else Viewport.MSAA_4X
	sv.scaling_3d_scale = f.get("muestreo", 1.0)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.transparent_bg = f.get("transparente", false); sv.positional_shadow_atlas_size = 4096
	add_child(sv)
	var we := WorldEnvironment.new(); var en := Environment.new(); we.environment = en
	en.background_mode = Environment.BG_COLOR; en.background_color = col(f.get("fondo", "#5b4a7a"))
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = col(f.get("ambiente", "#8f82c4")); en.ambient_light_energy = f.get("ambiente_e", 0.55)
	en.tonemap_mode = Environment.TONE_MAPPER_AGX if f.get("tono", "agx") == "agx" else Environment.TONE_MAPPER_FILMIC
	en.tonemap_exposure = f.get("exposicion", 1.0); en.tonemap_white = f.get("blanco", 4.0)
	en.adjustment_enabled = true; en.adjustment_saturation = f.get("saturacion", 1.12); en.adjustment_contrast = f.get("contraste", 1.04)
	if f.get("ssao", true): en.ssao_enabled = true; en.ssao_radius = 0.35; en.ssao_intensity = 1.6
	if f.get("glow", true): en.glow_enabled = true; en.glow_intensity = f.get("glow_i", 0.5); en.glow_bloom = 0.02; en.glow_hdr_threshold = 1.05
	if f.has("niebla"): en.fog_enabled = true; en.fog_light_color = col(f.niebla[0]); en.fog_density = f.niebla[1]; en.fog_sky_affect = 0.0
	if f.has("volumen"): en.volumetric_fog_enabled = true; en.volumetric_fog_density = f.volumen[0]; en.volumetric_fog_albedo = col(f.volumen[1]); en.volumetric_fog_length = 24.0; en.volumetric_fog_ambient_inject = 0.0
	if f.get("transparente", false): en.background_mode = Environment.BG_CLEAR_COLOR
	sv.add_child(we)
	for l in f.get("luces", []):
		var n: Light3D
		match l.tipo:
			"sol": n = DirectionalLight3D.new(); n.light_angular_distance = l.get("blando", 4.0); n.directional_shadow_max_distance = 14.0; n.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			"punto": n = OmniLight3D.new(); n.omni_range = l.get("alcance", 6.0); n.light_size = l.get("blando", 0.15); n.omni_attenuation = l.get("caida", 1.0)
			"foco": n = SpotLight3D.new(); n.spot_range = l.get("alcance", 10.0); n.spot_angle = l.get("angulo", 30.0); n.light_size = l.get("blando", 0.1); n.spot_angle_attenuation = l.get("borde", 0.6); n.spot_attenuation = l.get("caida", 1.0)
		n.light_color = col(l.get("color", "#ffffff")); n.light_energy = l.get("e", 1.0); n.shadow_enabled = l.get("sombra", false); n.shadow_blur = l.get("difumina", 1.5); n.shadow_bias = 0.06; n.shadow_normal_bias = 2.6
		n.light_volumetric_fog_energy = l.get("humo", 1.0); n.light_specular = l.get("brillo", 0.5)
		sv.add_child(n)
		if l.has("pos"): n.position = v3(l.pos)
		if l.has("mira"): n.look_at_from_position(v3(l.get("pos", [0, 0, 0])), v3(l.mira), Vector3.UP if absf(v3(l.mira).x) + absf(v3(l.mira).z) > 0.01 else Vector3.RIGHT)
	for m in f.get("modelos", []):
		var n := figura(m); sv.add_child(n)
		n.position = v3(m.get("pos", [0, 0, 0])); n.rotation_degrees = v3(m.get("giro", [0, 0, 0])); n.scale = Vector3.ONE * float(m.get("escala", 1.0))
	for o in f.get("planos", []): sv.add_child(plano(o))
	if f.get("reflejos", false): en.ssr_enabled = true; en.ssr_max_steps = 48; en.ssr_fade_in = 0.1; en.ssr_fade_out = 1.6
	if f.has("suelo"):
		var s := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(60, 60); s.mesh = p; var sm := StandardMaterial3D.new(); sm.albedo_color = col(f.suelo); sm.roughness = 0.9; s.material_override = sm; sv.add_child(s)
	var c := Camera3D.new(); sv.add_child(c); c.fov = f.camara.get("fov", 26.0); c.look_at_from_position(v3(f.camara.pos), v3(f.camara.mira)); c.current = true
	if f.camara.has("ladeo"): c.rotate_object_local(Vector3.FORWARD, deg_to_rad(f.camara.ladeo))
	await get_tree().process_frame
	for i in f.get("cuadros", 22):
		RenderingServer.force_draw(false, 0.016)
	var img := sv.get_texture().get_image(); img.convert(Image.FORMAT_RGBA8)
	if f.has("final"): img.resize(f.final[0], f.final[1], Image.INTERPOLATE_LANCZOS)
	img.save_png(f.salida); print("foto ", f.salida); sv.queue_free(); await get_tree().process_frame
