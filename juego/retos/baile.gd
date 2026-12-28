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
const LADO := 1.45
const SITIOS := [-0.875, 0.875, 2.625, -2.625]
## Se baila mirando a la cámara, así que la izquierda de la pantalla es su derecha.
const POSTURA := {
	"arriba": Muneco.Pose.ARRIBA, "abajo": Muneco.Pose.ABAJO, "izquierda": Muneco.Pose.DERECHA,
	"derecha": Muneco.Pose.IZQUIERDA, "vuelta": Muneco.Pose.VUELTA,
}
const DESASTRE := [Muneco.Pose.ARMARIO, Muneco.Pose.POLLO, Muneco.Pose.ROBOT]
const GRITOS := [
	"¡Esas caderas! Y eso que yo no tengo.", "¡Que no decaiga, que ya decaí yo!", "¡Quiero ver huesos sueltos!",
	"¡Esta va por mi viuda, que está en la mesa nueve!", "¡Los de la barra también, que los veo!", "¡Más deprisa, que nos cierran el salón!",
]
const DESPISTES := [
	"¡La suegra me pide un vals! ¡Copien a %s!", "¡Se me ha caído un ojo! ¡Copien a %s mientras lo busco!",
	"¡Voy a por un canapé! ¡Que los guíe %s!", "¡Me llama mi viuda! ¡Hagan lo que haga %s!",
]
const FUNERAL := ["¡Ni uno! ¡En mi entierro se bailó mejor!", "¡Qué desastre! ¡Me ha dado un escalofrío, y yo no tengo nervios!"]

var _pista: ShaderMaterial
var _cabina: Node3D
var _bola: Node3D
var _focos: Array[OmniLight3D] = []
var _pato: Muneco
var _barril: Node3D
var _pato_baja := false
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
	var crema := Casa.madera(Color("cdb6dc"), 0.0, 0.45)
	var noche := Casa.madera(Color("40307c"), 0.35, 0.5)
	adornos.tono = Color("ffd79a")
	adornos.pintar([noche])
	for lado: float in [-1.0, 1.0]:
		adornos.vela(Vector3(lado * 2.7, 2.3, -11.2), 1.5, 4.6, 0.0, Color("ffc4d8"), 0.2)
	adornos.vela(Vector3(0, 2.6, -1.0), 1.1, 5.2, 0.0, Color("ffd9b0"), 0.2)
	_pista = Casa.suelo(3, Color("2a2350"), Color("0f0c22"), 1.0)
	Casa.sala(self, medidas, Casa.papel(Color("2b2166"), Color("46379a"), Color("55407a"), 1.0, 0.95, 4, Color("d9a75a")), Casa.suelo(5, Color("a99ad0"), Color("33265e"), 1.0), Casa.techo(0, Color("221a52"), Color("5a48b0"), Vector2(2.4, 2.5)), crema)
	Casa.vigas(self, medidas, Vector2(2.4, 2.5), crema, Vector2(0.22, 0.22))
	Casa.caja(self, Vector3(0, 0.012, FILA), Vector3(9.0, 0.024, 5.0), _pista, false)
	for lado: float in [-1.0, 1.0]:
		adornos.obra.caja(Vector3(lado * 4.56, 0.015, FILA), Vector3(0.13, 0.035, 5.25), adornos.oro)
		adornos.obra.caja(Vector3(0, 0.015, FILA + lado * 2.56), Vector3(9.25, 0.035, 0.13), adornos.oro)
	_montar_cabina(noche)
	_bola = Casa.mueble(self, "bola", Vector3(0, 3.7, FILA), 0, 1.0, false)
	Casa.caja(self, Vector3(0, 4.45, FILA), Vector3(0.03, 0.8, 0.03), adornos.oro, false)
	for i in 4:
		_focos.append(Casa.luz(self, Vector3([-3.6, -1.2, 1.2, 3.6][i], 3.2, FILA + (0.8 if i % 2 else -1.2)), [Color("ff5f8f"), Color("5fd4ff"), Color("ffd25f"), Color("9a7bff")][i], 2.6, 6.0))
	Casa.foco(self, Vector3(0, 4.4, -5.6), Vector3(0, 1.2, -10.0), Color("dfe8ff"), 5.0, 9.0, 24.0)
	Casa.foco(self, Vector3(0, 4.2, -0.9), Vector3(0, 0.6, FILA), Color("ffe9d0"), 3.4, 9.0, 46.0, true)
	_paredes(crema)
	_invitados()
	_banquete()
	for z: float in [-2.4, -8.6]:
		_guirnalda(z, 4.25)
	_bombillas()
	adornos.rotulo("¡Vivan los novios!", Vector3(0, 3.44, -11.95), 0, 0.52, Color("ffd25f"), -3.0, Color("3b1a4a"))
	colgar_cuadro(Vector3(-5.92, 0.95, -6.2), 90)
	_barril = Casa.mueble(self, "barril", Vector3(4.3, 0, FILA + 0.2))
	_pato = poner_monstruo("pato", Vector3(4.3, 0.88, FILA + 0.2))
	_pato.escala = 1.5
	adornos.polvo(90, Color("ffd9f0"))
	adornos.rincones(0.8)


# La cabina de don Evaristo. Al final se aparta para dejar libre la puerta.
func _montar_cabina(noche: Material) -> void:
	_cabina = Node3D.new()
	_cabina.position = Vector3(0, 0, -9.6)
	add_child(_cabina)
	Casa.caja(_cabina, Vector3(0, 0.2, -0.3), Vector3(4.6, 0.4, 2.2), noche)
	var obra := Obra.new()
	obra.caja(Vector3(0, 0.4, -0.3), Vector3(4.72, 0.06, 2.32), adornos.oro, Basis.IDENTITY, 0.02)
	obra.caja(Vector3(0, 0.03, -0.3), Vector3(4.72, 0.06, 2.32), adornos.oro, Basis.IDENTITY, 0.02)
	for i in 9:
		obra.caja(Vector3(-2.0 + i * 0.5, 0.215, 0.805), Vector3(0.17, 0.17, 0.02), adornos.oro, Basis(Vector3.BACK, PI * 0.25), 0.008)
	obra.cerrar(_cabina, false)
	Casa.mueble(_cabina, "mesa_dj", Vector3(0, 0.42, 0.2))
	for lado: float in [-1.0, 1.0]:
		Casa.mueble(_cabina, "altavoz", Vector3(lado * 1.75, 0.42, 0.1), -lado * 14.0)
	monstruo = poner_monstruo("evaristo", Vector3.ZERO)
	monstruo.reparent(_cabina)
	monstruo.position = Vector3(0, 0.75, -0.55)
	monstruo.flota = 0.09
	monstruo.escala = 1.15


# Columnas doradas, ventanales con cortinas y el telón de detrás de la cabina.
func _paredes(crema: Material) -> void:
	var rosa := Casa.tela(Color("b03a86"))
	var azul := Casa.tela(Color("33398f"))
	for lado: float in [-1.0, 1.0]:
		for i in 4:
			var z := -1.4 - i * 3.2
			adornos.poner("columna", Vector3(lado * 5.92, 0, z), -lado * 90.0, Vector3(1.0, 4.55 / 3.96, 0.85), Color("e9d6ff"), true)
			if i in [1, 2]:
				adornos.poner("aplique", Vector3(lado * 5.66, 2.35, z), -lado * 90.0, 1.2)
		adornos.obra.caja(Vector3(lado * 5.72, 4.5, -6.25), Vector3(0.5, 0.16, 12.5), crema, Basis.IDENTITY, 0.03)
		for z: float in [-3.0, -9.4]:
			adornos.ventana(Vector3(lado * 6.0, 1.15, z), -lado * 90.0, Vector2(1.45, 2.85), crema, Vector2(lado * 0.15, 0.28), 0.75)
			adornos.cortinas(Vector3(lado * 6.0, 4.22, z), -lado * 90.0, 2.5, 4.05, azul)
		# Telón de fondo, a los lados de la puerta.
		var base := Transform3D(Basis.IDENTITY, Vector3(lado * 2.35, 4.62, -12.46))
		adornos.pintar([rosa])
		adornos.obra.cortina(base, 2.9, 4.55, rosa, lado, 0.6, 14, 0.055)
		adornos.obra.caja(Vector3(lado * 3.5, 1.9, -12.3), Vector3(0.7, 0.07, 0.26), adornos.oro, Basis.IDENTITY, 0.03)
		adornos.apoyar("pedestal", Vector3(lado * 2.05, 0, -11.95), 0, Vector3(1.1, 0.95, 1.1), Color("e8c88a"))
		adornos.poner("angelote", Vector3(lado * 2.0, 0.92, -11.95), lado * -16.0, 1.15)
		adornos.poner("fantasmita", Vector3(lado * 3.7, 2.7 + lado * 0.2, -11.6), lado * -22.0, 1.2)
	adornos.obra.guardamalleta(Transform3D(Basis.IDENTITY, Vector3(0, 4.62, -12.42)), 7.9, 0.82, rosa, 5, 0.26)
	adornos.cuadro(Vector3(5.98, 2.35, -6.75), -90, Vector2(0.95, 1.2), 1, true)
	adornos.cuadro(Vector3(5.98, 2.35, -5.65), -90, Vector2(0.95, 1.2), 0, true)
	adornos.rotulo("Bodas, bautizos y entierros", Vector3(5.97, 1.45, -6.2), -90, 0.15, Color("ffd79a"))
	adornos.poner("mascaras", Vector3(5.98, 3.55, -6.2), -90, 1.1)


# Los que llegaron pronto a la boda y ya no se fueron.
func _invitados() -> void:
	for datos: Array in [[-1.0, -3.0, "chistera", ""], [1.0, -3.0, "gorro_fiesta", "chistera"], [-1.0, -9.4, "gorro_fiesta", ""]]:
		var lado: float = datos[0]
		var z: float = datos[1]
		var mesa := Casa.mueble(self, "mesa", Vector3(lado * 5.2, 0, z))
		Casa.mueble(mesa, "candelabro", Vector3(0, 0.78, 0), 0, 0.42, false)
		adornos.poner("flores", Vector3(lado * 5.45, 0.8, z + 0.05), 40, 0.75)
		adornos.poner("copas", Vector3(lado * 4.9, 0.8, z - 0.12), 0, 0.55)
		Casa.mueble(self, "silla", Vector3(lado * 4.6, 0, z + 0.78), -lado * 120.0)
		adornos.invitado(Vector3(lado * 4.6, 0, z + 0.78), -lado * 120.0, datos[2])
		if datos[3]:
			Casa.mueble(self, "silla", Vector3(lado * 4.6, 0, z - 0.78), -lado * 60.0)
			adornos.invitado(Vector3(lado * 4.6, 0, z - 0.78), -lado * 60.0, datos[3])


func _banquete() -> void:
	var mesa_tarta := Casa.mueble(self, "mesa", Vector3(-3.9, 0, -11.2))
	Casa.mueble(mesa_tarta, "tarta", Vector3(0, 0.78, 0), 0, 0.95, false)
	Casa.mueble(self, "mesa", Vector3(3.9, 0, -11.9))
	adornos.poner("copas", Vector3(3.9, 0.8, -11.9), 0, 1.15)
	adornos.apoyar("regalos", Vector3(5.1, 0, -11.75), -30, 1.1)
	adornos.apoyar("regalos", Vector3(-5.25, 0, -10.55), 70)
	adornos.apoyar("planta", Vector3(-5.35, 0, -11.85))
	adornos.poner("globos", Vector3(-2.95, 0, -12.0), 20, 1.15)
	adornos.poner("globos", Vector3(3.05, 0, -12.05), 200, 1.1)
	adornos.poner("globos", Vector3(5.4, 0, -0.7), 90, 1.1)
	adornos.apoyar("pedestal", Vector3(-5.35, 0, -0.65), 0, Vector3(1.0, 0.8, 1.0), Color("e8c88a"))
	adornos.poner("gramofono", Vector3(-5.35, 0.78, -0.65), 150, 1.1)
	adornos.poner("contrabajo", Vector3(-3.9, 0, -0.32), 176, 1.0, Color.WHITE, true, Vector3(-7, 0, 4))
	adornos.apoyar("atril", Vector3(-2.75, 0, -0.75), 190, 0.95)
	Casa.mueble(self, "silla", Vector3(3.6, 0, -0.75), 200)
	adornos.invitado(Vector3(3.6, 0, -0.75), 200, "gorro_fiesta")


# Hilos de bombillas de columna a columna.
func _bombillas() -> void:
	var colores := [Color("ffd25f"), Color("ff8fb4"), Color("8fd8ff"), Color("ffe9c0")]
	for lado: float in [-1.0, 1.0]:
		for tramo in 3:
			for i in 9:
				var t := i / 9.0
				adornos.halo(Vector3(lado * 5.55, 4.12 - 0.5 * sin(t * PI), -1.4 - (tramo + t) * 3.2), 0.2, colores[i % 4], 0.75, 0.0)
	for i in 13:
		adornos.halo(Vector3(-3.7 + i * 0.617, 4.62, -12.1), 0.24, Color("ffd9a0"), 0.7, 0.0)


# Banderines de boda de pared a pared, con su cuerda.
func _guirnalda(z: float, y: float) -> void:
	var colores := [Color("ff7a9c"), Color("ffc145"), Color("7fd8ff"), Color("b8f06a")]
	var forma := PrismMesh.new()
	forma.size = Vector3(0.36, 0.42, 0.02)
	var banderas := MultiMesh.new()
	banderas.transform_format = MultiMesh.TRANSFORM_3D
	banderas.use_colors = true
	banderas.mesh = forma
	banderas.instance_count = 23
	var antes := Vector3(-5.6, y, z)
	for i in 23:
		var t := (i + 0.5) / 23.0
		var donde := Vector3(lerpf(-5.6, 5.6, t), y - 1.5 * t * (1.0 - t) * 1.2, z)
		banderas.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(PI, 0.12 * sin(i * 2.3), (t - 0.5) * 0.35)), donde - Vector3(0, 0.22, 0)))
		banderas.set_instance_color(i, colores[i % 4])
		var tramo := donde - antes
		adornos.obra.caja((donde + antes) * 0.5, Vector3(tramo.length() + 0.01, 0.018, 0.018), adornos.oro, Basis(Vector3.BACK, atan2(tramo.y, tramo.x)), 0.004)
		antes = donde
	var tela := StandardMaterial3D.new()
	tela.vertex_color_use_as_albedo = true
	tela.vertex_color_is_srgb = true
	tela.roughness = 0.9
	tela.emission_enabled = true
	tela.emission = Color("2a1a30")
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = banderas
	nodo.material_override = tela
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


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
	await decir("abelardo", "Se llama «La Macabrena». Pulsen cada flecha cuando llegue al círculo. Si él se despista, copien a quien les diga.")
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
				while guia > 0 and not partida.jugador(guia): # se ha ido: que guíe el siguiente
					guia = guias.pop_back() if guias else 1
			var ronda := nueva_ronda()
			todos("vuelta", [ronda, vuelta, _inventar(vuelta, despiste), guia])
			if despiste:
				partida.decir("evaristo", (DESPISTES.pick_random() % ("el pato" if guia == -1 else partida.nombre_de(guia))).replace(" a el ", " al "), 2.6)
				partida.apuntar(guia, "guia")
			elif vuelta == 4:
				partida.decir("evaristo", "¡Uy! Nada, nada: los brazos, que van a su aire. ¡Sigan, sigan!", 2.6)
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
	await decir("evaristo", "¿Firmar? ¡Con mucho gusto! …Cuando encuentre los brazos. Pasen, pasen.")


func premios() -> Array:
	return [["Bailó como un armario", "tropiezos", 5], ["Coreografía de accidente", "guia", 1], ["Caderas de otro mundo", "aciertos", 5]]


# ---------- Todos ----------

func al_empezar() -> void:
	var mio := partida.yo()
	var a_solas := partida.jugadores().size() == 1
	# Cada puesto tiene su sitio, y nunca es el del medio: taparía a don Evaristo. Así quien llega
	# a mitad del baile encuentra el suyo libre. A solas, el pato va al otro lado.
	var x: float = -LADO if a_solas else SITIOS[mio.puesto % SITIOS.size()]
	mio.control = Jugador.Mando.NADA
	mio.colocar(position + Vector3(x, 0.03, FILA), PI)
	var ojo := position + Vector3(0, 2.0, FILA + 3.35)
	mio.mirar_desde(Transform3D(Basis.looking_at(position + Vector3(0, 0.78, FILA) - ojo), ojo))
	partida.pizza.en_cabeza = true
	partida.marcador.fundir(Color.WHITE, 0.5)
	if a_solas:
		mio.ver_nombre(false)
		_mover_pato(true)
	_tira = Notas.new()
	Marcador.colocar(partida.marcador.capa, _tira, 0.5, 1.0, 0, Marcador.TIRA)
	_tira.juzgada.connect(_nota)
	_pista_texto = Estilo.texto("", 27, Estilo.PIZZA, 0.9, 9)
	_pista_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(partida.marcador.capa, _pista_texto, 0.5, 1.0, 0, Marcador.SOBRE_TIRA)


# El pato deja su barril y se planta en la pista, para guiar a quien baila sin compañía.
# Si luego llega alguien, se aparta: ahí baila esa persona.
func _mover_pato(a_la_pista: bool) -> void:
	if a_la_pista == _pato_baja:
		return
	_pato_baja = a_la_pista
	if is_instance_valid(_barril):
		_barril.queue_free()
	_pato.position = Vector3(LADO if a_la_pista else 4.3, 0.0, FILA)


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
	_mover_pato(guia == -1 or (_pato_baja and partida.jugadores().size() == 1)) # quizá alguien ha llegado o se ha ido a mitad del baile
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
			salto.parallel().tween_property(_pato, "position:x", LADO + lado * 0.45, p * 0.25)
			salto.tween_interval(p * 0.35)
			salto.tween_property(_pato, "rotation:z", 0.0, p * 0.2)
			salto.parallel().tween_property(_pato, "position:x", LADO, p * 0.2)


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
