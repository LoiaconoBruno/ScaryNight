extends Node
## Juega solo para probar la partida. Se activa con --robot=crear, unir o solo:
##   godot --headless -- --robot=solo --sala=2 --velocidad=6
## No forma parte del juego publicado.

var modo := ""
var torpe := 0.12
var _fichero := ""
var _sala_inicial := 0
var _hasta := 99
var _gente := 1
var _visto := ""
var _t := 0.0
var _limite := 600.0
var _principal: Node
var _espera := 0.0
var _hecho := {}
var _codigo := ""
var _mirador := ""
## Con --calma=1, las presentaciones van a la velocidad pedida y el reto, a esta.
var _calma := 0.0
var _prueba_pizza := false
var _dueno := -1
var _jugada := 0
var _rapido := 1.0
## Segundos de verdad que tarda en unirse quien llega tarde, y noches que se juegan seguidas.
var _tarde := 0.0
## En qué momento justo entra quien llega tarde: «reto», al empezar el de la sala; «cubos», en el
## dormitorio; «calle», en el final; «foto», cuando posan tras la caza.
var _llega_en := ""
var _noches := 1
## Canta con el micrófono en vez de con las teclas.
var _voz := false
## Llena la risa nada más empezar el reto, para ver solo cómo acaba.
var _de_golpe := false
var _estuve := Vector3.ZERO
var _mirar_en := 0.0
var _rodea_hasta := 0.0
var _lado := 1.0
## «Uno es el malo»: con caza=1 se juega a eso. malo=2 lo hace el segundo que entró;
## monstruo=remedios elige con quién.
var _caza := false
## Lo que tarda una persona en ver al monstruo y echar a correr.
const REFLEJOS := 0.45

var _malo := 0
var _monstruo := ""
var _camino: RefCounted
var _ruta := PackedVector2Array()
var _otra_ruta := 0.0
var _hacia := Vector3.INF
var _ultima_vez := Vector3.INF
var _contado := ""
var _salio := 0.0
var _salio_en := 0
## Los sitios del ala prohibida que ya ha mirado: solo sabe de las porciones que ha visto.
var _mirados: Dictionary[int, bool] = {}
var _meta := -1
var _huye_hasta := 0.0
var _otra_huida := 0.0
var _persigue := -1.0
var _persigue_a := 0.0
var _lo_noto := 0.0 # cuánto hace que tengo al monstruo encima
var _otra_luz := 0.0 # hasta entonces no merece la pena alumbrarle
var _alumbro_hasta := 0.0
## Los últimos pasos de una persecución, para saber por qué me han atrapado.
var _pasos := PackedStringArray()
var _otro_paso := 0.0
var _antes_en := Vector3.ZERO
## cebo=x,z: se queda ahí mirando venir al monstruo, para fotografiar lo que hace.
var _cebo := ""
var _acecha := false # el malo siempre sabe dónde hay alguien
var _corte := 0.0 # al cuarto jugador se le va internet en ese segundo
var _fantasma: ParSala
var _salta := 0.0 # quien creó la partida se salta cada sala tras esos segundos de reto
var _jugados := 0.0
var _pasada := 0.0
var _seva := 0.0 # quien hace de malo se marcha en ese segundo
var _queda := false # al acabar no cierra el juego: se queda mirando la pantalla del final
var _llamados := ""
var _manso := "" # el malo no atrapa a nadie: se planta en una salida, «fondo» o «camerino»
## Pasa las frases con Intro en cuanto salen.
var _con_prisa := false
var _otro_intro := 0.0
## vuelve=0-32: vuelve a la sala de espera desde cada sala y cada momento, y mira que todo quede limpio.
var _vuelve := false
var _vueltas := 0
var _vueltas_hasta := 32
var _estuve_dentro := false


func _ready() -> void:
	name = "Robot"
	_principal = get_parent()
	var opciones := {}
	var trozos := OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		trozos = PackedStringArray(str(JavaScriptBridge.eval("location.search.slice(1)", true)).split("&"))
	for trozo in trozos:
		var par := trozo.trim_prefix("--").split("=")
		opciones[par[0]] = par[1] if par.size() > 1 else "1"
	modo = opciones.get("robot", "")
	if opciones.has("nombre"):
		_principal.menu._mi_nombre.text = str(opciones.nombre).uri_decode()
	if opciones.has("propina"):
		Propina.enlace = "https://ejemplo.test/pizza"
		_principal.menu.inicio("")
	if opciones.has("poses"):
		_ensenar_poses.call_deferred(opciones.poses)
	if opciones.has("mapa"):
		_mirar_mapa.call_deferred()
	if opciones.has("vistas"):
		var fotografo: Node = load("res://juego/pruebas/fotografo.gd").new()
		fotografo.principal = _principal
		fotografo.vistas = opciones.vistas
		fotografo.con_gente = opciones.has("gente")
		fotografo.linternas = opciones.has("linternas")
		fotografo.foco = opciones.get("foco", "")
		add_child(fotografo)
		modo = ""
	if modo == "":
		set_process(false)
		return
	torpe = float(opciones.get("torpe", "0.12"))
	_prueba_pizza = opciones.has("pizza")
	if opciones.has("compas"):
		_medir_compas()
	if opciones.has("peso"):
		_medir_peso(opciones.peso)
	_fichero = opciones.get("fichero", "")
	_sala_inicial = int(opciones.get("empieza", "0"))
	_hasta = int(opciones.get("hasta", "99"))
	_gente = int(opciones.get("gente", "1"))
	_limite = float(opciones.get("limite", "600"))
	_codigo = opciones.get("codigo", "")
	_tarde = float(opciones.get("tarde", "0"))
	_llega_en = opciones.get("llega", "")
	_noches = int(opciones.get("noches", "1"))
	_voz = opciones.has("voz")
	if opciones.has("bonito"):
		Ajustes.poner("graficos", 1)
	_de_golpe = opciones.has("degolpe")
	_caza = opciones.has("caza")
	_malo = int(opciones.get("malo", "0"))
	_cebo = opciones.get("cebo", "")
	_acecha = opciones.has("acecha")
	_seva = float(opciones.get("seva", "0"))
	_salta = float(opciones.get("salta", "0"))
	_corte = float(opciones.get("corte", "0"))
	_queda = opciones.has("queda")
	_manso = opciones.get("manso", "")
	_monstruo = opciones.get("monstruo", "")
	_con_prisa = opciones.has("prisa")
	_vuelve = opciones.has("vuelve")
	if _vuelve:
		var tramo: PackedStringArray = str(opciones.vuelve).split("-")
		_vueltas = int(tramo[0])
		_vueltas_hasta = int(tramo[1])
	_mirador = opciones.get("camara", "")
	_rapido = float(opciones.get("velocidad", "1"))
	_calma = float(opciones.get("calma", "0"))
	Engine.time_scale = _rapido
	# Lo que se ve de los demás llega con un par de imágenes de retraso. Si el juego va al triple
	# hacen falta el triple de imágenes, o el que persigue atrapa a dos metros.
	Engine.max_fps = int(opciones.get("cuadros", "60"))
	Engine.max_physics_steps_per_frame = 64
	if opciones.has("cada"):
		_pedir_fotos(float(opciones.cada), opciones.get("fase", ""))
	seed(int(opciones.get("semilla", "1")))
	Red.salido.connect(func(texto: String) -> void:
		diga("SALIDO " + texto)
		if _vuelve:
			get_tree().quit(0))
	Red.entrado.connect(func() -> void:
		diga("DENTRO %s" % Red.codigo)
		if modo == "crear" and _fichero != "":
			var archivo := FileAccess.open(_fichero, FileAccess.WRITE)
			archivo.store_string(Red.codigo)
			archivo.close())
	match modo:
		"solo": Red.solo.call_deferred()
		"crear": Red.crear.call_deferred()
		"unir": _unirse()


# Pide una foto cada pocos segundos de juego. Las hace navegador.mjs al leer «FOTO».
func _pedir_fotos(cada: float, fase: String) -> void:
	var n := 0
	while true:
		await get_tree().create_timer(cada).timeout
		var p: Partida = _principal.partida
		if p and (fase == "" or Partida.Fase.keys()[p.fase] == fase):
			n += 1
			if ";" in _mirador:
				_poner_mirador(p, n)
				await get_tree().create_timer(0.3, true, false, true).timeout
			diga("FOTO %d-%02d" % [p.sala, n])


# Cada segundo escribe la diferencia entre el reloj del reto y la música que suena.
func _medir_compas() -> void:
	while true:
		await get_tree().create_timer(1.0).timeout
		var p: Partida = _principal.partida
		var altavoz: AudioStreamPlayer = Sonido._musicas[Sonido._turno]
		var reloj: float = p.reto.get("_tiempo") if p and p.reto.get("_suena") else -1.0
		diga("COMPAS %s sonando=%s posicion=%.3f reloj=%.3f error=%.0f ms · retraso %.0f ms · %d imágenes/s" % [Sonido._sonando, altavoz.playing, altavoz.get_playback_position(), reloj, (altavoz.get_playback_position() - reloj) * 1000.0, AudioServer.get_output_latency() * 1000.0, Engine.get_frames_per_second()])


# Quita cosas de una en una y mide cuánto tarda cada imagen: así se ve qué es lo que pesa.
# peso=1 las prueba todas; peso=total solo mide la imagen entera; peso=luces busca las que lleven esa palabra.
func _medir_peso(cuales: String) -> void:
	await get_tree().create_timer(5.0).timeout
	var luces := _principal.find_children("*", "Light3D", true, false)
	var con_sombra := luces.filter(func(l: Light3D) -> bool: return l.shadow_enabled)
	var mallas := _principal.find_children("*", "MeshInstance3D", true, false)
	var pintadas := mallas.filter(func(m: MeshInstance3D) -> bool: return m.material_override is ShaderMaterial)
	var pinturas := pintadas.map(func(m: MeshInstance3D) -> Material: return m.material_override)
	var figuras := mallas.filter(func(m: MeshInstance3D) -> bool: return m.mesh is ArrayMesh)
	var obras := pintadas.filter(func(m: MeshInstance3D) -> bool: return m.mesh is ArrayMesh and m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	var lisa := StandardMaterial3D.new()
	var escala := get_viewport().scaling_3d_scale
	var gente := _principal.find_children("*", "Jugador", true, false)
	var pruebas := {
		"todo": func(_no: bool) -> void: pass,
		"sin sombras": func(no: bool) -> void:
			for l: Light3D in con_sombra: l.shadow_enabled = not no,
		"sin sombra de linterna": func(no: bool) -> void:
			for l: Light3D in con_sombra: l.shadow_enabled = not no or not l is SpotLight3D,
		"sin sombra de lámpara": func(no: bool) -> void:
			for l: Light3D in con_sombra: l.shadow_enabled = not no or l is SpotLight3D,
		"molduras sin sombra": func(no: bool) -> void:
			for m: MeshInstance3D in obras: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if no else GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
		"sin la calle": func(no: bool) -> void:
			for c: Node3D in _principal.find_children("Calle", "", true, false): c.visible = not no,
		"sin jugadores": func(no: bool) -> void:
			for g: Node3D in gente: g.visible = not no,
		"sin luces": func(no: bool) -> void:
			for l: Light3D in luces: l.visible = not no,
		"sin dibujo en paredes": func(no: bool) -> void:
			for i in pintadas.size(): pintadas[i].material_override = lisa if no else pinturas[i],
		"sin figuras": func(no: bool) -> void:
			for m: MeshInstance3D in figuras: m.visible = not no,
		"a media resolución": func(no: bool) -> void: get_viewport().scaling_3d_scale = escala * (0.5 if no else 1.0),
		"sin nada en 3D": func(no: bool) -> void: get_viewport().disable_3d = no,
	}
	diga("PESO %d luces, %d con sombra, %d mallas, %d figuras · escala %.2f · ventana %s" % [luces.size(), con_sombra.size(), mallas.size(), figuras.size(), escala, get_viewport().get_visible_rect().size])
	# Cada cosa se compara con la imagen entera de justo antes y justo después: el Mac no va siempre igual de rápido.
	await get_tree().create_timer(8.0).timeout # la gráfica tarda en ponerse a su velocidad
	var entera := await _ritmo()
	if cuales == "total":
		diga("PESO total: %.2f ms por imagen" % [(entera + await _ritmo() + await _ritmo() + await _ritmo()) / 4.0])
	for nombre: String in pruebas:
		if cuales != "1" and not nombre.contains(cuales):
			continue
		pruebas[nombre].call(true)
		var sin_ella := await _ritmo()
		var pintado := "%d dibujos · %d mil triángulos" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000]
		pruebas[nombre].call(false)
		var luego := await _ritmo()
		diga("PESO %s: %.1f ms por imagen · quita %.1f · %s" % [nombre, sin_ella, (entera + luego) * 0.5 - sin_ella, pintado])
		entera = luego
	diga("PESO fin")


# Milisegundos por imagen durante un rato corto. Sin freno solo si la página lleva cuadros=0.
func _ritmo() -> float:
	await get_tree().create_timer(0.3).timeout
	var desde := Time.get_ticks_usec()
	var antes := Engine.get_frames_drawn()
	await get_tree().create_timer(1.0).timeout
	return (Time.get_ticks_usec() - desde) / 1000.0 / maxi(Engine.get_frames_drawn() - antes, 1)


# Todas las posturas de una figura, en dos filas, para mirarlas en una foto.
func _ensenar_poses(cual: String) -> void:
	_principal.menu.esconder()
	var fondo := Node3D.new()
	add_child(fondo)
	var mundo := WorldEnvironment.new()
	mundo.environment = Environment.new()
	mundo.environment.background_mode = Environment.BG_COLOR
	mundo.environment.background_color = Color("8a7aa8")
	mundo.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mundo.environment.ambient_light_color = Color.WHITE
	mundo.environment.ambient_light_energy = 0.7
	fondo.add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-40, 25, 0)
	fondo.add_child(sol)
	var total: int = Muneco.Pose.size()
	for i in total:
		var figura := Muneco.new()
		fondo.add_child(figura)
		figura.cargar(cual)
		figura.position = Vector3((i % 10 - 4.5) * 1.75, 2.6 if i < 10 else 0.0, 0)
		figura.pose = i as Muneco.Pose
		var letra := Label3D.new()
		letra.text = Muneco.Pose.keys()[i]
		letra.position = figura.position + Vector3(0, -0.15, 0.6)
		letra.font_size = 40
		fondo.add_child(letra)
	var ojo := Camera3D.new()
	ojo.fov = 30.0
	fondo.add_child(ojo)
	ojo.position = Vector3(0, 2.4, 18.5)
	ojo.make_current()


# El ala prohibida vista desde arriba: comprueba que se llega a todo y que nada queda encerrado.
func _mirar_mapa() -> void:
	Red.solo()
	await get_tree().process_frame
	var p: Partida = _principal.partida
	p._ir_a(Partida.CAZA)
	for i in 4:
		await get_tree().physics_frame
	var camino: RefCounted = load("res://juego/pruebas/camino.gd").new()
	camino.levantar(p.reto)
	var desde := Vector3(0, 0, -2.0)
	var vistas: Dictionary = camino.alcanzables(desde)
	var marcas := {}
	var espacio := p.get_world_3d().direct_space_state
	for i in Caza.SITIOS.size():
		var sitio: Vector3 = Caza.SITIOS[i]
		marcas[camino.casilla(sitio)] = String.chr(65 + i)
		var cerca := 99.0
		var tapado := 0
		for c: Vector2i in vistas:
			var ojos: Vector3 = camino.punto(c) + Vector3.UP * Jugador.OJOS
			var d := ojos.distance_to(sitio)
			if d < Jugador.ALCANCE:
				if espacio.intersect_ray(PhysicsRayQueryParameters3D.create(ojos, sitio, 1)).is_empty():
					cerca = minf(cerca, d)
				else:
					tapado += 1
		var dentro := not espacio.intersect_point(_en_punto(sitio)).is_empty()
		diga("%s %s: a %.2f de los ojos · desde la entrada %.1f m%s" % [String.chr(65 + i), sitio, cerca, camino.distancia(desde, sitio), " · DENTRO DE UN MUEBLE" if dentro else ""])
	print(camino.dibujo(desde, marcas))
	diga("entrada → salida %.1f m · casillas %d" % [camino.distancia(desde, Vector3(0, 0, -22.4)), vistas.size()])
	get_tree().quit()


func _en_punto(donde: Vector3) -> PhysicsPointQueryParameters3D:
	var consulta := PhysicsPointQueryParameters3D.new()
	consulta.position = donde
	consulta.collision_mask = 1
	return consulta


func diga(frase: String) -> void:
	print("[%s %.1f] %s" % [modo, _t, frase])


func _unirse() -> void:
	if _codigo != "":
		Red.unirse(_codigo)
		return
	while not FileAccess.file_exists(_fichero):
		await get_tree().create_timer(0.2, true, false, true).timeout
	await get_tree().create_timer(0.3 + _tarde, true, false, true).timeout
	while _llega_en and _tarde > 0.0 and not FileAccess.file_exists(_fichero + ".ya"):
		await get_tree().create_timer(0.1, true, false, true).timeout
	Red.unirse(FileAccess.get_file_as_string(_fichero))
	while _tarde > 0.0:
		await get_tree().create_timer(2.0, true, false, true).timeout
		_contar_sitios()


func _contar_sitios() -> void:
	var p: Partida = _principal.partida
	if p and p.reto:
		diga("SITIOS sala %d fase %s: %s" % [p.sala, Partida.Fase.keys()[p.fase], ", ".join(p.jugadores().map(func(j: Jugador) -> String: return "%s %.1f" % [j.nombre(), j.global_position.z - p.reto.position.z]))])


func _process(delta: float) -> void:
	_t += delta
	var p: Partida = _principal.partida
	if _t > _limite:
		diga("LIMITE sala=%s fase=%s risa=%.0f" % [p.sala if p else -1, p.fase if p else -1, p.risa if p else -1.0])
		get_tree().quit(2)
		return
	if not p:
		return
	if _seva > 0.0 and _t > _seva and p.sala == Partida.CAZA and (p.reto as Caza).soy_malo():
		diga("LIMITE el monstruo se marcha")
		get_tree().quit(2)
		return
	# Con «seva=-1», la última visita libre se marcha y deja a la otra colgada.
	if _seva < 0.0 and p.sala == Partida.CAZA:
		var c := p.reto as Caza
		if c._corre and not c.soy_malo() and c._colgados.size() == 1 and not c._colgados.has(p.yo().id):
			diga("LIMITE me voy y dejo a alguien en el perchero")
			get_tree().quit(2)
			return
	var ahora := "sala %d fase %s" % [p.sala, Partida.Fase.keys()[p.fase]]
	if ahora != _visto:
		_visto = ahora
		_hecho.clear()
		if _calma > 0.0:
			Engine.time_scale = _calma if p.fase == Partida.Fase.JUEGO else _rapido
		diga("%s · %d jugadores · risa %.0f · pizza %d %.0f°" % [ahora, p.jugadores().size(), p.risa, p.pizza.lleva, p.pizza.grados])
	if p.fase != Partida.Fase.ESPERA and una_vez("cartel"):
		_mirar_cartel(p)
	if p.sala == Partida.CAZA:
		_contar_caza(p, p.reto as Caza)
	if _vuelve:
		if una_vez("vuelta"):
			_dar_la_vuelta(p)
	_mirar_llegada(p)
	if _corte > 0.0 and _t > _corte and p.jugadores().size() == 4 and p.yo().puesto == 3 and una_vez("corte"):
		# El servidor no se entera: su sitio sigue ocupado hasta que lo da por perdido.
		diga("CORTE a mitad de la sala %d" % p.sala)
		_fantasma = Red._par
		Red._al_cortarse()
		return
	if _salta > 0.0 and p.sala != Partida.CAZA:
		_probar_salto(p, delta)
	if (p.sala > _hasta and p.sala != Partida.CAZA) or p.sala == 6 and p.reto.get("acabado"):
		if not una_vez("fin"):
			return
		_noches -= 1
		diga("FIN " + str(p.titulos))
		if _noches > 0:
			await get_tree().create_timer(3.0).timeout
			if p.manda():
				pulsar("empezar")
			return
		set_process(false)
		await get_tree().create_timer(1.0).timeout
		if not _queda:
			get_tree().quit(0)
		return
	_jugar(p, delta)


# Deja a medias cada sala en cada momento y comprueba que se vuelve a la puerta sin rastros.
# Manda quien creó la partida; los demás solo miran cómo les queda la pantalla.
func _dar_la_vuelta(p: Partida) -> void:
	var cual := _vueltas / 4
	if p.fase == Partida.Fase.ESPERA:
		if _estuve_dentro:
			await get_tree().create_timer(1.2).timeout
			_mirar_limpio(p)
		_estuve_dentro = false
		if not p.manda():
			return
		await get_tree().create_timer(1.8).timeout
		if _vueltas == _vueltas_hasta:
			diga("FIN de las vueltas")
			await get_tree().create_timer(1.0).timeout
			get_tree().quit(0)
		elif p.jugadores().size() < _gente:
			_hecho.erase("vuelta")
		else:
			p.elegir(cual == 7, 0)
			p.empezar_en(cual if cual < 7 else 0)
		return
	_estuve_dentro = true
	if not p.manda():
		return
	# El teatro y la caza no tienen puerta siguiente: ahí se vuelve desde lo último que tengan.
	var toca: Partida.Fase = [Partida.Fase.PRESENTACION, Partida.Fase.JUEGO, Partida.Fase.RISA, Partida.Fase.LLEGADA][_vueltas % 4]
	if cual == 7 and _vueltas % 4 > 1:
		toca = Partida.Fase.JUEGO
	elif cual == 6 and toca == Partida.Fase.LLEGADA:
		toca = Partida.Fase.RISA
	var antes := _vueltas
	if p.fase == toca:
		await get_tree().create_timer(randf_range(0.0, 7.0)).timeout
		if p.fase == toca and _vueltas == antes:
			_vueltas += 1
			diga("VUELTA %d: a la puerta desde la sala %d, fase %s" % [_vueltas, p.sala, Partida.Fase.keys()[p.fase]])
			p.otra_vez()
	elif p.fase == Partida.Fase.JUEGO:
		await get_tree().create_timer(randf_range(0.2, 2.0)).timeout
		p.saltar_sala()


# Lo que encuentra quien llega a mitad del baile o de la ronda de los cubos.
func _mirar_llegada(p: Partida) -> void:
	if _llega_en == "calle" and p.sala == 6 and p.reto.get("_ventana"):
		if p.manda() and una_vez("calle"):
			FileAccess.open(_fichero + ".ya", FileAccess.WRITE).store_string("ya")
		for alguien in p.jugadores():
			if alguien.position.y < -0.6 and una_vez("cae%d" % alguien.id):
				diga("FALLO %s se cae al vacío en la calle" % alguien.nombre())
	if _llega_en == "calle" and p.sala == 6 and p.reto.get("acabado") and una_vez("calle al final"):
		diga("CALLE %s" % ("abierta" if p.reto.get("_ventana") else "FALLO cerrada"))
	if _llega_en == "foto" and p.sala == Partida.CAZA and p.reto.get("_acabado"):
		if p.manda() and una_vez("foto"):
			FileAccess.open(_fichero + ".ya", FileAccess.WRITE).store_string("ya")
		elif p.reto.get("malo") == 0 and una_vez("foto tarde"):
			await get_tree().create_timer(0.8).timeout
			var fuera := p.yo().global_position.z > p.reto.global_position.z + 2.0
			diga("FOTO %s, %s" % ["fuera de cuadro" if fuera else "FALLO salgo en medio", "quieto" if p.yo().control == Jugador.Mando.NADA else "FALLO suelto"])
	if p.fase != Partida.Fase.JUEGO:
		return
	var son := p.jugadores().size()
	if _llega_en == "reto" and p.manda() and una_vez("reto"):
		FileAccess.open(_fichero + ".ya", FileAccess.WRITE).store_string("ya")
	if _tarde > 0.0 and not p.manda() and p.sala in [0, 1, 4, 5] and una_vez("musica"):
		await get_tree().create_timer(1.0).timeout
		var toca := "vestibulo" if p.sala == 0 else p.reto.musica_previa
		diga("MUSICA %s%s · luz %.2f" % ["" if Sonido._sonando == toca else "FALLO tocaba %s y suena " % toca, Sonido._sonando, p._entorno.ambient_light_energy / float(p.reto.ambiente[1])])
	if p.sala == 5 and p.reto.get("_acto") == "cubos" and not p.reto.get("_hallado") and una_vez("cubos%d" % son):
		if _llega_en == "cubos" and p.manda() and son == 1:
			FileAccess.open(_fichero + ".ya", FileAccess.WRITE).store_string("ya")
		await get_tree().create_timer(1.5).timeout
		# Con el ordenador atascado, un solo tirón se come ese segundo y medio: se dan unas imágenes más de margen.
		for i in 12:
			await get_tree().process_frame
		if is_instance_valid(p) and p.sala == 5 and p.reto.get("_acto") == "cubos" and not p.reto.get("_hallado") and son == p.jugadores().size():
			var sin_cubo := p.jugadores().filter(func(j: Jugador) -> bool: return not is_instance_valid(j.figura._sombrero))
			diga("CUBOS: %d figuras falsas, %s" % [p.reto.get("_falsos").size(), "todos con cubo" if sin_cubo.is_empty() else "FALLO %d jugadores sin cubo" % sin_cubo.size()])
	elif p.sala == 3 and una_vez("pista%d" % son):
		await get_tree().create_timer(1.0).timeout
		if is_instance_valid(p) and p.sala == 3:
			diga("PISTA " + ", ".join(p.jugadores().map(func(j: Jugador) -> String: return "%s %.2f" % [j.nombre(), j.position.x])))


# Tras saltarse una sala, lo que quedaba de ella tiene que callarse en todas las pantallas.
func _probar_salto(p: Partida, delta: float) -> void:
	if p.fase == Partida.Fase.JUEGO:
		_jugados += delta
		if _jugados > _salta and p.manda() and una_vez("salto%d" % p.sala):
			diga("SALTO de la sala %d a los %.0f s" % [p.sala, _jugados])
			p.saltar_sala()
		return
	if p.fase == Partida.Fase.RISA and _jugados > 0.0:
		if p.sala == 6 and p.pizza.en_juego and p.reto.monstruo.visible and _pasada > 1.0 and una_vez("caja"):
			diga("FALLO la pizza sigue en juego después de saltarse el teatro")
		_pasada += delta
		if p.reto.get("_suena") == true and una_vez("suena%d" % p.sala):
			diga("FALLO la canción sigue después de saltarse la sala %d" % p.sala)
		if p.reto.get("_tira") != null and is_instance_valid(p.reto.get("_tira")) and p.sala == 6 and una_vez("tira"):
			diga("FALLO el concurso sigue después de saltárselo")
	elif p.fase != Partida.Fase.RISA:
		_jugados = 0.0
		_pasada = 0.0


func _mirar_limpio(p: Partida) -> void:
	var mal: Array[String] = []
	var m := p.marcador
	if p.fase != Partida.Fase.ESPERA or p.sala != 0:
		mal.append("no se está en la sala de espera")
	if p.find_children("*", "Reto", false, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).size() != 1:
		mal.append("queda alguna sala vieja")
	if m._velo.color.a > 0.01 or m._parpados[0].offset_bottom > 1.0:
		mal.append("la pantalla sigue tapada")
	if m._voz.visible or m._cuenta.text != "" or m._risa.visible or m._premios.modulate.a > 0.01 or m._grito.modulate.a > 0.01 or m._titulo.modulate.a > 0.01:
		mal.append("quedan letras en pantalla")
	if not is_equal_approx(p._entorno.ambient_light_energy, p.reto.ambiente[1]) or not is_equal_approx(p._entorno.fog_density, p.reto.ambiente[3]):
		mal.append("la luz no es la de la sala de espera")
	if p.pizza.visible or p.pizza.lleva != 0:
		mal.append("queda una pizza")
	for alguien in p.jugadores():
		if alguien.convertido != "" or alguien.es_malo or alguien.clavado or alguien.ritmo != 1.0 or is_instance_valid(alguien.figura._sombrero) or alguien.figura.pose != Muneco.Pose.NINGUNA:
			mal.append("%s no ha vuelto a ser como siempre" % alguien.nombre())
	var mio := p.yo()
	if mio.control != Jugador.Mando.LIBRE or mio._camara_fija or not mio.manos.visible or mio.figura.visible or mio.global_position.z > 6.0 or mio.global_position.z < -8.0:
		mal.append("no puedo andar como siempre (control %s, sitio %s)" % [mio.control, mio.global_position])
	for falla in mal:
		diga("FALLO después de volver: " + falla)


# El código de la partida solo se enseña en la sala de espera.
func _mirar_cartel(p: Partida) -> void:
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(p) and p.fase != Partida.Fase.ESPERA:
		for nodo in p.marcador.capa.get_children():
			if nodo.is_queued_for_deletion():
				continue
			for letras: Label in nodo.find_children("*", "Label", true, false):
				if letras.text == "Código de la partida":
					push_error("El cartel de la sala de espera sigue puesto en la sala %d" % p.sala)


func pulsar(accion: String, segundos := 0.12) -> void:
	var evento := InputEventAction.new()
	evento.action = accion
	evento.pressed = true
	Input.parse_input_event(evento)
	await get_tree().create_timer(segundos).timeout
	var fin := InputEventAction.new()
	fin.action = accion
	Input.parse_input_event(fin)


func una_vez(clave: Variant) -> bool:
	if _hecho.has(clave):
		return false
	_hecho[clave] = true
	return true


func ir(p: Partida, donde: Vector3, cerca := 0.4) -> bool:
	var mio := p.yo()
	var hasta := donde - mio.global_position
	hasta.y = 0
	if hasta.length() < cerca:
		Input.action_release("adelante")
		return true
	mio.giro = atan2(-hasta.x, -hasta.z)
	# Si lleva un rato sin avanzar, es que hay un mueble: lo rodea.
	if _t > _mirar_en:
		if mio.global_position.distance_to(_estuve) < 0.5:
			_rodea_hasta = _t + 0.9
			_lado = -_lado
		_estuve = mio.global_position
		_mirar_en = _t + 0.8
	if _t < _rodea_hasta:
		mio.giro += _lado * 1.35
	Input.action_press("adelante")
	return false


# Se aparta sin dejar de mirar al frente.
func de_lado(mio: Jugador, x: float) -> void:
	var falta := x - mio.global_position.x
	Input.action_release("izquierda")
	Input.action_release("derecha")
	if absf(falta) > 0.12:
		Input.action_press("derecha" if falta > 0 else "izquierda")


# Cámara suelta para las fotos: x,y,z,giro,inclinación dentro de la sala. Con varias separadas por «;», cambia en cada foto.
func _poner_mirador(p: Partida, turno := 0) -> void:
	var sitios := _mirador.split(";")
	var n := sitios[turno % sitios.size()].split_floats(",")
	var camara := p.reto.get_node_or_null("Mirador") as Camera3D
	if not camara:
		camara = Camera3D.new()
		camara.name = "Mirador"
		p.reto.add_child(camara)
	camara.position = Vector3(n[0], n[1], n[2])
	camara.rotation_degrees = Vector3(n[4], n[3], 0)
	camara.fov = n[5] if n.size() > 5 else 74.0
	camara.make_current()
	p.yo().figura.visible = true
	p.yo().manos.scale = Vector3.ONE * 0.001 # desde fuera ya se ven las de la figura


# En pantalla nunca puede haber más de dos manos mías, ni salir a la vez las mías y las de mi figura.
func _mirar_manos(mio: Jugador) -> void:
	if not mio.manos or not mio.manos.visible:
		return
	if mio.manos.cuantas() > 2 and una_vez("manos"):
		diga("FALLO se ven %d manos (pizza %s, linterna %s)" % [mio.manos.cuantas(), mio.lleva_pizza(), mio.linterna])
	if mio.figura.visible and _mirador == "" and una_vez("manos y figura"):
		diga("FALLO se ven mis manos y también mi figura")


func _jugar(p: Partida, delta: float) -> void:
	var mio := p.yo()
	p.marcador._raton.modulate.a = 0.0
	if _mirador != "" and una_vez("mirador"):
		_poner_mirador(p)
	var nombres := ", ".join(p.jugadores().map(func(j: Jugador) -> String: return "%s de %s" % [j.nombre(), j.personaje().id]))
	if nombres != _llamados:
		_llamados = nombres
		diga("SE LLAMAN " + nombres)
	_mirar_manos(mio)
	if _con_prisa and p.manda() and p.fase != Partida.Fase.ESPERA and _t > _otro_intro:
		_otro_intro = _t + 0.4
		pulsar("empezar", 0.05)
	_espera -= delta
	match p.fase:
		Partida.Fase.ESPERA:
			if _caza and _noches <= 0 and una_vez("fin de la caza"):
				diga("FIN de vuelta en la puerta: %s · malo %d · figuras %s" % [p.de_caza, p.malo, ", ".join(p.jugadores().map(func(j: Jugador) -> String: return "%s%s%s" % [j.nombre(), "" if j.visible else " (no se ve)", " de " + j.convertido if j.convertido else ""]))])
				await get_tree().create_timer(1.0).timeout
				get_tree().quit(0)
			elif _vuelve:
				pass
			elif _noches > 0 and p.manda() and p.jugadores().size() >= _gente and una_vez("empezar"):
				await get_tree().create_timer(1.0).timeout
				if _caza:
					_elegir_caza(p)
				elif _sala_inicial > 0:
					p.empezar_en(_sala_inicial)
				else:
					pulsar("empezar")
		Partida.Fase.LLEGADA:
			var meta := p.reto.position + Vector3(mio.puesto * 0.4 - 0.6, 0, -1.6)
			if mio.global_position.z > p.reto.position.z + 0.6:
				meta = p.reto.position + Vector3(0, 0, -0.6) if absf(mio.global_position.x) < 0.5 else Vector3(0, 0, minf(mio.global_position.z, p.reto.position.z + 1.6))
			ir(p, meta)
		Partida.Fase.JUEGO when _de_golpe:
			if p.manda() and una_vez("de golpe"):
				p.sumar(100.0)
		Partida.Fase.PRESENTACION, Partida.Fase.JUEGO:
			Input.action_release("adelante") if p.fase == Partida.Fase.PRESENTACION else null
			if has_method("_sala_%d" % p.sala):
				call("_sala_%d" % p.sala, p, mio)
		_:
			if p.sala == 6 and mio.control == Jugador.Mando.LIBRE and p.reto._telon_fondo[0].scale.x < 0.5:
				ir(p, p.reto.position + Vector3(0.0 if mio.global_position.z > p.reto.position.z - 18.5 else mio.puesto - 1.5, 0, -21.0 if absf(mio.global_position.x) < 0.5 or mio.global_position.z < p.reto.position.z - 18.5 else mio.global_position.z - p.reto.position.z), 0.4)
			else:
				Input.action_release("adelante")


# Quien la lleva la lanza, la pasa o la deja; cada cambio de manos queda escrito.
func _malabares(p: Partida, mio: Jugador) -> void:
	if p.pizza.lleva != _dueno:
		_dueno = p.pizza.lleva
		if p.manda():
			diga("PIZZA la tiene %s · altura %.2f" % [p.nombre_de(_dueno), p.pizza.global_position.y])
	if _espera > 0.0:
		return
	var otros := p.jugadores().filter(func(j: Jugador) -> bool: return j != mio)
	var otro: Jugador = otros[0]
	var lejos := mio.global_position.distance_to(otro.global_position)
	if mio.lleva_pizza():
		if _jugada % 3 == 0 and lejos < 3.0:
			if ir(p, otro.global_position + (mio.global_position - otro.global_position).normalized() * 4.0, 0.6):
				return
			return
		apuntar_a(mio, otro.punto_de_uso())
		_espera = 2.2
		match _jugada % 3:
			0:
				mio.mirada += 0.1
				pulsar("lanzar")
			1:
				if lejos > 2.0:
					ir(p, otro.global_position, 1.6)
					_espera = 0.05
					return
				Input.action_release("adelante")
				diga("E: " + mio.aviso)
				pulsar("usar")
			2:
				giro_libre(mio)
				pulsar("usar")
		_jugada += 1
	elif p.pizza.lleva == 0 and not p.pizza._vuela and mio.puesto == 1:
		if ir(p, p.pizza.global_position, 1.2):
			apuntar_a(mio, p.pizza.global_position)
			_espera = 0.6
			pulsar("usar")


func giro_libre(mio: Jugador) -> void:
	mio.giro = wrapf(mio.giro + PI, -PI, PI)
	mio.mirada = -0.3


func _sala_0(p: Partida, mio: Jugador) -> void:
	if p.fase == Partida.Fase.PRESENTACION:
		if mio.puesto == p.jugadores().size() - 1 and p.pizza.visible and p.pizza.lleva == 0 and ir(p, p.pizza.global_position, 1.3):
			Input.action_release("adelante")
			mio.mirada = -0.4
			if una_vez("pizza"):
				pulsar("usar")
		return
	if _prueba_pizza and p.fase == Partida.Fase.JUEGO:
		_malabares(p, mio)
		return
	Input.action_release("adelante")
	var orden: String = p.reto._orden
	if orden == "" or not una_vez("orden%d" % p.reto._turno):
		return
	if randf() < torpe:
		return
	match orden:
		"reverencia": pulsar("agacharse", 0.5)
		"brinco": pulsar("saltar")
		"vuelta": mio.giro = wrapf(mio.giro + PI, -PI, PI)


func _sala_1(p: Partida, mio: Jugador) -> void:
	var filas: Array = p.reto._filas
	if filas.is_empty():
		ir(p, p.reto.position + Vector3(mio.puesto * 0.9 - 1.3, 0, -8.5), 0.5)
		return
	Input.action_release("adelante")
	mio.giro = 0.0
	var torpeza: bool = randf() < torpe if una_vez("tino%d" % p.reto._oleada) else _hecho.get("falla", false)
	_hecho["falla"] = torpeza
	if torpeza:
		return
	for fila: Dictionary in filas:
		var falta: float = (mio.global_position.z - p.reto.position.z - fila.nodos[0].position.z) / p.reto._velocidad
		if falta < -0.15 or falta > 1.6:
			continue
		match fila.tipo:
			0:
				if falta < 0.32 and una_vez("salta%d-%s" % [p.reto._oleada, fila.detras]):
					Input.action_release("agacharse")
					pulsar("saltar")
			1:
				if falta < 0.5 and una_vez("baja%d-%s" % [p.reto._oleada, fila.detras]):
					pulsar("agacharse", 0.75)
			2:
				de_lado(mio, fila.hueco * 1.45)
		return
	de_lado(mio, mio.global_position.x)


# Canta lo que toca con una voz fabricada por la página: window.VOZ(fuerza).
func _cantar_notas(tira: Notas) -> void:
	var fuerza := 0.0
	for nota in tira.pendientes():
		if nota.d > 0.0 and tira.tiempo >= nota.t - 0.05 and tira.tiempo < nota.t + nota.d:
			fuerza = {"grita": 0.3, "susurra": 0.03}.get(nota.k, 0.0)
	for nota in tira.pendientes():
		if nota.k == "sapo" and not nota.has("croac") and nota.t > tira.tiempo:
			nota.croac = true
			JavaScriptBridge.eval("window.CROAC && CROAC(%f)" % ((nota.t - tira.tiempo) / Engine.time_scale))
	for nota in tira._notas:
		if nota.hecha and not nota.has("dicha"):
			nota.dicha = true
			diga("NOTA %s %s en %.2f, %.2f oído" % [nota.k, "bien" if nota.acierto else "MAL", tira.tiempo - nota.t, nota.bien])
	if fuerza != _hecho.get("voz", 0.0):
		_hecho["voz"] = fuerza
		JavaScriptBridge.eval("window.VOZ && VOZ(%f)" % fuerza)


# Toca las notas de una tira, con los fallos que diga su torpeza.
func _tocar_notas(tira: Notas) -> void:
	if not tira:
		return
	if _voz and Micro.listo():
		_cantar_notas(tira)
		return
	var sujetar := ""
	for nota in tira.pendientes():
		if not nota.has("robot"):
			nota.robot = randf() >= torpe
		if not nota.robot:
			continue
		if nota.d > 0.0:
			if tira.tiempo >= nota.t and tira.tiempo < nota.t + nota.d:
				sujetar = Notas.TECLAS[nota.k][0][0]
		elif absf(tira.tiempo - nota.t) < 0.1 and not nota.has("tocada"):
			nota.tocada = true
			pulsar(Notas.TECLAS[nota.k][0].pick_random(), 0.08)
	for accion: String in ["flecha_arriba", "flecha_abajo"]:
		if accion == sujetar:
			Input.action_press(accion)
		elif _hecho.get("sujeta", "") == accion:
			Input.action_release(accion)
	_hecho["sujeta"] = sujetar


func _sala_2(p: Partida, _mio: Jugador) -> void:
	_tocar_notas(p.reto._tira)


func _sala_3(p: Partida, _mio: Jugador) -> void:
	_tocar_notas(p.reto._tira)


# Va hasta un punto rodeando los muebles, de hueco en hueco.
func ir_por(p: Partida, donde: Vector3, cerca := 1.5) -> bool:
	var mio := p.yo()
	var aqui := mio.global_position
	if Vector2(aqui.x - donde.x, aqui.z - donde.z).length() < cerca:
		Input.action_release("adelante")
		return true
	var puntos := p.reto.huecos()
	var salida := 0
	var meta := 0
	for i in puntos.size():
		if puntos[i].distance_to(aqui) < puntos[salida].distance_to(aqui):
			salida = i
		if puntos[i].distance_to(donde) < puntos[meta].distance_to(donde):
			meta = i
	# Se busca al revés, desde la meta: así cada punto sabe cuál es el siguiente.
	var sigue := {meta: meta}
	var cola := [meta]
	while cola and not sigue.has(salida):
		var i: int = cola.pop_front()
		for j in puntos.size():
			if not sigue.has(j) and puntos[j].distance_to(puntos[i]) < 1.25:
				sigue[j] = i
				cola.append(j)
	var paso: int = sigue.get(salida, meta)
	if puntos[salida].distance_to(aqui) > 0.5 and aqui.distance_to(puntos[paso]) > 1.25:
		paso = salida
	ir(p, donde if salida == meta else puntos[paso], 0.05)
	return false


func apuntar_a(mio: Jugador, punto: Vector3) -> void:
	var hasta := punto - mio.ojos()
	mio.giro = atan2(-hasta.x, -hasta.z)
	mio.mirada = atan2(hasta.y, Vector2(hasta.x, hasta.z).length())


func _soy_primero(p: Partida, mio: Jugador) -> bool:
	return p.jugadores().all(func(j: Jugador) -> bool: return j.puesto >= mio.puesto)


func _sala_4(p: Partida, mio: Jugador) -> void:
	if p.fase != Partida.Fase.JUEGO:
		return
	var r := p.reto
	if p.jugadores().size() > 1 and _soy_primero(p, mio):
		if ir_por(p, r.position + Vector3(0, 0, -3.3), 0.6):
			apuntar_a(mio, r.monstruo.global_position + Vector3.UP * 1.3)
		return
	var quedan: Array = range(r.REGISTROS.size()).filter(func(i: int) -> bool: return i not in r._hechos)
	if quedan.is_empty():
		return
	var cual: int = quedan[mio.puesto % quedan.size()]
	var punto: Vector3 = r._registros[cual].global_position
	if ir_por(p, punto, 1.9):
		apuntar_a(mio, punto)
		if _espera <= 0.0 and mio.aviso != "":
			_espera = 0.8
			pulsar("usar")


func _sala_5(p: Partida, mio: Jugador) -> void:
	if p.fase != Partida.Fase.JUEGO or mio.control != Jugador.Mando.LIBRE:
		Input.action_release("adelante")
		return
	var r := p.reto
	var punto := Vector3.ZERO
	if r._acto == "busca":
		var quedan: Array = range(r.ESCONDITES.size()).filter(func(i: int) -> bool: return i not in r._mirados)
		if quedan.is_empty() or r.monstruo.visible:
			return
		punto = r._puntos[quedan[(mio.puesto * 2) % quedan.size()]].global_position
	elif r._figuras:
		# De vez en cuando acusa a quien no es.
		if una_vez("acusa%d" % r._figuras[0].get_instance_id()):
			_hecho["sabe_en"] = _t + randf_range(0.0, 14.0)
		var cual := 0 if _t > _hecho.sabe_en else 1
		var otros := p.jugadores().filter(func(j: Jugador) -> bool: return j != mio)
		punto = r._figuras[0].global_position + Vector3.UP if cual == 0 or otros.is_empty() else otros[0].punto_de_uso()
	else:
		Input.action_release("adelante")
		return
	if ir_por(p, punto, 1.9):
		apuntar_a(mio, punto)
		if _espera <= 0.0 and mio.aviso != "":
			_espera = 0.8
			pulsar("usar")


func _sala_6(p: Partida, mio: Jugador) -> void:
	var r := p.reto
	if r._tira:
		_tocar_notas(r._tira)
		return
	if not r._se_ofrece or mio.control != Jugador.Mando.LIBRE:
		Input.action_release("adelante")
		return
	var condesa: Vector3 = r.position + r.SITIO_CONDESA
	if mio.lleva_pizza():
		var rampa: Vector3 = r.position + Vector3(0.3, 0, -8.6)
		if mio.global_position.z < rampa.z - 0.3:
			ir(p, Vector3(rampa.x, 0, mio.global_position.z + (0.0 if absf(mio.global_position.x - rampa.x) > 0.4 else 1.5)), 0.2)
		elif ir(p, condesa + Vector3(1.5, 0, -0.8), 0.5):
			apuntar_a(mio, condesa + Vector3(0, 1.4, -0.4))
			if _espera <= 0.0 and mio.aviso != "":
				_espera = 1.0
				pulsar("usar")


# ---------- Uno es el malo ----------

# Con las teclas de verdad: M cambia de juego y N pasa de uno a otro.
func _elegir_caza(p: Partida) -> void:
	if not p.de_caza:
		_teclear(KEY_M)
		await get_tree().create_timer(0.3).timeout
	for i in _malo:
		_teclear(KEY_N)
		await get_tree().create_timer(0.3).timeout
	diga("CAZA se juega a eso: %s · malo %s" % [p.de_caza, p.nombre_de(p.malo) if p.malo else "a suertes"])
	pulsar("empezar")


func _teclear(tecla: Key) -> void:
	for abajo: bool in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = tecla
		evento.pressed = abajo
		Input.parse_input_event(evento)


# Escribe cada cambio que se ve en esta pantalla, para comparar lo que ven todos.
func _contar_caza(p: Partida, c: Caza) -> void:
	var nombres := func(quienes: Array) -> String: return ", ".join(quienes.map(func(id: int) -> String: return p.nombre_de(id)))
	var ahora := "%s de %s · faltan %d de %d · colgados [%s] · a salvo [%s]%s%s" % [p.nombre_de(c.malo), Caza.MONSTRUOS[c.cual].id if c.cual >= 0 else "?", c._porciones.size(), c._total, nombres.call(c._colgados.keys()), nombres.call(c._salvados.keys()), " · SALIDA" if c._abierta else "", "" if c._porciones.size() > 2 else " · en " + ", ".join(c._porciones.keys().map(func(i: int) -> String: return char(65 + c._donde[i])))]
	if ahora != _contado:
		_contado = ahora
		diga("CAZA %3.0f s · %s" % [c._quedan, ahora])
	if c._corre and una_vez("sale el malo"):
		_salio = _t
		_salio_en = Engine.get_process_frames()
		_mirados.clear()
		_meta = -1
	if c._acabado and una_vez("acabada"):
		_noches -= 1
		var suma := func(que: String) -> int: return c._visitas().reduce(func(van: int, alguien: Jugador) -> int: return van + p.cuenta(que, alguien.id), 0)
		diga("CAZA RESULTADO %s gana=%s dura=%d porciones=%d de=%d percheros=%d salvados=%d capturas=%d rescates=%d deslumbres=%d" % [Caza.MONSTRUOS[c.cual].id, "visitas" if c._salvados else "monstruo", roundi(_t - _salio), c._total - c._porciones.size(), c._total, c._colgados.size(), c._salvados.size(), suma.call("colgadas"), suma.call("rescates"), suma.call("deslumbres")])
		diga("CAZA IMAGENES %.0f por segundo de juego" % ((Engine.get_process_frames() - _salio_en) / maxf(_t - _salio, 0.1)))
		diga("CAZA ACABADA %s" % " / ".join(p.marcador.capa.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return not l.is_queued_for_deletion()).map(func(l: Label) -> String: return l.text)))


func _sala_7(p: Partida, mio: Jugador) -> void:
	var c := p.reto as Caza
	if not _camino:
		if c._t < 1.0: # que dé tiempo a quitar los choques de la sala anterior
			return
		_camino = load("res://juego/pruebas/camino.gd").new()
		_camino.levantar(c)
	if c.malo == 0 or c._acabado:
		Input.action_release("adelante")
	elif c.soy_malo():
		_de_malo(c, mio)
	else:
		_de_visita(p, c, mio)


func _de_malo(c: Caza, mio: Jugador) -> void:
	if c.cual < 0:
		if _espera <= 0.0 and c._carta:
			_espera = 0.6
			pulsar("derecha" if _monstruo != "" and Caza.MONSTRUOS[c._elegido].id != _monstruo else "saltar")
		return
	if not c._corre or mio.control != Jugador.Mando.LIBRE:
		Input.action_release("adelante")
		return
	if _manso != "":
		_andar_hasta(mio, Vector3(0, 0, -21.4 if _manso == "fondo" else -2.0), 0.4)
		return
	# Solo sabe dónde está quien tiene delante de los ojos o muy cerca.
	var presa: Jugador = null
	var cerca := 15.0
	for alguien in c._visitas():
		var d := alguien.global_position.distance_to(mio.global_position)
		var delante := (alguien.ojos() - mio.ojos()).normalized().dot(-mio.camara.global_basis.z) > 0.4
		if c._atrapable(alguien.id) and (_acecha or d < cerca and (d < 4.0 or delante and c._a_la_vista(mio.ojos(), alguien.ojos()))):
			presa = alguien
			cerca = d
	if _acecha and una_vez("acecho %d" % int(_t / 3.0)):
		diga("SITIOS malo en %s · presa %s a %.1f m · ruta %d · mando %d" % [mio.global_position.snappedf(0.1), presa.nombre() if presa else "ninguna", cerca, _ruta.size(), mio.control])
	if presa:
		_ultima_vez = presa.global_position
	elif _ultima_vez == Vector3.INF or Vector2(mio.global_position.x - _ultima_vez.x, mio.global_position.z - _ultima_vez.z).length() < 1.5:
		_ultima_vez = Caza.SITIOS.pick_random()
	if presa and cerca < Caza.ALCANCE - 0.1 and c._a_la_vista(mio.ojos(), presa.ojos()):
		Input.action_release("adelante")
		apuntar_a(mio, presa.punto_de_uso()) # a quien tiene al lado lo mira de frente, como haría cualquiera
	else:
		_andar_hasta(mio, _ultima_vez, 1.0)
	if presa and c._presa() and _espera <= 0.0:
		_espera = 0.5
		pulsar("lanzar")
	elif presa and c._recarga <= 0.0 and cerca < 7.0 and una_vez("poder %d" % int(_t / 4.0)):
		apuntar_a(mio, presa.punto_de_uso())
		diga("PODER %s a %.1f m" % [Caza.MONSTRUOS[c.cual].poder, cerca])
		pulsar("linterna")


func _de_visita(p: Partida, c: Caza, mio: Jugador) -> void:
	if c._corre and una_vez("ando %d" % int(_t / 8.0)):
		diga("SITIOS estoy en %s · voy a %s · ruta %d · mando %d · huyo %s" % [mio.global_position.snappedf(0.1), _hacia.snappedf(0.1), _ruta.size(), mio.control, _t < _huye_hasta])
	if c._colgados.has(mio.id):
		if _persigue >= 0.0:
			diga("SITIOS pasos " + " | ".join(_pasos))
			diga("SITIOS me cuelga tras %.1f s de persecución, que empezó a %.1f m · estaba en %s · iba a %s" % [_t - _persigue, _persigue_a, mio.global_position.snappedf(0.1), _ultima_vez.snappedf(0.1)])
		_persigue = -1.0
		Input.action_release("adelante")
		if _espera <= 0.0:
			_espera = 4.0
			pulsar("usar")
		return
	if mio.control != Jugador.Mando.LIBRE:
		Input.action_release("adelante")
		return
	if _cebo != "":
		var n := _cebo.split_floats(",")
		if _andar_hasta(mio, Vector3(n[0], 0, n[1]), 0.4):
			apuntar_a(mio, p.jugador(c.malo).global_position + Vector3.UP * 1.2 if c._corre and p.jugador(c.malo) else Vector3(0, 1.2, 0))
		return
	if not c._corre: # a esconderse, cada uno en un sitio y lejos de la puerta
		if una_vez("escondite"):
			var fondo := Caza.SITIOS.filter(func(s: Vector3) -> bool: return s.z < -10.0)
			_ultima_vez = fondo[(randi() + mio.puesto * 3) % fondo.size()]
		_andar_hasta(mio, _ultima_vez, 0.9)
		return
	var coco := p.jugador(c.malo)
	var lejos := coco.global_position.distance_to(mio.global_position) if coco and c._corre else 99.0
	if _t > _otro_paso:
		_pasos.append("%.1fm v%.1f %s%s" % [lejos, _antes_en.distance_to(mio.global_position) / 0.3, "huye" if _t < _huye_hasta else "-", " luz" if _t < _alumbro_hasta else ""])
		if _pasos.size() > 14:
			_pasos.remove_at(0)
		_antes_en = mio.global_position
		_otro_paso = _t + 0.3
	# Lo ve venir de lejos, y sin verlo se fía del corazón, que suena desde los diez metros.
	# Huye hasta perderlo de vista.
	if lejos < 8.0 or lejos < 11.0 and c._a_la_vista(mio.ojos(), coco.ojos()):
		_lo_noto += get_process_delta_time()
		if _lo_noto > REFLEJOS: # nadie sale corriendo en el mismo instante en que lo ve
			if _persigue < 0.0 or _t > _huye_hasta:
				_persigue = _t
				_persigue_a = lejos
				_otra_huida = 0.0
			_huye_hasta = _t + 2.0
	elif _t > _huye_hasta:
		_lo_noto = 0.0
	if _t < _huye_hasta and _t > _otra_huida:
		_otra_huida = _t + 0.9
		_ultima_vez = _por_donde_huir(mio, coco)
	if _t < _huye_hasta:
		# Con el monstruo a media distancia y sin las gafas puestas, algunos se dan la vuelta
		# y alumbran un momento. Si no sirve, siguen corriendo.
		if mio.puesto % 2 == 1 and _t > _otra_luz and lejos < 6.5 and lejos > 3.8 and c._a_la_vista(mio.ojos(), coco.ojos()):
			_otra_luz = _t + Caza.GAFAS + 1.0
			_alumbro_hasta = _t + 0.8
		if _t < _alumbro_hasta and lejos > 2.8:
			Input.action_release("adelante")
			apuntar_a(mio, coco.ojos())
		else:
			_andar_hasta(mio, _ultima_vez, 0.8)
		return
	if c._abierta:
		# Por la puerta que tenga más lejos el monstruo.
		var z := mio.global_position.z
		var fondo := (coco.global_position.z > -11.6 if coco else true) if z > -20.0 and z < -4.0 else z < -11.6
		if absf(mio.global_position.x) < 0.7 and (z < -21.6 or z > -1.5) or z < -23.0 or z > -0.2:
			ir(p, Vector3(0, 0, -25.4 if fondo else 2.4), 0.2)
		else:
			_andar_hasta(mio, Vector3(0, 0, -22.4 if fondo else -0.8), 0.4)
		return
	for id in c._colgados:
		var amigo := p.jugador(id)
		if amigo and coco.global_position.distance_to(amigo.global_position) > 7.0 and (id + mio.puesto) % 2 == 0:
			if _andar_hasta(mio, amigo.global_position, 1.5):
				_usar_eso(mio, amigo.punto_de_uso(), 0.35)
			return
	# Como una persona: va a la porción que ha visto y, si no ha visto ninguna, sigue mirando.
	for s in Caza.SITIOS.size():
		if not _mirados.has(s) and mio.ojos().distance_to(Caza.SITIOS[s]) < 9.0 and c._a_la_vista(mio.ojos(), Caza.SITIOS[s]):
			_mirados[s] = true
	var hay := c._porciones.keys().map(func(i: int) -> int: return c._donde[i])
	if _t > _otra_ruta or _meta < 0 or (_mirados.has(_meta) and _meta not in hay):
		_meta = -1
		var menos := 999.0
		for s in Caza.SITIOS.size():
			if _mirados.has(s) and s not in hay:
				continue
			var d: float = _camino.distancia(mio.global_position, Caza.SITIOS[s]) + (0.0 if _mirados.has(s) else 6.0) + 10.0 * absf(float(s % 3) - float(mio.puesto % 3))
			if _t < _huye_hasta + 5.0 and Caza.SITIOS[s].distance_to(coco.global_position) < 8.0:
				d += 30.0 # acaba de verlo por ahí
			if d < menos:
				menos = d
				_meta = s
	if _meta >= 0:
		var sitio: Vector3 = Caza.SITIOS[_meta]
		if _andar_hasta(mio, sitio, 1.3) and _meta in hay:
			_usar_eso(mio, sitio, 0.6)


# Adonde se llega con más ventaja, andando. Los caminos que pasan por delante del monstruo no
# valen, salvo que no quede otro.
func _por_donde_huir(mio: Jugador, coco: Jugador) -> Vector3:
	var mejor := -999.0
	var adonde := _ultima_vez
	var suyo_ahora := Vector2(coco.global_position.x, coco.global_position.z)
	for sitio: Vector3 in Caza.SITIOS:
		var pasos: PackedVector2Array = _camino.ruta(mio.global_position, sitio)
		if pasos.is_empty():
			continue
		var ando := 0.0
		var apuro := 99.0 # por cuántos metros me libro en el punto más comprometido
		for i in range(1, pasos.size()):
			ando += pasos[i].distance_to(pasos[i - 1])
			apuro = minf(apuro, suyo_ahora.distance_to(pasos[i]) - ando)
		if ando < 4.0: # quedarse quieto en un rincón no es huir
			continue
		var gana: float = 1.3 * _camino.distancia(coco.global_position, sitio) - ando + (3.0 if sitio == _ultima_vez else 0.0)
		if apuro < 0.6 and ando > 1.0:
			gana -= 60.0 - apuro
		if gana > mejor:
			mejor = gana
			adonde = sitio
	return adonde


func _usar_eso(mio: Jugador, punto: Vector3, cada: float) -> void:
	apuntar_a(mio, punto)
	if _espera <= 0.0 and mio.aviso != "":
		_espera = cada
		pulsar("usar")


func _andar_hasta(mio: Jugador, donde: Vector3, cerca: float) -> bool:
	var falta := donde - mio.global_position
	falta.y = 0.0
	if falta.length() < cerca:
		Input.action_release("adelante")
		return true
	if _t > _otra_ruta or _hacia.distance_to(donde) > 1.0:
		_otra_ruta = _t + 0.6
		_hacia = donde
		_ruta = _camino.ruta(mio.global_position, donde)
	var yo_aqui := Vector2(mio.global_position.x, mio.global_position.z)
	while _ruta.size() > 1 and yo_aqui.distance_to(_ruta[0]) < 0.5:
		_ruta.remove_at(0)
	if _ruta:
		var rumbo := _ruta[0] - yo_aqui
		if rumbo.length() > 0.05:
			mio.giro = atan2(-rumbo.x, -rumbo.y)
			mio.mirada = 0.0
		Input.action_press("adelante")
	return false
