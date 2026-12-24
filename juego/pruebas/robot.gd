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
	if opciones.has("poses"):
		_ensenar_poses.call_deferred(opciones.poses)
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
	var ahora := "sala %d fase %s" % [p.sala, Partida.Fase.keys()[p.fase]]
	if ahora != _visto:
		_visto = ahora
		_hecho.clear()
		if _calma > 0.0:
			Engine.time_scale = _calma if p.fase == Partida.Fase.JUEGO else _rapido
		diga("%s · %d jugadores · risa %.0f · pizza %d %.0f°" % [ahora, p.jugadores().size(), p.risa, p.pizza.lleva, p.pizza.grados])
	if p.fase != Partida.Fase.ESPERA and una_vez("cartel"):
		_mirar_cartel(p)
	if p.sala > _hasta or p.sala == 6 and p.reto.get("acabado"):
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
		get_tree().quit(0)
		return
	_jugar(p, delta)


# El código de la partida solo se enseña en la sala de espera.
func _mirar_cartel(p: Partida) -> void:
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(p) and p.fase != Partida.Fase.ESPERA:
		for letras: Label in p.marcador.capa.find_children("*", "Label", true, false):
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


# Cámara suelta para las fotos: x,y,z,giro,inclinación dentro de la sala.
func _poner_mirador(p: Partida) -> void:
	var n := _mirador.split_floats(",")
	var camara := Camera3D.new()
	p.reto.add_child(camara)
	camara.position = Vector3(n[0], n[1], n[2])
	camara.rotation_degrees = Vector3(n[4], n[3], 0)
	camara.fov = n[5] if n.size() > 5 else 74.0
	camara.make_current()
	p.yo().figura.visible = true


func _jugar(p: Partida, delta: float) -> void:
	var mio := p.yo()
	p.marcador._raton.modulate.a = 0.0
	if _mirador != "" and una_vez("mirador"):
		_poner_mirador(p)
	_espera -= delta
	match p.fase:
		Partida.Fase.ESPERA:
			if p.manda() and p.jugadores().size() >= _gente and una_vez("empezar"):
				await get_tree().create_timer(1.0).timeout
				if _sala_inicial > 0:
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
