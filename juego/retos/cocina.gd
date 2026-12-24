extends Reto
## Sala 2. Remedios dirige un coro de sapos al que le faltan voces. En cada verso
## a cada uno le toca gritar, susurrar o hacer de sapo.

const PULSO := 60.0 / 112.0
const CALDERO := Vector3(0, 0, -6.3)
## Cuánto se abre el corro con uno, dos, tres y cuatro cantantes, en radianes.
const CORRO: Array[float] = [0.0, 1.9, 2.1, 2.2]
const ENTRADA := 8
const VERSO := 12
const CANTO := 8
const LETRA := [
	"Echa al caldero un calcetín", "que llevas puesto desde abril.", "Remueve, remueve, que huele fatal,", "y si se mueve… ¡échale sal!",
	"Ponle una uña del tío Martín", "y la peluca de un bailarín.", "Remueve, remueve, que empieza a toser,", "y si te habla… ¡ponte a correr!",
	"Dale tres vueltas con un zapato", "y pide perdón al señor gato.", "Remueve, remueve, que sabe a pared,", "y si pregunta… ¡yo no lo sé!",
]
const PAPELES := {
	"grita": ["¡GRITA!", "Mantén la flecha arriba", Color("ff7a5c")],
	"susurra": ["susurra…", "Mantén la flecha abajo", Color("a9c4ff")],
	"sapo": ["¡HAZ DE SAPO!", "Toca una flecha de lado en cada nota", Color("8dd06a")],
}
const LARGAS := [[[0.0, 2.6], [4.0, 2.8]], [[0.0, 1.5], [2.0, 1.5], [4.0, 2.8]], [[1.0, 2.4], [4.0, 1.4], [6.0, 1.4]]]
const CORTAS := [[0.0, 2.0, 4.0, 5.0, 6.0], [0.0, 1.0, 2.0, 4.0, 5.0, 6.0], [1.0, 3.0, 4.0, 5.0, 7.0], [0.0, 0.5, 1.0, 3.0, 4.0, 4.5, 5.0, 7.0]]
const BRONCAS := ["¿Eso era cantar? He destripado murciélagos con más oído.", "Me echaron de once coros. Con vosotros, once me parecen pocos.", "¡Desde el diafragma! El que tengáis más a mano.", "Los sapos están llorando. Y no tienen lagrimales."]
const HALAGOS := ["¡Eso! ¡Así se estropea una sopa!", "Casi parecéis vivos. Qué horror.", "¡Mis sapos os odian! ¡Es una gran señal!"]

var _sapos: Array[Muneco] = []
var _burbujas: CPUParticles3D
var _estallido: CPUParticles3D
var _fuego: OmniLight3D
var _tira: Notas
var _letra: Control
var _letra_clara: Label
var _papel: Label
var _pista: Label
var _suena := false
var _tiempo := 0.0
var _pulso := -1
var _verso := -1
var _ronda_verso := 0
var _mio := ""
var _votado := true


func _init() -> void:
	medidas = Vector3(11, 4.2, 11)
	titulo = "La cocina"
	quien = "remedios"
	ambiente = [Color("6d8a5c"), 0.5, Color("111a14"), 0.018]
	musica_previa = "cocina"
	factor = 0.4


func amueblar() -> void:
	var moldura := Casa.color(Color("4a3a58"))
	Casa.sala(self, medidas, Casa.papel(Color("28403a"), Color("365648"), Color("4d3d5c"), 1.0, 0.7), Casa.suelo(1, Color("76688c"), Color("352c48"), 0.75), Casa.color(Color("1c1c26")), moldura)
	Casa.mueble(self, "caldero", CALDERO, 0, 1.15)
	Casa.caja(self, Vector3(0, 0.25, -8.6), Vector3(2.4, 0.5, 1.4), Casa.color(Color("5b3d68")))
	monstruo = poner_monstruo("remedios", Vector3(0, 0.5, -8.5))
	Casa.mueble(self, "cocina", Vector3(-4.6, 0, -9.9), 20)
	Casa.mueble(self, "estante", Vector3(-3.4, 1.7, -10.85), 0, 1.0, false)
	Casa.mueble(self, "estante", Vector3(3.5, 1.7, -10.85), 0, 1.0, false)
	Casa.mueble(self, "estante", Vector3(5.32, 1.6, -5.5), -90, 1.0, false)
	Casa.mueble(self, "mesa_larga", Vector3(4.5, 0, -3.4), 90)
	Casa.mueble(self, "calavera", Vector3(4.5, 0.93, -3.0), -70, 1.0, false)
	Casa.mueble(self, "jarron", Vector3(4.6, 0.93, -4.0), 0, 0.8, false)
	Casa.mueble(self, "planta", Vector3(-4.9, 0, -1.0))
	for lado: float in [-1.0, 1.0]:
		for i in 3:
			var donde := Vector3(lado * (2.4 + i * 0.85), 0, -7.4 + i * 0.9)
			Casa.mueble(self, "barril", donde, i * 40.0)
			var sapo := poner_monstruo("sapo", donde + Vector3.UP * 0.88, -lado * (18.0 + i * 12.0))
			sapo.escala = 1.25
			_sapos.append(sapo)
	Casa.mueble(self, "lampara", Vector3(0, 3.1, -3.0), 0, 1.1, false)
	Casa.llama(self, Vector3(0, 2.9, -3.0), Color("c8ffb0"), 1.9, 7.0)
	_fuego = Casa.llama(self, Vector3(0, 1.7, -6.0), Color("7dff8a"), 2.6, 7.5, true)
	Casa.llama(self, Vector3(-4.2, 1.0, -9.0), Color("ff9a4a"), 1.8, 4.5)
	colgar_cuadro(Vector3(-5.42, 0.9, -3.6), 90)
	_burbujas = _particulas(26, 1.6, Color("9cf07a"), 0.055)
	_burbujas.position = Vector3(0, 1.12, -6.3)
	_burbujas.emission_sphere_radius = 0.5
	_burbujas.gravity = Vector3(0, 0.6, 0)
	_burbujas.initial_velocity_min = 0.2
	_burbujas.initial_velocity_max = 0.6
	_estallido = _particulas(70, 1.3, Color("b8f06a"), 0.11)
	_estallido.position = _burbujas.position
	_estallido.one_shot = true
	_estallido.explosiveness = 0.95
	_estallido.emitting = false
	_estallido.gravity = Vector3(0, -9, 0)
	_estallido.spread = 65.0
	_estallido.initial_velocity_min = 4.0
	_estallido.initial_velocity_max = 8.0


func _particulas(cuantas: int, vida: float, tono: Color, tam: float) -> CPUParticles3D:
	var nube := CPUParticles3D.new()
	nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nube.amount = cuantas
	nube.lifetime = vida
	nube.direction = Vector3.UP
	nube.spread = 30.0
	nube.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	nube.scale_amount_min = 0.5
	nube.scale_amount_max = 1.4
	var gota := SphereMesh.new()
	gota.radius = tam
	gota.height = tam * 2.0
	gota.radial_segments = 8
	gota.rings = 5
	gota.material = Casa.color(tono, 0.3, 0.5)
	nube.mesh = gota
	add_child(nube)
	return nube


func _inicio(verso: int) -> float:
	return (ENTRADA + verso * VERSO) * PULSO


# ---------- Jugador 1 ----------

func presentar() -> void:
	await esperar(1.0)
	await decir("remedios", "¡Llegáis tarde al ensayo! Me echaron de once coros, pero este es mío. Son sapos. Y le faltan voces.")
	await decir("abelardo", "Os tocará gritar, susurrar o hacer de sapo. Cambia en cada verso. Mirad la tira de abajo.")
	todos("micro")
	await decir("abelardo", "Si os da igual la dignidad, pulsad M y cantad con vuestra propia voz.")
	await decir("remedios", "«Sopa de sapo», en re menor. ¡Y que nadie la pruebe!")


func dirigir() -> void:
	var antes := {}
	while jugando():
		todos("cancion")
		await esperar(_inicio(0) - 3.0 * PULSO)
		for verso in LETRA.size():
			var papeles := _repartir(antes)
			antes = papeles
			var ronda := nueva_ronda()
			todos("verso", [ronda, verso, papeles])
			var votos := await esperar_votos(_inicio(verso) + (CANTO + 1.0) * PULSO + 1.1 - _tiempo)
			var como := puntuar(votos)
			if not jugando():
				return
			_reaccionar(votos, papeles, como)
			await esperar(_inicio(verso + 1) - 2.8 * PULSO - _tiempo)
			if not jugando():
				return
		todos("silencio")
		await decir("remedios", BRONCAS.pick_random())


func _repartir(antes: Dictionary) -> Dictionary:
	var ids := partida.jugadores().map(func(j: Jugador) -> int: return j.id)
	ids.shuffle()
	var bolsa: Array = []
	var papeles := {}
	for id: int in ids:
		if bolsa.is_empty():
			bolsa = PAPELES.keys()
			bolsa.shuffle()
		if bolsa.size() > 1 and bolsa[-1] == antes.get(id):
			bolsa.push_front(bolsa.pop_back())
		papeles[id] = bolsa.pop_back()
	return papeles


# El caldero protesta según a quién se le haya ido la voz.
func _reaccionar(votos: Dictionary[int, bool], papeles: Dictionary, como: int) -> void:
	var mal := votos.keys().filter(func(id: int) -> bool: return not votos[id])
	if como == -1:
		todos("explota")
	elif mal.any(func(id: int) -> bool: return papeles.get(id) == "susurra"):
		todos("duermen")
	if como == 1 and randf() < 0.35:
		soltar("remedios", HALAGOS.pick_random())
	elif como == -1 and randf() < 0.6:
		soltar("remedios", BRONCAS.pick_random())


func celebrar() -> void:
	await esperar(2.8)
	await decir("remedios", "¡Ha hervido! ¡La sopa ha hervido de la risa! ¡Y yo también, que no me pasaba desde la Inquisición!")
	await decir("remedios", "¿Firmar una pizza? Quita, quita. Con lo que engorda.")


func premios() -> Array:
	return [["Peor voz", "fallos", 3], ["Sapo honorífico", "croacs", 14], ["Voz de oro (falso)", "aciertos", 6]]


# ---------- Todos ----------

func al_presentar() -> void:
	partida.yo().linterna = false


# El coro canta en corro alrededor del caldero, para que cada uno vea a los demás.
func al_empezar() -> void:
	var mio := partida.yo()
	var orden := partida.jugadores().map(func(j: Jugador) -> int: return j.puesto)
	orden.sort()
	var parte := 0.0 if orden.size() == 1 else orden.find(mio.puesto) / float(orden.size() - 1) - 0.5
	var angulo := parte * CORRO[orden.size() - 1]
	var donde := Vector3(sin(angulo) * 3.0, 0.03, cos(angulo) * 3.0)
	mio.colocar(position + CALDERO + donde, angulo)
	mio.control = Jugador.Mando.QUIETO
	partida.marcador.fundir(Color("9cf07a"), 0.5)
	_montar_tira()


func _montar_tira() -> void:
	var capa := partida.marcador.capa
	_tira = Notas.new()
	_tira.micro = true
	Marcador.colocar(capa, _tira, 0.5, 1.0, 0, Marcador.TIRA)
	_tira.juzgada.connect(_nota)
	_letra = Control.new()
	_letra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Marcador.colocar(capa, _letra, 0.5, 0.0, 0, 96)
	for tono: Color in [Estilo.HUESO, Estilo.PIZZA]:
		var caja := Control.new()
		caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caja.clip_contents = tono == Estilo.PIZZA
		var linea := Estilo.texto("", 34, tono, 0.8, 12)
		caja.add_child(linea)
		_letra.add_child(caja)
		_letra_clara = linea
	_papel = Estilo.texto("", 44, Estilo.HUESO, 1.2, 14)
	_papel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(capa, _papel, 0.5, 1.0, 0, -244)
	_pista = Estilo.texto("", 19, Estilo.SUAVE, 0.4, 7)
	_pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(capa, _pista, 0.5, 1.0, 0, -216)


func estado() -> Variant:
	return _tiempo if _suena else -1.0


func poner_estado(datos: Variant) -> void:
	if datos is float and datos >= 0.0:
		_arrancar(datos)


func _arrancar(desde: float) -> void:
	_suena = true
	_tiempo = desde
	_pulso = -1
	_verso = -1
	_votado = true
	if _tira:
		_tira.vaciar()
	Sonido.musica("sopa", 0.0, 0.0, desde)


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"cancion":
			_arrancar(0.0)
		"verso":
			_nuevo_verso(datos[0], datos[1], datos[2])
		"silencio":
			_suena = false
			Sonido.musica("cocina", 0.5)
		"explota":
			_estallido.restart()
			Sonido.en(monstruo, "explosion", 3.0)
			partida.marcador.fundir(Color(0.6, 1.0, 0.4, 0.75), 0.7)
			partida.yo().sacudir(1.0)
			monstruo.temblar(1.5)
		"duermen":
			for sapo in _sapos:
				sapo.escala = 1.0
				create_tween().tween_property(sapo, "escala", 1.25, 1.0).set_delay(1.8)
			Sonido.en(_sapos[0], "ronquido", 2.0)
		"micro":
			if Micro.hay() and not Micro.listo():
				partida.marcador.poner_cuenta("M: cantar con el micrófono (solo mide el volumen, no graba nada)")
				create_tween().tween_callback(partida.marcador.poner_cuenta.bind("")).set_delay(9.0)


func _nuevo_verso(ronda: int, verso: int, papeles: Dictionary) -> void:
	_ronda_verso = ronda
	_verso = verso
	_votado = false
	_mio = papeles.get(partida.yo().id, "grita")
	if not _tira:
		_montar_tira()
	_tira.vaciar()
	var empieza := _inicio(verso)
	if _mio == "sapo":
		for p: float in CORTAS[verso % CORTAS.size()]:
			_tira.poner(empieza + p * PULSO, "sapo")
	else:
		for barra: Array in LARGAS[verso % LARGAS.size()]:
			_tira.poner(empieza + barra[0] * PULSO, _mio, barra[1] * PULSO)
	for caja in _letra.get_children():
		(caja.get_child(0) as Label).text = LETRA[verso]
		(caja.get_child(0) as Label).reset_size()
	var ancho := _letra_clara.size.x
	for caja: Control in _letra.get_children():
		caja.position.x = -ancho * 0.5
		caja.size = Vector2(ancho, 60)
	_papel.text = PAPELES[_mio][0]
	_papel.add_theme_color_override("font_color", PAPELES[_mio][2])
	_pista.text = PAPELES[_mio][1] if not Micro.listo() else {"grita": "Grita de verdad", "susurra": "Bajito, casi al oído", "sapo": "Un «croac» en cada nota"}[_mio]
	Sonido.efecto("papel", -7.0)
	for alguien in partida.jugadores():
		if not alguien.es_mio and papeles.has(alguien.id):
			alguien.mostrar(PAPELES[papeles[alguien.id]][0], PAPELES[papeles[alguien.id]][2])


func _nota(nota: Dictionary, bien: bool) -> void:
	if nota.k == "sapo" and bien:
		partida.apuntar_mio("croacs")
		_croac()


func _croac() -> void:
	var mio := partida.yo()
	mio.posar(Muneco.Pose.NINGUNA)
	mio.posar(Muneco.Pose.CROAC)
	Sonido.efecto("croac", -4.0, randf_range(0.9, 1.15))


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_M and Micro.hay():
		Ajustes.poner("microfono", true)
		Micro.pedir()
		partida.marcador.poner_cuenta("")


func _process(delta: float) -> void:
	if not _suena or not partida:
		return
	_tiempo = Sonido.al_compas("sopa", _tiempo + delta)
	var pulso := floori(_tiempo / PULSO)
	if pulso != _pulso:
		_pulso = pulso
		_en_cada_pulso()
	if not _tira:
		return
	_tira.tiempo = _tiempo
	if _verso < 0:
		return
	var empieza := _inicio(_verso)
	var avance := clampf((_tiempo - empieza) / (CANTO * PULSO * 0.92), 0.0, 1.0)
	(_letra_clara.get_parent() as Control).size.x = _letra_clara.size.x * avance
	if _votado:
		return
	_cantar()
	if _tiempo > empieza + (CANTO + 0.4) * PULSO:
		_votado = true
		var bien := _tira.resumen(empieza - 0.05, empieza + CANTO * PULSO + 0.5) >= 0.55
		partida.yo().posar(Muneco.Pose.NINGUNA)
		if not bien:
			partida.yo().ponerse("sapo", 4.0)
			Sonido.efecto("sapo_opera", 0.0, randf_range(0.95, 1.08))
		votar(_ronda_verso, bien)


# La postura cuenta a los demás lo que hago; la voz sale en su ordenador.
func _cantar() -> void:
	if _mio == "sapo":
		return
	partida.yo().posar((Muneco.Pose.GRITA if _mio == "grita" else Muneco.Pose.SUSURRA) if _tira.sujeta(_mio) else Muneco.Pose.NINGUNA)


func _en_cada_pulso() -> void:
	monstruo.botar(0.07)
	monstruo.compas(_pulso)
	for i in _sapos.size():
		if (_pulso + i) % 2 == 0:
			_sapos[i].botar(0.22)
	if _pulso % 4 == 3 and _verso >= 0:
		Sonido.en(_sapos.pick_random(), "croac", -7.0, randf_range(0.8, 1.3))
	for alguien in partida.jugadores():
		if alguien.figura.pose == Muneco.Pose.GRITA:
			Sonido.en(alguien, "canta_fuerte", -3.0, [1.0, 1.189, 1.335, 0.891][_pulso % 4] * (1.5 if alguien.puesto == 1 else 1.0))
		elif alguien.figura.pose == Muneco.Pose.SUSURRA:
			Sonido.en(alguien, "canta_flojo", -4.0, [1.0, 1.189, 1.335, 0.891][_pulso % 4])


func al_reir() -> void:
	_suena = false
	partida.yo().posar(Muneco.Pose.NINGUNA)
	partida.yo().control = Jugador.Mando.LIBRE
	partida.marcador.limpiar_capa()
	_tira = null
	Sonido.musica("cocina", 1.0)
	_estallido.restart()
	Sonido.en(monstruo, "explosion", 0.0)
	Sonido.en(monstruo, "risa_remedios", 4.0)
	monstruo.reir(5.0)
	for sapo in _sapos:
		sapo.reir(5.0)
