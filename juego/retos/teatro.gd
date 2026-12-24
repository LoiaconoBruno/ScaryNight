extends Reto
## Sala 6. Concurso de talentos ante la Condesa: se canta, se baila y se esquiva
## a la vez, cambiando de papel. Nada le hace gracia… hasta que llega la pizza.

const PULSO := 60.0 / 128.0
const ENTRADA := 8
## Golpes de cada número: 4 de preparación, 8 de un papel, 2 de cambio, 8 del otro y 2 de respiro.
const NUMERO := 24
const PARTES := [4, 14]
const NUMEROS_POR_ACTO := [2, 2, 1]
const ESCENARIO := 0.6
const FILA := -12.4
const SITIO_CONDESA := Vector3(-1.75, 0.0, -7.9)
const PAPELES := {
	"canta": ["¡CANTA!", Color("ff7a5c")], "baila": ["¡BAILA!", Color("ffc145")], "esquiva": ["¡ESQUIVA!", Color("b8f06a")],
}
const POSTURA := {
	"arriba": Muneco.Pose.ARRIBA, "abajo": Muneco.Pose.ABAJO, "izquierda": Muneco.Pose.DERECHA, "derecha": Muneco.Pose.IZQUIERDA,
	"vuelta": Muneco.Pose.VUELTA, "sapo": Muneco.Pose.CROAC, "salta": Muneco.Pose.ARRIBA, "agacha": Muneco.Pose.ABAJO,
}
const DESASTRE := [Muneco.Pose.ARMARIO, Muneco.Pose.POLLO, Muneco.Pose.ROBOT, Muneco.Pose.PATOSO]
## La familia: dónde se sienta y dónde estorba cuando sube a ayudar.
const FAMILIA := {
	"trasto": [Vector3(4.7, 0.5, -4.3), Vector3(-5.0, 1.5, -13.2)], "remedios": [Vector3(-4.6, 0.0, -4.2), Vector3(-3.5, 0.6, -14.0)],
	"evaristo": [Vector3(3.2, 0.1, -5.9), Vector3(0.0, 0.8, -14.3)], "colmillo": [Vector3(5.2, 0.0, -6.0), Vector3(3.4, 0.6, -13.9)],
	"paquito": [Vector3(-5.2, -0.25, -6.0), Vector3(5.1, 0.6, -12.7)],
}
const OFRECE := {
	"beto": "Su pizza, señora. Llevo toda la noche buscando a alguien que me firme el recibo.",
	"vane": "¿Quiere pizza? Es lo único que no se ha roto hoy. ¿La puedo grabar?",
	"pura": "Coma algo, mujer, que está en los huesos. Y no es una forma de hablar.",
	"ramirez": "No es el wifi, pero también llega tarde.",
}

var acabado := false

var _familia: Dictionary[String, Muneco] = {}
var _telon_fondo: Array[Node3D] = []
var _focos: Array[SpotLight3D] = []
var _tira: Notas
var _rotulo: Label
var _suena := false
var _tiempo := 0.0
var _golpe := -1
var _numero := -1
var _ronda_numero := 0
var _papeles: Dictionary = {}
var _votado := true
var _cambiado := true
var _quieto_en := 0.0
var _tomates: Array[Dictionary] = []
var _acto := 0
var _se_ofrece := false
var _ofrecida_por := 0
var _pizza_abierta: Node3D
var _telefono: Node3D
var _suena_telefono := false


func _init() -> void:
	medidas = Vector3(14, 6.4, 18)
	titulo = "El gran teatro"
	quien = "condesa"
	ambiente = [Color("7a4a78"), 0.46, Color("170a18"), 0.012]
	musica_previa = "teatro_previa"


func amueblar() -> void:
	var oro := Casa.color(Color("b8893e"), 0.45)
	var tablas := Casa.suelo(0, Color("9a6248"), Color("5c3530"))
	Casa.sala(self, medidas, Casa.papel(Color("4a1636"), Color("63204a"), Color("4a2036"), 1.1, 1.0), Casa.suelo(0, Color("5f3048"), Color("34182c")), Casa.color(Color("1c0c1e")), oro)
	Casa.caja(self, Vector3(0, 0.011, -5.0), Vector3(1.7, 0.02, 9.6), Casa.suelo(2, Color("8c1f3c"), Color("d0a04e"), 0.85), false)
	# Escenario con dos rampas: una hacia el público y otra hacia la calle.
	Casa.caja(self, Vector3(0, ESCENARIO * 0.5, -12.9), Vector3(14, ESCENARIO, 4.6), tablas)
	Casa.caja(self, Vector3(0, ESCENARIO, -10.62), Vector3(14, 0.1, 0.12), oro, false)
	_rampa(-10.6, 1.0, 2.2)
	_rampa(-15.2, -1.0, 2.6)
	for i in 5:
		Casa.caja(self, Vector3(-4.8 + i * 2.4, 0.66, -10.72), Vector3(0.3, 0.13, 0.14), Casa.color(Color("ffb75a"), 0.4, 0.5), false)
	var rojo := Casa.color(Color("a81e3a"), 0.95)
	rojo.cull_mode = BaseMaterial3D.CULL_DISABLED
	for lado: float in [-1.0, 1.0]:
		_telon(Vector3(lado * 5.95, 0.6, -10.95), 2.1, 5.2, rojo)
		var medio := _telon(Vector3(lado * 3.5, 0.6, -15.05), 7.0, 5.0, rojo)
		medio.set_meta("lado", lado)
		_telon_fondo.append(medio)
	Casa.caja(self, Vector3(0, 5.7, -10.85), Vector3(14, 1.3, 0.16), rojo, false)
	for i in 14:
		var pico := MeshInstance3D.new()
		var forma := PrismMesh.new()
		forma.size = Vector3(1.0, 0.45, 0.14)
		pico.mesh = forma
		pico.material_override = rojo if i % 2 else oro
		pico.position = Vector3(-6.5 + i, 4.85, -10.84)
		pico.rotation.z = PI
		add_child(pico)
	for fila in 2:
		for lado: float in [-1.0, 1.0]:
			for i in 3:
				Casa.mueble(self, "butaca", Vector3(lado * (3.0 + i * 1.05), 0, -4.4 - fila * 1.75), 180, 1.05)
	Casa.mueble(self, "sillon", SITIO_CONDESA + Vector3(0, 0, 0.25), 180, 1.55)
	monstruo = poner_monstruo("condesa", SITIO_CONDESA + Vector3(0, -0.12, -0.25), 180)
	usable(SITIO_CONDESA + Vector3(0, 1.4, -0.4), _que_ofrecer, func(_quien: Jugador) -> void: avisar("ofrezco"), 1.2)
	for cual: String in FAMILIA:
		var pariente := poner_monstruo(cual, FAMILIA[cual][0], 180)
		pariente.flota = 0.1 if cual in ["trasto", "evaristo"] else 0.0
		_familia[cual] = pariente
	Casa.mueble(self, "microfono", Vector3(0.45, ESCENARIO, -11.4), 180, 0.7, false)
	var mesilla := Casa.mueble(self, "mesa", Vector3(2.3, 0, -17.4), 0, 0.85)
	_telefono = Casa.mueble(mesilla, "telefono", Vector3(0, 0.69, 0), 0, 1.0, false)
	Casa.llama(self, Vector3(-6.2, 3.0, -4.0), Color("ffc98a"), 1.8, 6.0)
	Casa.llama(self, Vector3(6.2, 3.0, -4.0), Color("ffc98a"), 1.8, 6.0)
	_focos.append(Casa.foco(self, Vector3(-4.5, 5.6, -6.0), Vector3(-1.0, 0.8, FILA), Color("ffe6c0"), 5.0, 14.0, 30.0, true))
	_focos.append(Casa.foco(self, Vector3(4.5, 5.6, -6.0), Vector3(1.0, 0.8, FILA), Color("ffd0dc"), 4.0, 14.0, 30.0))
	_focos.append(Casa.foco(self, Vector3(0.8, 5.2, -11.5), SITIO_CONDESA + Vector3(0, 1.4, 0), Color("cfd8ff"), 5.0, 9.0, 20.0))
	colgar_cuadro(Vector3(-6.92, 1.1, -8.6), 90, 1.2)


func _rampa(z: float, sentido: float, ancho: float) -> void:
	var largo := 1.6
	var cuerpo := Casa.caja(self, Vector3(0, ESCENARIO * 0.5 - 0.07, z + sentido * largo * 0.5), Vector3(ancho, 0.14, Vector2(largo, ESCENARIO).length()), Casa.color(Color("7a2440")), false)
	cuerpo.rotation.x = sentido * atan2(ESCENARIO, largo)
	var choque := Casa.choque(self, cuerpo.position, Vector3(ancho, 0.14, Vector2(largo, ESCENARIO).length()))
	choque.rotation.x = cuerpo.rotation.x


# Una tela con pliegues.
func _telon(donde: Vector3, ancho: float, alto: float, material: Material) -> Node3D:
	var tela := SurfaceTool.new()
	tela.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pasos := int(ancho * 14.0)
	for i in pasos + 1:
		var t := i / float(pasos)
		var fase := t * ancho * 11.0
		for y in 2:
			var hondo := 0.09 if y == 0 else 0.05
			tela.set_normal(Vector3(-cos(fase) * 0.75, 0, 1).normalized())
			tela.add_vertex(Vector3((t - 0.5) * ancho, y * alto, sin(fase) * hondo))
	for i in pasos:
		for k: int in [0, 1, 2, 2, 1, 3]:
			tela.add_index(i * 2 + k)
	var nodo := MeshInstance3D.new()
	nodo.mesh = tela.commit()
	nodo.material_override = material
	nodo.position = donde
	add_child(nodo)
	return nodo


# ---------- Jugador 1 ----------

func _inicio(cual: int) -> float:
	return (ENTRADA + cual * NUMERO) * PULSO


func presentar() -> void:
	await esperar(1.2)
	await decir("abelardo", "El gran teatro. La Condesa guarda la llave de la calle y no se ha reído jamás. Ni en su bautizo.")
	todos("plano", "cara")
	await decir("condesa", "Impresionadme.")
	todos("plano", "")
	await decir("abelardo", "Concurso de talentos: se canta, se baila y se esquiva. Cuando oigáis «¡Cambio!», toca otra cosa.")
	await decir("abelardo", "Consejo: no hagáis lo de la reverencia. Os hemos visto.")


func dirigir() -> void:
	for acto in NUMEROS_POR_ACTO.size():
		todos("acto", acto)
		await esperar(0.3)
		todos("cancion")
		for cual: int in NUMEROS_POR_ACTO[acto]:
			var ronda := nueva_ronda()
			todos("numero", [ronda, cual, _repartir_papeles(acto)])
			if acto == 1 and cual == 1:
				partida.decir("trasto", "¡Yo ayudo! ¡Yo tiro cosas!", 1.8)
			var votos := await esperar_votos(_inicio(cual) + 23.0 * PULSO + 0.8 - _tiempo)
			_animar(votos)
			await esperar(_inicio(cual + 1) - 2.0 * PULSO - _tiempo)
		await _veredicto(acto)
	await _esperar_la_pizza()
	await _la_pizza()


func _repartir_papeles(acto: int) -> Dictionary:
	var reparto := {}
	var orden := PAPELES.keys()
	orden.shuffle()
	var i := 0
	for alguien in partida.jugadores():
		var uno: String = orden[i % 3]
		var dos: String = orden[(i + 1 + randi() % 2) % 3]
		reparto[alguien.id] = [[uno, _notas_de(uno, acto)], [dos, _notas_de(dos, acto)]]
		i += 1
	return reparto


# Cada nota: en qué golpe cae, qué tecla es y cuántos golpes dura.
func _notas_de(papel: String, acto: int) -> Array:
	var notas: Array = []
	match papel:
		"canta":
			if randf() < 0.4:
				for b: float in [0.0, 1.0, 2.0, 4.0, 5.0, 6.0]:
					notas.append([b, "sapo", 0.0])
			else:
				var fuerte := randf() < 0.5
				notas = [[0.0, "grita" if fuerte else "susurra", 2.7], [4.0, "susurra" if fuerte else "grita", 2.7]]
		"baila":
			for b: float in ([0.0, 1.0, 2.0, 4.0, 5.0, 6.0] if acto < 2 else [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0]):
				notas.append([b, ["arriba", "abajo", "izquierda", "derecha"].pick_random(), 0.0])
			notas[-1][1] = "vuelta"
		"esquiva":
			for b: float in ([0.0, 2.0, 4.0, 6.0] if acto == 0 else [0.0, 1.5, 3.0, 4.5, 6.0]):
				notas.append([b, ["salta", "agacha"].pick_random(), 0.0])
	return notas


# La Condesa no se ríe: la barra sube para dar esperanzas y no llega nunca.
func _animar(votos: Dictionary[int, bool]) -> void:
	todos("_notas", votos.duplicate())
	for id in votos:
		partida.apuntar(id, "aciertos" if votos[id] else "fallos")
	var bien := votos.values().count(true) / float(maxi(votos.size(), 1))
	partida.sumar(minf(24.0 + 20.0 * bien, 88.0 - partida.risa))


func _veredicto(acto: int) -> void:
	todos("silencio")
	todos("plano", "cara")
	await esperar(0.8)
	for i in 4:
		partida.sumar((96.0 - partida.risa) * 0.5)
		await esperar(0.45)
	await esperar(0.9)
	partida.vaciar_risa()
	todos("nada")
	match acto:
		0:
			await decir("condesa", "Siguiente.")
			todos("plano", "familia")
			await decir("remedios", "¡Esto no hay quien lo salve! ¡Familia, al escenario!")
			await decir("evaristo", "¡Yo pongo los brazos! ¿Alguien ha visto mis brazos?")
		1:
			await decir("condesa", "Ahora sois más. Y es peor.")
			todos("plano", "familia")
			await decir("colmillo", "¡Dejadme a mí! ¡BUUU! …¿Nada? ¿Ni un poquito?")
			await decir("paquito", "¿Y si nos escondemos? A mí se me da bien.")
		2:
			await decir("condesa", "Se acabó. Abelardo, saca las perchas.")


func _esperar_la_pizza() -> void:
	todos("rendirse")
	await decir("abelardo", "Bueno. Ha sido un placer. Id eligiendo percha.")
	var espera := 0.0
	while _ofrecida_por == 0:
		await esperar(0.5)
		espera += 0.5
		if partida.pizza.lleva == 0 and fmod(espera, 8.0) == 0.0:
			partida.pizza.dar(partida.jugadores().pick_random().id)
		if is_equal_approx(espera, 6.0):
			soltar("abelardo", "Y llevaos esa pizza, que huele a derrota. O dádsela a alguien. Yo qué sé.")
		elif fmod(espera, 14.0) == 0.0:
			soltar("abelardo", "La Condesa no ha cenado. Lleva sin cenar desde 1726. Lo digo por decir.")


func al_avisar(id: int, clave: String, _datos: Variant) -> void:
	if clave == "ofrezco" and _se_ofrece and _ofrecida_por == 0 and partida.pizza.lleva == id:
		_ofrecida_por = id


func _la_pizza() -> void:
	var quien_ofrece := partida.jugador(_ofrecida_por)
	partida.apuntar(_ofrecida_por, "ofrecio")
	todos("ofrece", _ofrecida_por)
	var voz: String = quien_ofrece.personaje().id if quien_ofrece else "beto"
	await decir(voz, OFRECE[voz])
	await decir("abelardo", "No. No, no, no. A la Condesa no se le da de comer.")
	todos("plano", "cara")
	await esperar(1.6)
	await decir("condesa", "…La pedí yo.")
	todos("plano", "familia")
	todos("asombro")
	await decir("abelardo", "¿¡USTED!?")
	todos("abrir")
	await decir("condesa", "Tenía hambre. A ver.")
	await esperar(0.6)
	todos("plano", "cara")
	await decir("condesa", "Está helada.")
	await esperar(1.4)
	await decir("condesa", "Y tiene piña.")
	await esperar(2.6)
	todos("tic")
	await esperar(1.3)
	await decir("condesa", "Pf.", 0.8)
	todos("tic")
	await esperar(0.7)
	await decir("condesa", "Pffff…", 1.0)
	partida.sumar(100.0)


func celebrar() -> void:
	partida.decir("condesa", "¡JA! ¡JA, JA, JA! ¡PIÑA! ¡LE HAN PUESTO PIÑA!", 4.0)
	await esperar(4.6)
	await decir("abelardo", "Se ha reído. Trescientos años esperando… y era la piña.")
	todos("firma")
	await decir("condesa", "Trae ese recibo, que lo firmo. Propina no hay.", 3.4)
	await esperar(1.6)
	todos("calle")
	await decir("abelardo", "Se ha roto la maldición. La puerta está abierta. Ya podéis iros… Bueno, si queréis. Que tampoco hay prisa.")


func premios() -> Array:
	return [["Le dio de cenar a una condesa", "ofrecio", 1], ["Tomate de oro", "tomatazos", 3], ["Estrella de la noche", "aciertos", 3]]


## Tras los premios: salen a la calle y suena el teléfono.
func terminar() -> void:
	for i in 60:
		var fuera := partida.jugadores().filter(func(j: Jugador) -> bool: return j.global_position.z < position.z - medidas.z - 0.5)
		if fuera.size() == partida.jugadores().size() or (i > 24 and fuera):
			break
		await esperar(0.5)
	await esperar(1.2)
	todos("telefono")
	await esperar(3.0)
	await decir("telefono", "¿Es la pizzería? Quería una familiar. Sin prisa.")
	await decir("telefono", "Es para la casa de enfrente. La de Doña Pura.")
	if partida.jugadores().any(func(j: Jugador) -> bool: return j.personaje().id == "pura"):
		await decir("pura", "¿La mía? …Pero si yo vivo sola.")
	else:
		await decir("abelardo", "Qué raro. Doña Pura vive sola.")
	todos("ventana")
	await esperar(2.2)
	todos("fin", partida.titulos)


# ---------- Todos ----------

func quien_habla(cual: String) -> Node3D:
	if _familia.has(cual):
		return _familia[cual]
	if cual == "telefono":
		return _telefono
	for alguien in partida.jugadores():
		if alguien.personaje().id == cual:
			return alguien.figura
	return super(cual)


func al_empezar() -> void:
	var mio := partida.yo()
	var orden := partida.jugadores().map(func(j: Jugador) -> int: return j.puesto)
	orden.sort()
	var x := (orden.find(mio.puesto) - (orden.size() - 1) * 0.5) * 1.75
	mio.colocar(position + Vector3(x, ESCENARIO + 0.03, FILA), PI)
	mio.control = Jugador.Mando.NADA
	partida.pizza.en_cabeza = true
	_plano("escena")


# Los planos de la función: el escenario, la cara de la Condesa o la familia.
func _plano(cual: String) -> void:
	var mio := partida.yo()
	match cual:
		"escena":
			_mirar(Vector3(0.8, 2.15, -7.0), Vector3(0.05, 1.2, FILA), 47.0)
		"cara":
			_mirar(SITIO_CONDESA + Vector3(0.75, 1.75, -2.5), SITIO_CONDESA + Vector3(0, 1.62, 0), 40.0)
		"familia":
			_mirar(Vector3(0.0, 2.0, -8.4), Vector3(0, 1.6, -13.4), 62.0)
		"calle":
			_mirar(Vector3(0, 1.7, -19.6), Vector3(1.6, 1.9, -29.0), 55.0)
		_:
			mio.mirar_desde()


func _mirar(donde: Vector3, hacia: Vector3, angulo: float) -> void:
	partida.yo().mirar_desde(Transform3D(Basis.looking_at(hacia - donde), position + donde), angulo)


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"plano": _plano(datos)
		"acto": _empezar_acto(datos)
		"cancion": _arrancar(0.0)
		"numero": _nuevo_numero(datos[0], datos[1], datos[2])
		"silencio":
			_suena = false
			_quitar_tira()
			_limpiar_tomates()
			partida.yo().posar(Muneco.Pose.NINGUNA)
			Sonido.musica("", 0.2)
			Sonido.efecto("redoble", -2.0)
		"nada":
			Sonido.efecto("trombon", 0.0)
			monstruo.pose = Muneco.Pose.NINGUNA
		"rendirse": _rendirse()
		"ofrece": _ofrecer(datos)
		"asombro":
			Sonido.efecto("asombro", 2.0)
			for pariente: Muneco in _familia.values():
				pariente.botar(0.4)
				pariente.temblar(1.5)
		"abrir": _abrir_caja()
		"tic":
			monstruo.temblar(0.7)
			monstruo.botar(0.05)
			Sonido.en(monstruo, "pf", 0.0)
		"firma": _firmar()
		"calle": _abrir_calle()
		"telefono":
			_suena_telefono = true
			_timbre()
		"ventana":
			_suena_telefono = false
			_plano("calle")
			partida.yo().control = Jugador.Mando.NADA
			_silueta()
		"fin": _fin(datos)


func _empezar_acto(acto: int) -> void:
	_acto = acto
	_plano("escena")
	if acto >= 1:
		for cual: String in _familia:
			var pariente := _familia[cual]
			var paso := create_tween()
			paso.tween_property(pariente, "position", FAMILIA[cual][1], 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pariente.rotation.y = 0.0
		_familia.paquito.ponerse("cubo", 0.0, 1.5)
	if _tira:
		return
	_tira = Notas.new()
	_tira.micro = true
	Marcador.colocar(partida.marcador.capa, _tira, 0.5, 1.0, 0, Marcador.TIRA)
	_tira.juzgada.connect(_nota)
	_rotulo = Estilo.texto("", 46, Estilo.PIZZA, 1.2, 14)
	_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(partida.marcador.capa, _rotulo, 0.5, 1.0, 0, Marcador.SOBRE_TIRA)


func _arrancar(desde: float) -> void:
	_suena = true
	_tiempo = desde
	_golpe = -1
	_numero = -1
	_votado = true
	_papeles = {}
	Sonido.musica("teatro", 0.0, 0.0, desde)


func _nuevo_numero(ronda: int, cual: int, papeles: Dictionary) -> void:
	_ronda_numero = ronda
	_numero = cual
	_papeles = papeles
	_cambiado = false
	_votado = not papeles.has(partida.yo().id)
	if _tira:
		_tira.vaciar()
	for id: int in papeles:
		for parte in 2:
			var base: float = _inicio(cual) + PARTES[parte] * PULSO
			for nota: Array in papeles[id][parte][1]:
				var t: float = base + nota[0] * PULSO
				if _tira and id == partida.yo().id:
					_tira.poner(t, nota[1], nota[2] * PULSO)
				if nota[1] in ["salta", "agacha"]:
					_tomates.append({"t": t, "id": id, "bajo": nota[1] == "salta", "nodo": null})
	_poner_rotulo(0)
	for id: int in papeles:
		var alguien := partida.jugador(id)
		if alguien and not alguien.es_mio:
			alguien.mostrar(PAPELES[papeles[id][0][0]][0], PAPELES[papeles[id][0][0]][1])


func _poner_rotulo(parte: int) -> void:
	if not _rotulo or not _papeles.has(partida.yo().id):
		return
	var papel: Array = PAPELES[_papeles[partida.yo().id][parte][0]]
	_rotulo.text = papel[0]
	_rotulo.add_theme_color_override("font_color", papel[1])


func _nota(nota: Dictionary, bien: bool) -> void:
	var mio := partida.yo()
	if nota.k == "salta" and bien:
		mio.velocity.y = 4.2
	if not bien and nota.k in ["salta", "agacha"]:
		partida.apuntar_mio("tomatazos")
		mio.ponerse("tomate", 2.5)
		mio.posar(Muneco.Pose.PATOSO)
		Sonido.efecto("tomatazo", 0.0, randf_range(0.9, 1.1))
	elif nota.d <= 0.0:
		mio.posar(Muneco.Pose.NINGUNA)
		mio.posar(POSTURA[nota.k] if bien else DESASTRE.pick_random())
		if nota.k == "sapo" and bien:
			Sonido.efecto("croac", -4.0, randf_range(0.9, 1.15))
		else:
			Sonido.efecto("paso_baile" if bien else "tropiezo", -9.0)
	_quieto_en = _tiempo + PULSO * 0.8


func _process(delta: float) -> void:
	if _acto >= 1 and _suena:
		_familia.trasto.position.x = -5.0 + sin(_tiempo * 1.3) * 0.7
	if not _suena or not partida:
		return
	_tiempo = Sonido.al_compas("teatro", _tiempo + delta)
	var golpe := floori(_tiempo / PULSO)
	if golpe != _golpe:
		_golpe = golpe
		_en_cada_golpe()
	_mover_tomates()
	if not _tira or _numero < 0:
		return
	_tira.tiempo = _tiempo
	var mio := partida.yo()
	var sujeta := false
	var ahora := _tira.actual()
	if not ahora.is_empty() and ahora.d > 0.0 and _tiempo >= ahora.t:
		sujeta = _tira.sujeta(ahora.k)
		mio.posar((Muneco.Pose.GRITA if ahora.k == "grita" else Muneco.Pose.SUSURRA) if sujeta else Muneco.Pose.NINGUNA)
	if not sujeta and _quieto_en > 0.0 and _tiempo > _quieto_en:
		_quieto_en = 0.0
		mio.posar(Muneco.Pose.NINGUNA)
	if not _cambiado and _tiempo > _inicio(_numero) + 12.4 * PULSO:
		_cambiado = true
		_poner_rotulo(1)
		partida.marcador.gritar("¡CAMBIO!", Estilo.PIZZA, 0.5)
		Sonido.efecto("cambio", -2.0)
	if not _votado and _tiempo > _inicio(_numero) + 22.4 * PULSO:
		_votado = true
		votar(_ronda_numero, _tira.resumen(0.0, _tiempo) >= 0.55)


func _en_cada_golpe() -> void:
	for i in _focos.size() - 1:
		_focos[i].light_energy = 5.4 if (_golpe + i) % 2 == 0 else 3.6
	for alguien in partida.jugadores():
		if alguien.figura.pose == Muneco.Pose.GRITA:
			Sonido.en(alguien, "canta_fuerte", -4.0, [1.0, 1.26, 1.5, 1.12][_golpe % 4])
		elif alguien.figura.pose == Muneco.Pose.SUSURRA:
			Sonido.en(alguien, "canta_flojo", -5.0, [1.0, 1.26, 1.5, 1.12][_golpe % 4])
	if _acto == 0:
		return
	# La familia ayuda. Es peor.
	_familia.remedios.compas(_golpe)
	_familia.evaristo.botar(0.14)
	_familia.paquito.botar(0.2)
	if _golpe % 4 == 0:
		_familia.colmillo.pose = [Muneco.Pose.TERROR, Muneco.Pose.DIVA, Muneco.Pose.YOGA, Muneco.Pose.POLLO, Muneco.Pose.SALUDA].pick_random()
		_familia.evaristo.poner_brazos(_golpe % 8 != 0)
	if _golpe % 8 == 5:
		_mueble_volador()
	if _tira:
		_tira.pivot_offset = _tira.size * 0.5
		create_tween().tween_property(_tira, "rotation", deg_to_rad([0.0, 1.6, 0.0, -1.6][_golpe % 4] * _acto), 0.15)


func _mueble_volador() -> void:
	_familia.trasto.gesto_lanzar(0.6)
	var cosa := Modelo.traer(["silla", "cojin", "jarron", "lampara", "pato"].pick_random())
	add_child(cosa)
	cosa.position = _familia.trasto.position + Vector3.UP * 1.2
	var vuelo := create_tween()
	vuelo.tween_property(cosa, "position", Vector3(6.4, randf_range(1.6, 3.4), -13.6), 1.1)
	vuelo.parallel().tween_property(cosa, "rotation", Vector3(5, 8, 3), 1.1)
	vuelo.tween_callback(cosa.queue_free)


func _mover_tomates() -> void:
	for tomate in _tomates:
		var falta: float = tomate.t - _tiempo
		if falta > 0.95:
			continue
		if not tomate.nodo:
			tomate.nodo = Modelo.traer("tomate")
			add_child(tomate.nodo)
			tomate.x = randf_range(-3.5, 3.5)
			Sonido.en(tomate.nodo, "lanzar", -8.0, 1.3)
		var alguien := partida.jugador(tomate.id)
		if not alguien or falta < -0.22:
			tomate.nodo.queue_free()
			tomate.nodo = null
			tomate.t = INF
			continue
		var avance: float = 1.0 - falta / 0.95
		var meta := alguien.global_position - position
		meta.y = ESCENARIO + (0.35 if tomate.bajo else 1.45)
		tomate.nodo.position = Vector3(tomate.x, 1.3, -5.5).lerp(meta, avance) + Vector3.UP * sin(minf(avance, 1.0) * PI) * 0.9
		tomate.nodo.rotation = Vector3(_tiempo * 9.0, _tiempo * 5.0, 0)
	_tomates = _tomates.filter(func(t: Dictionary) -> bool: return t.t < INF)


func _limpiar_tomates() -> void:
	for tomate in _tomates:
		if tomate.nodo:
			tomate.nodo.queue_free()
	_tomates.clear()


func _quitar_tira() -> void:
	if _tira:
		_tira.queue_free()
		_rotulo.queue_free()
	_tira = null
	_rotulo = null


# ---------- El final ----------

func _rendirse() -> void:
	_se_ofrece = true
	partida.pizza.en_cabeza = false
	partida.penumbra(0.45, 1.5)
	for i in 2:
		create_tween().tween_property(_focos[i], "light_energy", 0.8, 1.5)
	for pariente: Muneco in _familia.values():
		pariente.pose = Muneco.Pose.NINGUNA
		pariente.compas(0)
	_familia.evaristo.poner_brazos(true)
	var mio := partida.yo()
	mio.mirar_desde()
	mio.control = Jugador.Mando.LIBRE
	mio.colocar(mio.position, PI)
	Sonido.musica("silencio", 1.0)


func _que_ofrecer(jugador: Jugador) -> String:
	return "Ofrecerle la pizza a la Condesa" if _se_ofrece and jugador.lleva_pizza() else ""


func _ofrecer(_id: int) -> void:
	_se_ofrece = false
	Sonido.musica("", 0.5)
	partida.yo().control = Jugador.Mando.QUIETO


func _abrir_caja() -> void:
	partida.pizza.lleva = 0
	partida.pizza.visible = false
	partida.pizza.en_juego = false
	_pizza_abierta = Modelo.traer("pizza")
	add_child(_pizza_abierta)
	_pizza_abierta.position = SITIO_CONDESA + Vector3(0, 1.02, -0.95)
	_pizza_abierta.rotation.y = PI
	Sonido.en(_pizza_abierta, "caja_abre", 0.0)


func al_reir() -> void:
	_se_ofrece = false
	_quitar_tira()
	partida.penumbra(1.9, 0.4)
	partida.marcador.fundir(Color(1, 0.95, 0.8, 0.9), 0.8)
	partida.yo().sacudir(1.0)
	_plano("cara")
	monstruo.reir(9.0)
	Sonido.musica("final", 0.3)
	Sonido.en(monstruo, "risa_condesa", 6.0)
	for foco in _focos:
		foco.light_energy = 6.0
	for pariente: Muneco in _familia.values():
		pariente.reir(9.0)
	for alguien in partida.jugadores():
		alguien.figura.reir(4.0)
	_confeti()
	create_tween().tween_callback(func() -> void: _plano("familia")).set_delay(2.6)


func _confeti() -> void:
	for lado: float in [-1.0, 1.0]:
		var nube := CPUParticles3D.new()
		nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nube.amount = 90
		nube.lifetime = 5.0
		nube.one_shot = true
		nube.explosiveness = 0.85
		nube.direction = Vector3(-lado * 0.5, 1, 0.3)
		nube.spread = 38.0
		nube.initial_velocity_min = 5.0
		nube.initial_velocity_max = 9.5
		nube.gravity = Vector3(0, -3.2, 0)
		nube.damping_min = 0.6
		nube.damping_max = 1.4
		nube.angular_velocity_min = -300.0
		nube.angular_velocity_max = 300.0
		nube.position = Vector3(lado * 5.2, 1.0, -11.6)
		var papelito := BoxMesh.new()
		papelito.size = Vector3(0.09, 0.012, 0.06)
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		papelito.material = material
		nube.mesh = papelito
		var tonos := Gradient.new()
		tonos.colors = PackedColorArray([Color("ffc145"), Color("ff7a9c"), Color("7fd8ff"), Color("b8f06a")])
		tonos.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
		nube.color_initial_ramp = tonos
		add_child(nube)


func _firmar() -> void:
	_plano("cara")
	var papel := Estilo.panel(Color("fff7e6"), 4, 34)
	var letras := VBoxContainer.new()
	letras.add_theme_constant_override("separation", 4)
	for linea: Array in [["Recibo", 34, 1.2], ["Mansión Malasombra", 20, 0.5], ["1 familiar con piña", 20, 0.2], ["Entrega: 6 horas tarde", 20, 0.2], ["Temperatura: polar", 20, 0.2], ["Firmado:", 20, 0.5]]:
		letras.add_child(Estilo.texto(linea[0], linea[1], Color("3b1a2a"), linea[2]))
	var firma := Estilo.texto("La Condesa", 44, Color("7a1f5c"), 0.2)
	firma.rotation = -0.05
	firma.visible_ratio = 0.0
	letras.add_child(firma)
	papel.add_child(letras)
	Marcador.colocar(partida.marcador.capa, papel, 0.97, 0.45)
	papel.rotation = 0.04
	Sonido.efecto("papel", 0.0)
	var paso := create_tween()
	paso.tween_interval(1.0)
	paso.tween_callback(func() -> void: Sonido.efecto("firma", 0.0))
	paso.tween_property(firma, "visible_ratio", 1.0, 0.9)
	paso.tween_interval(2.6)
	paso.tween_property(papel, "modulate:a", 0.0, 0.4)
	paso.tween_callback(papel.queue_free)


# Se abre el telón del fondo, la puerta de la calle, y ya es de día.
func _abrir_calle() -> void:
	partida.yo().mirar_desde()
	partida.yo().colocar(partida.yo().position, 0.0)
	partida.yo().control = Jugador.Mando.LIBRE
	partida.marcador.poner_risa(0.0, "")
	for tela in _telon_fondo:
		var paso := create_tween().set_parallel()
		paso.tween_property(tela, "scale:x", 0.34, 1.6).set_trans(Tween.TRANS_SINE)
		paso.tween_property(tela, "position:x", float(tela.get_meta("lado")) * 5.8, 1.6).set_trans(Tween.TRANS_SINE)
	Sonido.efecto("telon", 0.0)
	_hacer_calle()
	partida.marcador.poner_sala("", "6:00")
	await esperar(1.2)
	puerta.abrir()
	partida.amanecer(Color("f7c9a4"), 2.5)
	for cual: String in _familia:
		_familia[cual].pose = Muneco.Pose.SALUDA


var _ventana: MeshInstance3D
var _sombra: Node3D


func _hacer_calle() -> void:
	var calle := Node3D.new()
	calle.position.z = -medidas.z - Casa.ENTRE
	add_child(calle)
	var hierba := Casa.color(Color("6d8a4c"))
	Casa.caja(calle, Vector3(0, -0.1, -14), Vector3(70, 0.2, 30), hierba)
	Casa.caja(calle, Vector3(0, -0.04, -2.6), Vector3(2.0, 0.12, 5.6), Casa.color(Color("b59a90")), false)
	Casa.caja(calle, Vector3(0, -0.03, -6.7), Vector3(70, 0.12, 2.8), Casa.color(Color("5b5068")), false)
	for i in 14:
		Casa.caja(calle, Vector3(i * 2.6 - 17.0, 0.035, -6.7), Vector3(1.2, 0.01, 0.12), Casa.color(Color("ffe2b0")), false)
	# El cielo y las colinas de detrás.
	var cielo := MeshInstance3D.new()
	cielo.mesh = SphereMesh.new()
	cielo.scale = Vector3.ONE * 124.0
	cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cielo.material_override = ShaderMaterial.new()
	(cielo.material_override as ShaderMaterial).shader = preload("res://juego/casa/amanecer.gdshader")
	cielo.position = Vector3(0, 0, -12)
	calle.add_child(cielo)
	for colina: Array in [[-17.0, 15.0, 4.6, "6a5a74"], [14.0, 19.0, 3.4, "7c6276"], [0.0, 26.0, 2.6, "58506c"]]:
		var loma := MeshInstance3D.new()
		loma.mesh = SphereMesh.new()
		loma.scale = Vector3(colina[1] * 2.0, colina[2] * 2.0, 8.0)
		loma.position = Vector3(colina[0], -0.4, -33.0)
		loma.material_override = Casa.color(Color(colina[3]))
		calle.add_child(loma)
	# La fachada de la mansión, para quien mire atrás.
	var piedra := Casa.color(Color("4b3a5e"))
	for lado: float in [-1.0, 1.0]:
		Casa.caja(calle, Vector3(lado * (Casa.PUERTA.x * 0.5 + 8.0), 4.5, 0.05), Vector3(16.0, 9.0, 0.3), piedra, false)
		for i in 2:
			for alto: float in [2.0, 5.6]:
				var hueco := Vector3(lado * (3.4 + i * 3.6), alto, -0.14)
				Casa.caja(calle, hueco, Vector3(1.5, 2.0, 0.1), Casa.color(Color("2a1c38")), false)
				Casa.caja(calle, hueco + Vector3(0, 0, -0.04), Vector3(1.2, 1.7, 0.08), Casa.color(Color("ffc870"), 0.6, 0.55 if (i + int(alto)) % 2 else 0.0), false)
	Casa.caja(calle, Vector3(0, 5.8, 0.05), Vector3(Casa.PUERTA.x, 6.4, 0.3), piedra, false)
	# Nadie se pierde por el campo.
	for lado: float in [-1.0, 1.0]:
		Casa.choque(calle, Vector3(lado * 7.0, 1.5, -5.0), Vector3(0.3, 3.0, 12.0))
		for i in 3:
			Casa.mueble(calle, "valla", Vector3(lado * (2.35 + i * 2.2), 0, -4.9), 0, 1.0, false)
		for i in 5:
			Casa.mueble(calle, "valla", Vector3(1.8 + lado * (2.0 + i * 2.2), 0, -9.0), 0, 1.0, false)
	Casa.choque(calle, Vector3(0, 1.5, -8.0), Vector3(16, 3.0, 0.3))
	for arbol: Array in [[-5.6, -13.5, 1.15], [-9.4, -10.8, 0.9], [7.6, -14.2, 1.3], [11.2, -11.4, 1.0], [-5.4, -3.0, 0.75], [6.0, -2.6, 0.8]]:
		Casa.mueble(calle, "arbol", Vector3(arbol[0], 0, arbol[1]), arbol[0] * 40.0, arbol[2], false)
	Casa.mueble(calle, "buzon", Vector3(0.55, 0, -8.6), 0, 1.0, false)
	# La casa de enfrente, la de Doña Pura.
	var casita := Casa.mueble(calle, "casita", Vector3(1.8, 0, -12.5), 0, 1.0, false)
	Casa.caja(calle, Vector3(0.4, -0.04, -9.6), Vector3(1.1, 0.12, 2.6), Casa.color(Color("d8b8a6")), false)
	_ventana = Casa.caja(casita, Vector3(1.0, 1.85, 1.44), Vector3(1.3, 1.1, 0.04), Casa.color(Color("2b2440")), false)
	_sombra = Node3D.new()
	_sombra.position = Vector3(1.0, 1.35, 1.48)
	_sombra.visible = false
	casita.add_child(_sombra)
	var negro := Casa.color(Color("120818"))
	negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bola := MeshInstance3D.new()
	bola.mesh = SphereMesh.new()
	bola.scale = Vector3(0.36, 0.42, 0.05)
	bola.position.y = 0.62
	bola.material_override = negro
	_sombra.add_child(bola)
	Casa.caja(_sombra, Vector3(0, 0.24, 0), Vector3(0.62, 0.4, 0.04), negro, false)
	for lado: float in [-1.0, 1.0]:
		var cuerno := Casa.caja(_sombra, Vector3(lado * 0.17, 0.85, 0), Vector3(0.07, 0.24, 0.03), negro, false)
		cuerno.rotation.z = -lado * 0.4
	Casa.luz(calle, Vector3(6.5, 5.0, -8.5), Color("ffc98f"), 4.2, 16.0)
	Casa.luz(calle, Vector3(-5.0, 4.0, -3.5), Color("ff9f8a"), 1.8, 14.0)


func _timbre() -> void:
	while _suena_telefono:
		Sonido.en(_telefono, "telefono", 6.0)
		var paso := create_tween()
		for k in 10:
			paso.tween_property(_telefono, "rotation:z", 0.12 if k % 2 else -0.12, 0.06)
		await esperar(2.4)


# En la casa de alguien que vive sola se enciende una luz. Y hay alguien.
func _silueta() -> void:
	Sonido.musica("", 0.2)
	await esperar(0.7)
	(_ventana.material_override as StandardMaterial3D).albedo_color = Color("ffe08a")
	(_ventana.material_override as StandardMaterial3D).emission_enabled = true
	(_ventana.material_override as StandardMaterial3D).emission = Color("ffd060")
	Sonido.efecto("clic", 0.0)
	await esperar(0.6)
	_sombra.visible = true
	Sonido.efecto("susto_final", 2.0)


func _fin(titulos: Array) -> void:
	partida.marcador.oscurecer(0.96, 0.25)
	await esperar(0.9)
	acabado = true
	Sonido.musica("tema", 1.5)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	caja.add_child(_centrado("ScaryNight", 76, Estilo.PIZZA, 1.5))
	caja.add_child(_centrado("Habéis salido. Esta vez." if partida.jugadores().size() > 1 else "Has salido. Esta vez.", 26, Estilo.HUESO, 0.5))
	if titulos:
		caja.add_child(HSeparator.new())
	for titulo: Array in titulos:
		caja.add_child(_centrado("%s: %s" % [titulo[1], titulo[0]], 20, Estilo.SUAVE, 0.3))
	caja.add_child(HSeparator.new())
	caja.add_child(_centrado("Pulsa Intro para volver a jugar" if manda() else "Quien creó la partida puede empezar otra", 22, Estilo.PIZZA, 0.6))
	Marcador.colocar(partida.marcador.capa, caja, 0.5, 0.5)


func _centrado(texto: String, tam: int, tono: Color, gordo: float) -> Label:
	var letra := Estilo.texto(texto, tam, tono, gordo, 8)
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return letra


func _unhandled_input(evento: InputEvent) -> void:
	if acabado and manda() and evento.is_action_pressed("empezar"):
		get_viewport().set_input_as_handled()
		partida.otra_vez()


func estado() -> Variant:
	return [_acto, _tiempo if _suena else -1.0, _se_ofrece]


func poner_estado(datos: Variant) -> void:
	if not datos is Array or not jugando():
		return
	if datos[2]:
		_empezar_acto(datos[0])
		_quitar_tira()
		_rendirse()
	elif datos[1] >= 0.0:
		_empezar_acto(datos[0])
		_arrancar(datos[1])
