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
var _malo := 0
var _monstruo := ""
var _camino: RefCounted
var _ruta := PackedVector2Array()
var _otra_ruta := 0.0
var _hacia := Vector3.INF
var _ultima_vez := Vector3.INF
var _contado := ""
var _huye_hasta := 0.0
## cebo=x,z: se queda ahí mirando venir al monstruo, para fotografiar lo que hace.
var _cebo := ""
var _acecha := false # el malo siempre sabe dónde hay alguien
var _seva := 0.0 # quien hace de malo se marcha en ese segundo
var _queda := false # al acabar no cierra el juego: se queda mirando la pantalla del final
var _llamados := ""
var _manso := "" # el malo no atrapa a nadie: se planta en una salida, «fondo» o «camerino»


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
		_medir_peso()
	_fichero = opciones.get("fichero", "")
	_sala_inicial = int(opciones.get("empieza", "0"))
	_hasta = int(opciones.get("hasta", "99"))
	_gente = int(opciones.get("gente", "1"))
	_limite = float(opciones.get("limite", "600"))
	_codigo = opciones.get("codigo", "")
	_tarde = float(opciones.get("tarde", "0"))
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
	_queda = opciones.has("queda")
	_manso = opciones.get("manso", "")
	_monstruo = opciones.get("monstruo", "")
	_mirador = opciones.get("camara", "")
	_rapido = float(opciones.get("velocidad", "1"))
	_calma = float(opciones.get("calma", "0"))
	Engine.time_scale = _rapido
	Engine.max_fps = 60
	Engine.max_physics_steps_per_frame = 64
	if opciones.has("cada"):
		_pedir_fotos(float(opciones.cada), opciones.get("fase", ""))
	seed(int(opciones.get("semilla", "1")))
	Red.salido.connect(func(texto: String) -> void: diga("SALIDO " + texto))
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
func _medir_peso() -> void:
	await get_tree().create_timer(5.0).timeout
	var luces := _principal.find_children("*", "Light3D", true, false)
	var con_sombra := luces.filter(func(l: Light3D) -> bool: return l.shadow_enabled)
	var mallas := _principal.find_children("*", "MeshInstance3D", true, false)
	var pintadas := mallas.filter(func(m: MeshInstance3D) -> bool: return m.material_override is ShaderMaterial)
	var pinturas := pintadas.map(func(m: MeshInstance3D) -> Material: return m.material_override)
	var figuras := mallas.filter(func(m: MeshInstance3D) -> bool: return m.mesh is ArrayMesh)
	var lisa := StandardMaterial3D.new()
	var pruebas := {
		"todo": func(_no: bool) -> void: pass,
		"sin sombras": func(no: bool) -> void:
			for l: Light3D in con_sombra: l.shadow_enabled = not no,
		"sin luces": func(no: bool) -> void:
			for l: Light3D in luces: l.visible = not no,
		"sin dibujo en paredes": func(no: bool) -> void:
			for i in pintadas.size(): pintadas[i].material_override = lisa if no else pinturas[i],
		"sin figuras": func(no: bool) -> void:
			for m: MeshInstance3D in figuras: m.visible = not no,
		"a media resolución": func(no: bool) -> void: get_viewport().scaling_3d_scale = 0.5 if no else 1.0,
		"sin nada en 3D": func(no: bool) -> void: get_viewport().disable_3d = no,
	}
	diga("PESO %d luces, %d con sombra, %d mallas, %d figuras" % [luces.size(), con_sombra.size(), mallas.size(), figuras.size()])
	for nombre: String in pruebas:
		pruebas[nombre].call(true)
		await get_tree().create_timer(0.6).timeout
		var desde := Time.get_ticks_usec()
		var antes := Engine.get_frames_drawn()
		await get_tree().create_timer(2.2).timeout
		var cuadros := Engine.get_frames_drawn() - antes
		diga("PESO %s: %.1f ms por imagen · %d dibujos · %d triángulos · juego %.1f ms · física %.1f ms" % [nombre, (Time.get_ticks_usec() - desde) / 1000.0 / maxi(cuadros, 1), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		pruebas[nombre].call(false)
	diga("PESO fin")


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
	_espera -= delta
	match p.fase:
		Partida.Fase.ESPERA:
			if _caza and _noches <= 0 and una_vez("fin de la caza"):
				diga("FIN de vuelta en la puerta: %s · malo %d · figuras %s" % [p.de_caza, p.malo, ", ".join(p.jugadores().map(func(j: Jugador) -> String: return "%s%s%s" % [j.nombre(), "" if j.visible else " (no se ve)", " de " + j.convertido if j.convertido else ""]))])
				await get_tree().create_timer(1.0).timeout
				get_tree().quit(0)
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
	if c._acabado and una_vez("acabada"):
		_noches -= 1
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
	# Solo sabe dónde está quien tiene a la vista o muy cerca.
	var presa: Jugador = null
	var cerca := 15.0
	for alguien in c._visitas():
		var d := alguien.global_position.distance_to(mio.global_position)
		if c._atrapable(alguien.id) and (_acecha or d < cerca and (d < 4.0 or c._a_la_vista(mio.ojos(), alguien.ojos()))):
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
	if lejos < 6.5 and c._a_la_vista(mio.ojos(), coco.ojos()) and _t > _huye_hasta:
		_huye_hasta = _t + 3.0
		var mejor := -99.0
		for sitio: Vector3 in Caza.SITIOS:
			var gana := sitio.distance_to(coco.global_position) - 0.7 * sitio.distance_to(mio.global_position) + randf() * 3.0
			if gana > mejor:
				mejor = gana
				_ultima_vez = sitio
	if _t < _huye_hasta:
		# A veces se da la vuelta y alumbra.
		if mio.puesto % 2 == 1 and lejos < 6.0 and lejos > 2.6 and int(_t * 0.7) % 3 == 0:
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
	var mejor_i := -1
	var menos := 999.0
	for i in c._porciones:
		var d: float = _camino.distancia(mio.global_position, Caza.SITIOS[c._donde[i]]) if _t > _otra_ruta or _hacia == Vector3.INF else (0.0 if Caza.SITIOS[c._donde[i]].distance_to(_hacia) < 0.1 else 500.0)
		d += 25.0 * absf(float(i % 3) - float(mio.puesto % 3)) * 0.4
		if d < menos:
			menos = d
			mejor_i = i
	if mejor_i >= 0:
		var sitio: Vector3 = Caza.SITIOS[c._donde[mejor_i]]
		if _andar_hasta(mio, sitio, 1.3):
			_usar_eso(mio, sitio, 0.6)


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
