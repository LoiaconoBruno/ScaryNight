extends Reto
## Sala 3. Don Evaristo pincha «La Macabrena», que se acelera en cada vuelta.
## Se baila en fila y de frente, para que todos vean cómo baila cada cual.

## Pulsaciones por minuto de cada vuelta. La canción de arte/taller/sonido usa las mismas.
const RITMOS: Array[float] = [104, 110, 117, 124, 132, 140, 148, 156, 165, 174, 184, 194]
const ENTRADA := 8
const VUELTA := 16
## De los dieciséis golpes, se baila en ocho.
const ANTES := 4
const BAILE := 8
const DONDE := [[0.0, 2.0, 4.0, 6.0], [0.0, 1.0, 2.0, 4.0, 5.0, 6.0], [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0]]
const FILA := -5.2
## Se baila mirando a la cámara, así que la izquierda de la pantalla es su derecha.
const POSTURA := {
	"arriba": Muneco.Pose.ARRIBA, "abajo": Muneco.Pose.ABAJO, "izquierda": Muneco.Pose.DERECHA,
	"derecha": Muneco.Pose.IZQUIERDA, "vuelta": Muneco.Pose.VUELTA,
}
const DESASTRE := [Muneco.Pose.ARMARIO, Muneco.Pose.POLLO, Muneco.Pose.ROBOT]
const GRITOS := [
	"¡Esas caderas! Y eso que yo no tengo.", "¡Que no decaiga, que ya decaí yo!", "¡Quiero ver huesos sueltos!",
	"¡Esta va por mi viuda, que está en la mesa nueve!", "¡Los de la barra también, que os veo!", "¡Más deprisa, que nos cierran el salón!",
]
const DESPISTES := [
	"¡La suegra me pide un vals! ¡Copiad a %s!", "¡Se me ha caído un ojo! ¡Copiad a %s mientras lo busco!",
	"¡Voy a por un canapé! ¡Que os guíe %s!", "¡Me llama mi viuda! ¡Haced lo que haga %s!",
]
const FUNERAL := ["¡Ni uno! ¡En mi entierro se bailó mejor!", "¡Qué desastre! ¡Me ha dado un escalofrío, y yo no tengo nervios!"]

var _pista: ShaderMaterial
var _cabina: Node3D
var _bola: Node3D
var _focos: Array[OmniLight3D] = []
var _pato: Muneco
var _barril: Node3D
var _sueltos: Array[Node3D] = []
var _tira: Notas
var _pista_texto: Label
var _suena := false
var _tiempo := 0.0
var _espera := 0.0
var _golpe := -1
var _vuelta := -1
var _ronda_baile := 0
var _pasos: Array = []
var _guia := 0
var _votado := true
var _dado := 0
var _quieto_en := 0.0


func _init() -> void:
	medidas = Vector3(12, 4.8, 12.5)
	titulo = "El salón de baile"
	quien = "evaristo"
	ambiente = [Color("5a5aa8"), 0.5, Color("0d0d26"), 0.014]
	musica_previa = "salon"
	factor = 0.4


func amueblar() -> void:
	var moldura := Casa.color(Color("8a6a3c"), 0.5)
	_pista = Casa.suelo(3, Color("2a2350"), Color("0f0c22"), 1.0)
	Casa.sala(self, medidas, Casa.papel(Color("2a1f5c"), Color("3a2c7a"), Color("4a3560"), 1.0, 0.8), Casa.suelo(1, Color("5a4a86"), Color("2c2350"), 0.9), Casa.color(Color("15122e")), moldura)
	Casa.caja(self, Vector3(0, 0.012, FILA), Vector3(9.0, 0.024, 5.0), _pista, false)
	_cabina = Node3D.new()
	_cabina.position = Vector3(0, 0, -9.6)
	add_child(_cabina)
	Casa.caja(_cabina, Vector3(0, 0.2, -0.3), Vector3(4.6, 0.4, 2.2), Casa.color(Color("3b2a66")))
	Casa.caja(_cabina, Vector3(0, 0.4, 0.78), Vector3(4.6, 0.05, 0.06), Casa.color(Color("ffc145"), 0.4, 1.2), false)
	Casa.mueble(_cabina, "mesa_dj", Vector3(0, 0.4, 0.2))
	Casa.mueble(_cabina, "altavoz", Vector3(-1.75, 0.4, 0.1), 14)
	Casa.mueble(_cabina, "altavoz", Vector3(1.75, 0.4, 0.1), -14)
	monstruo = poner_monstruo("evaristo", Vector3.ZERO)
	monstruo.reparent(_cabina)
	monstruo.position = Vector3(0, 0.75, -0.55)
	monstruo.flota = 0.09
	monstruo.escala = 1.15
	_bola = Casa.mueble(self, "bola", Vector3(0, 3.7, FILA), 0, 1.0, false)
	Casa.caja(self, Vector3(0, 4.45, FILA), Vector3(0.03, 0.8, 0.03), moldura, false)
	for i in 4:
		_focos.append(Casa.luz(self, Vector3([-3.6, -1.2, 1.2, 3.6][i], 3.2, FILA + (0.8 if i % 2 else -1.2)), [Color("ff5f8f"), Color("5fd4ff"), Color("ffd25f"), Color("9a7bff")][i], 2.6, 6.0))
	Casa.foco(self, Vector3(0, 4.4, -5.6), Vector3(0, 1.2, -10.0), Color("dfe8ff"), 5.0, 9.0, 24.0)
	Casa.foco(self, Vector3(0, 4.2, -0.9), Vector3(0, 0.6, FILA), Color("ffe9d0"), 3.4, 9.0, 46.0, true)
	for lado: float in [-1.0, 1.0]:
		for i in 2:
			var z := -3.0 - i * 6.4
			var mesa := Casa.mueble(self, "mesa", Vector3(lado * 5.2, 0, z))
			Casa.mueble(mesa, "candelabro", Vector3(0, 0.78, 0), 0, 0.42, false)
			Casa.mueble(self, "silla", Vector3(lado * 4.55, 0, z + 0.75), -lado * 120.0)
	var mesa_tarta := Casa.mueble(self, "mesa", Vector3(-3.9, 0, -11.2))
	Casa.mueble(mesa_tarta, "tarta", Vector3(0, 0.78, 0), 0, 0.95, false)
	Casa.mueble(self, "planta", Vector3(-5.3, 0, -11.8))
	Casa.mueble(self, "planta", Vector3(5.3, 0, -11.8))
	_guirnalda(-2.4, 4.1)
	_guirnalda(-8.6, 4.2)
	var letrero := Label3D.new()
	letrero.text = "¡Vivan los novios!"
	letrero.font = Estilo.letra(1.3)
	letrero.font_size = 96
	letrero.pixel_size = 0.006
	letrero.modulate = Color("ffd25f")
	letrero.outline_modulate = Color("3b1a4a")
	letrero.outline_size = 24
	letrero.position = Vector3(0, 3.95, -12.38)
	letrero.rotation_degrees.z = -3.0
	add_child(letrero)
	colgar_cuadro(Vector3(-5.92, 0.95, -6.2), 90)
	_barril = Casa.mueble(self, "barril", Vector3(4.3, 0, FILA + 0.2))
	_pato = poner_monstruo("pato", Vector3(4.3, 0.88, FILA + 0.2))
	_pato.escala = 1.5


# Banderines de boda de pared a pared.
func _guirnalda(z: float, y: float) -> void:
	var colores := [Color("ff7a9c"), Color("ffc145"), Color("7fd8ff"), Color("b8f06a")]
	for i in 15:
		var x := lerpf(-5.8, 5.8, i / 14.0)
		var bandera := MeshInstance3D.new()
		var forma := PrismMesh.new()
		forma.size = Vector3(0.42, 0.46, 0.02)
		bandera.mesh = forma
		bandera.material_override = Casa.color(colores[i % 4], 0.8, 0.12)
		bandera.position = Vector3(x, y - 0.7 * cos(x / 5.8 * PI * 0.5) * 0.6, z)
		bandera.rotation = Vector3(PI, 0, x * 0.03)
		add_child(bandera)


# ---------- El reloj de la canción ----------

func _pulso(vuelta: int) -> float:
	return 60.0 / RITMOS[clampi(vuelta, 0, RITMOS.size() - 1)]


func _inicio(vuelta: int) -> float:
	var t := ENTRADA * _pulso(0)
	for i in vuelta:
		t += VUELTA * _pulso(i)
	return t


## En qué golpe de la canción va el reloj, contando desde el principio.
func _golpe_ahora() -> float:
	var t := _tiempo - ENTRADA * _pulso(0)
	if t < 0.0:
		return ENTRADA + t / _pulso(0)
	for i in RITMOS.size():
		var dura := VUELTA * _pulso(i)
		if t < dura:
			return ENTRADA + i * VUELTA + t / _pulso(i)
		t -= dura
	return ENTRADA + RITMOS.size() * VUELTA + t / _pulso(99)


# ---------- Jugador 1 ----------

func presentar() -> void:
	await esperar(1.0)
	await decir("evaristo", "¡Buenas noches, Malasombra! ¡Y enhorabuena a los novios, estén donde estén!")
	await decir("evaristo", "Me dio un patatús en mitad de esta canción, y en la mitad sigo. ¡Necesito acabarla!")
	await decir("abelardo", "Se llama «La Macabrena». Pulsad cada flecha cuando llegue al círculo. Si él se despista, copiad a quien os diga.")
	await decir("evaristo", "¡Todos a la pista! ¡Esas caderas! Y eso que yo no tengo.")


func dirigir() -> void:
	var guias: Array[int] = []
	while jugando():
		todos("cancion")
		for vuelta in RITMOS.size():
			var despiste := vuelta % 3 == 2
			var guia := 0
			if despiste:
				if guias.is_empty():
					for alguien in partida.jugadores():
						guias.append(alguien.id)
					guias.shuffle()
				guia = guias.pop_back() if partida.jugadores().size() > 1 else -1
			var ronda := nueva_ronda()
			todos("vuelta", [ronda, vuelta, _inventar(vuelta, despiste), guia])
			if despiste:
				partida.decir("evaristo", DESPISTES.pick_random() % ("el pato" if guia == -1 else partida.nombre_de(guia)), 2.6)
				partida.apuntar(guia, "guia")
			elif vuelta == 4:
				partida.decir("evaristo", "¡Uy! Nada, nada: los brazos, que van a su aire. ¡Seguid, seguid!", 2.6)
			elif vuelta > 0 and randf() < 0.7:
				partida.decir("evaristo", GRITOS.pick_random(), 2.2)
			var votos := await esperar_votos(_inicio(vuelta) + (ANTES + BAILE) * _pulso(vuelta) + 1.2 - _tiempo)
			var como := puntuar(votos)
			if not jugando():
				return
			if como == -1:
				partida.decir("evaristo", FUNERAL.pick_random(), 2.0)
			await esperar(_inicio(vuelta) + (VUELTA - 1.5) * _pulso(vuelta) - _tiempo)
			if not jugando():
				return
		todos("silencio")
		await decir("evaristo", "¡Otra vez desde el principio! ¡Tengo toda la muerte por delante!")


func _inventar(vuelta: int, sencilla: bool) -> Array:
	var donde: Array = DONDE[0 if vuelta < 2 or sencilla else (1 if vuelta < 5 else 2)]
	var pasos: Array = []
	var antes := ""
	for i in donde.size():
		var cual: String = ["arriba", "abajo", "izquierda", "derecha"].pick_random()
		if vuelta == 0:
			cual = ["derecha", "izquierda", "arriba", "abajo"][i]
		elif i == donde.size() - 1 and randf() < 0.7:
			cual = "vuelta"
		elif cual == antes:
			cual = ["izquierda", "derecha"].pick_random()
		antes = cual
		pasos.append([donde[i], cual])
	return pasos


func celebrar() -> void:
	await esperar(2.6)
	await decir("evaristo", "¡La he acabado! ¡He acabado la canción! ¡Ya puedo morirme tranquilo! Ah, no, que eso ya.")
	await decir("evaristo", "¿Firmar? ¡Con mucho gusto! …Cuando encuentre los brazos. Pasad, pasad.")


func premios() -> Array:
	return [["Bailó como un armario", "tropiezos", 5], ["Coreógrafo del desastre", "guia", 1], ["Caderas de otro mundo", "aciertos", 5]]


# ---------- Todos ----------

func al_empezar() -> void:
	var mio := partida.yo()
	var orden := partida.jugadores().map(func(j: Jugador) -> int: return j.puesto)
	orden.sort()
	var x := (orden.find(mio.puesto) - (orden.size() - 1) * 0.5) * 1.75
	mio.control = Jugador.Mando.NADA
	mio.colocar(position + Vector3(x, 0.03, FILA), PI)
	var ojo := position + Vector3(0, 2.0, FILA + 3.35)
	mio.mirar_desde(Transform3D(Basis.looking_at(position + Vector3(0, 0.78, FILA) - ojo), ojo))
	partida.pizza.en_cabeza = true
	partida.marcador.fundir(Color.WHITE, 0.5)
	if orden.size() == 1:
		_pato.position = Vector3(1.9, 0.0, FILA)
		_barril.queue_free()
	_tira = Notas.new()
	Marcador.colocar(partida.marcador.capa, _tira, 0.5, 1.0, 0, Marcador.TIRA)
	_tira.juzgada.connect(_nota)
	_pista_texto = Estilo.texto("", 27, Estilo.PIZZA, 0.9, 9)
	_pista_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(partida.marcador.capa, _pista_texto, 0.5, 1.0, 0, Marcador.SOBRE_TIRA)


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"cancion":
			_arrancar(0.0)
		"vuelta":
			_nueva_vuelta(datos[0], datos[1], datos[2], datos[3])
		"silencio":
			_suena = false
			Sonido.musica("salon", 0.6)


func _arrancar(desde: float) -> void:
	_suena = true
	_tiempo = desde
	_golpe = -1
	_vuelta = -1
	_votado = true
	if _tira:
		_tira.vaciar()
	Sonido.musica("macabrena", 0.0, 0.0, desde)


func _nueva_vuelta(ronda: int, vuelta: int, pasos: Array, guia: int) -> void:
	_ronda_baile = ronda
	_vuelta = vuelta
	_pasos = pasos
	_guia = guia
	_votado = false
	_dado = 0
	if not _tira:
		return
	_tira.vaciar()
	var copio := guia != 0 and guia != partida.yo().id
	var p := _pulso(vuelta)
	# A quien guía se le ve un poco tarde: ese rato no cuenta en contra de quien copia.
	_espera = partida.retraso if copio else 0.0
	for paso: Array in pasos:
		_tira.poner(_inicio(vuelta) + (ANTES + paso[0]) * p, paso[1], 0.0, copio, p * 1.25 + _espera if copio else 0.0)
	_tira.margen = minf(0.19, p * 0.46)
	if guia == 0:
		_pista_texto.text = "" if vuelta < 7 else "¡Más deprisa!"
	else:
		_pista_texto.text = "¡Guías tú! Solo tú ves las flechas" if not copio else ("¡Copia al pato!" if guia == -1 else "¡Copia a %s!" % partida.nombre_de(guia))
	if vuelta == 4 and _sueltos.is_empty():
		_perder_brazos()


func _nota(nota: Dictionary, bien: bool) -> void:
	var mio := partida.yo()
	if bien:
		_ponerse_en(mio, POSTURA[nota.k])
		Sonido.efecto("paso_baile", -9.0, randf_range(0.95, 1.05))
	else:
		_ponerse_en(mio, DESASTRE.pick_random())
		partida.apuntar_mio("tropiezos")
		Sonido.efecto("tropiezo", -7.0, randf_range(0.9, 1.1))


func _ponerse_en(mio: Jugador, cual: Muneco.Pose) -> void:
	if mio.figura.pose == cual:
		mio.posar(Muneco.Pose.NINGUNA)
	mio.posar(cual)
	_quieto_en = _tiempo + _pulso(_vuelta) * 0.8


func _perder_brazos() -> void:
	monstruo.poner_brazos(false)
	Sonido.en(monstruo, "pop", 3.0)
	for lado: float in [-1.0, 1.0]:
		var brazo := Modelo.traer("brazo_suelto")
		add_child(brazo)
		brazo.position = Vector3(lado * 0.8, 1.6, -9.6)
		brazo.scale = Vector3.ONE * 1.3
		create_tween().tween_property(brazo, "position", Vector3(lado * 3.0, 0.05, FILA - 1.7), 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_sueltos.append(brazo)


func _process(delta: float) -> void:
	_bola.rotation.y += delta * 0.8
	if not _suena or not partida:
		_pista.set_shader_parameter("pulso", 0.35 + 0.15 * sin(Time.get_ticks_msec() * 0.002))
		return
	_tiempo = Sonido.al_compas("macabrena", _tiempo + delta)
	var ahora := _golpe_ahora()
	var resto := ahora - floorf(ahora)
	_pista.set_shader_parameter("pulso", pow(1.0 - resto, 2.0))
	_pista.set_shader_parameter("giro", floorf(ahora))
	for i in _focos.size():
		_focos[i].light_energy = 2.8 if (floori(ahora) + i) % 2 == 0 else 0.9
	if floori(ahora) != _golpe:
		_golpe = floori(ahora)
		_en_cada_golpe()
	if not _tira:
		return
	_tira.tiempo = _tiempo
	if _quieto_en > 0.0 and _tiempo > _quieto_en:
		_quieto_en = 0.0
		partida.yo().posar(Muneco.Pose.NINGUNA)
	if _vuelta < 0:
		return
	_guiar()
	if not _votado and _tiempo > _inicio(_vuelta) + (ANTES + BAILE) * _pulso(_vuelta) + 0.25 + _espera:
		_votado = true
		votar(_ronda_baile, _tira.resumen(0.0, _tiempo) >= 0.6)


func _en_cada_golpe() -> void:
	_pato.botar(0.16)
	for i in _sueltos.size():
		var brazo := _sueltos[i]
		var salto := create_tween()
		salto.tween_property(brazo, "position:y", 0.45, 0.09)
		salto.tween_property(brazo, "position:y", 0.05, 0.14)
		brazo.rotation.y += 0.7 if i else -0.7
	if monstruo.pose == Muneco.Pose.NINGUNA:
		monstruo.botar(0.08)


# Don Evaristo, o el pato cuando toca, marca cada paso a su hora.
func _guiar() -> void:
	var p := _pulso(_vuelta)
	var base := _inicio(_vuelta) + ANTES * p
	if _dado < _pasos.size() and _tiempo >= base + _pasos[_dado][0] * p - 0.04:
		var cual: String = _pasos[_dado][1]
		_dado += 1
		if _guia == 0:
			monstruo.pose = Muneco.Pose.NINGUNA
			monstruo.pose = POSTURA[cual]
		elif _guia == -1:
			_pato_baila(cual, p)
	if _guia != 0:
		monstruo.pose = Muneco.Pose.DESPISTE
	elif _dado == 0 or _tiempo > base + (_pasos[_dado - 1][0] + 0.75) * p:
		monstruo.pose = Muneco.Pose.NINGUNA


func _pato_baila(cual: String, p: float) -> void:
	var salto := create_tween()
	Sonido.en(_pato, "cuac", 0.0, {"arriba": 1.4, "abajo": 0.7, "izquierda": 0.95, "derecha": 1.1, "vuelta": 1.7}[cual])
	match cual:
		"arriba":
			salto.tween_property(_pato, "position:y", _pato.position.y + 0.8, p * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			salto.tween_property(_pato, "position:y", 0.0, p * 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		"abajo":
			_pato.botar(0.75)
			salto.tween_interval(p * 0.3)
			salto.tween_callback(_pato.botar.bind(0.6))
		"vuelta":
			salto.tween_property(_pato, "rotation:y", TAU, p * 0.8)
			salto.tween_callback(func() -> void: _pato.rotation.y = 0.0)
		_:
			var lado := -1.0 if cual == "izquierda" else 1.0
			salto.tween_property(_pato, "rotation:z", -lado * 0.85, p * 0.25)
			salto.parallel().tween_property(_pato, "position:x", 1.9 + lado * 0.45, p * 0.25)
			salto.tween_interval(p * 0.35)
			salto.tween_property(_pato, "rotation:z", 0.0, p * 0.2)
			salto.parallel().tween_property(_pato, "position:x", 1.9, p * 0.2)


func al_reir() -> void:
	_suena = false
	_tira = null
	partida.marcador.limpiar_capa()
	var mio := partida.yo()
	mio.posar(Muneco.Pose.NINGUNA)
	mio.mirar_desde()
	mio.control = Jugador.Mando.LIBRE
	mio.colocar(mio.position, 0.0)
	partida.pizza.en_cabeza = false
	partida.marcador.fundir(Color.WHITE, 0.4)
	Sonido.musica("salon", 0.8)
	Sonido.en(monstruo, "risa_evaristo", 4.0)
	monstruo.pose = Muneco.Pose.NINGUNA
	monstruo.reir(5.0)
	# Aparta la mesa para dejar libre la puerta.
	create_tween().tween_property(_cabina, "position:x", 3.4, 1.6).set_delay(1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)


func estado() -> Variant:
	return _tiempo if _suena else -1.0


func poner_estado(datos: Variant) -> void:
	if datos is float and datos >= 0.0:
		_arrancar(datos)
