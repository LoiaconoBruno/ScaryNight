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
## La pista de cada papel cuando se canta con la propia voz.
const CON_VOZ := {"grita": "Grita de verdad", "susurra": "Bajito, casi al oído", "sapo": "Un «croac» en cada nota"}
const LARGAS := [[[0.0, 2.6], [4.0, 2.8]], [[0.0, 1.5], [2.0, 1.5], [4.0, 2.8]], [[1.0, 2.4], [4.0, 1.4], [6.0, 1.4]]]
const CORTAS := [[0.0, 2.0, 4.0, 5.0, 6.0], [0.0, 1.0, 2.0, 4.0, 5.0, 6.0], [1.0, 3.0, 4.0, 5.0, 7.0], [0.0, 0.5, 1.0, 3.0, 4.0, 4.5, 5.0, 7.0]]
const BRONCAS := ["¿Eso era cantar? He destripado murciélagos con más oído.", "Me echaron de once coros. Con ustedes, once me parecen pocos.", "¡Desde el diafragma! El que tengan más a mano.", "Los sapos están llorando. Y no tienen lagrimales."]
const HALAGOS := ["¡Eso! ¡Así se estropea una sopa!", "Casi parecen vivos. Qué horror.", "¡Mis sapos los odian! ¡Es una gran señal!"]

var _sapos: Array[Muneco] = []
var _burbujas: CPUParticles3D
var _estallido: CPUParticles3D
var _fuego: OmniLight3D
var _tira: Notas
var _letra: Control
var _letra_clara: Label
var _papel: Label
var _pista: Label
var _borra_aviso: Tween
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
	ambiente = [Color("8a8378"), 0.5, Color("111a14"), 0.018]
	musica_previa = "cocina"
	factor = 0.4


func amueblar() -> void:
	var madera := Casa.madera(Color("70493a"))
	var verde := Casa.madera(Color("3f7a66"))
	var piedra := Casa.madera(Color("a9b0bc"), 0.0, 0.5)
	adornos.tono = Color("ffd38a")
	Casa.sala(self, medidas, Casa.papel(Color("1f4238"), Color("3a7a5c"), Color("70493a"), 0.0, 0.7, 2), Casa.suelo(1, Color("9298b0"), Color("2f3c4c"), 0.75), Casa.techo(3, Color("5a3c2c"), Color("33211c")), madera)
	adornos.entramado(2.2, madera)
	adornos.pintar([piedra])
	_hogar(madera, verde)
	_alacenas(madera, verde)
	_fregadero(verde, piedra)
	_despensa(madera)
	for lado: float in [-1.0, 1.0]:
		for i in 3:
			var donde := Vector3(lado * (2.4 + i * 0.85), 0, -7.4 + i * 0.9)
			Casa.mueble(self, "barril", donde, i * 40.0)
			var sapo := poner_monstruo("sapo", donde + Vector3.UP * 0.88, -lado * (18.0 + i * 12.0))
			sapo.escala = 1.25
			_sapos.append(sapo)
	Casa.mueble(self, "lampara", Vector3(0, 3.1, -3.3), 0, 1.15, false)
	Casa.llama(self, Vector3(0, 2.9, -3.0), Color("ffdca0"), 2.1, 8.0)
	_fuego = Casa.llama(self, Vector3(0, 1.7, -5.6), Color("8dff9a"), 1.7, 5.6, true)
	Casa.llama(self, Vector3(-3.9, 1.0, -8.8), Color("ff9a4a"), 1.8, 4.8)
	colgar_cuadro(Vector3(-5.42, 0.9, -4.4), 90)
	adornos.rincones(0.9)
	adornos.polvo(60, Color("c8ff9e"))
	_burbujas = _particulas(26, 1.0, Color("9cf07a"), 0.055)
	_burbujas.position = Vector3(0, 1.12, -6.3)
	_burbujas.emission_sphere_radius = 0.5
	_burbujas.gravity = Vector3(0, 0.25, 0)
	_burbujas.initial_velocity_min = 0.15
	_burbujas.initial_velocity_max = 0.45
	_estallido = _particulas(70, 1.3, Color("b8f06a"), 0.11)
	_estallido.position = _burbujas.position
	_estallido.one_shot = true
	_estallido.explosiveness = 0.95
	_estallido.emitting = false
	_estallido.gravity = Vector3(0, -9, 0)
	_estallido.spread = 65.0
	_estallido.initial_velocity_min = 4.0
	_estallido.initial_velocity_max = 8.0


# El caldero, con sus brasas verdes, y la tarima desde la que dirige Remedios.
func _hogar(madera: Material, verde: Material) -> void:
	adornos.alfombra(CALDERO + Vector3(0, 0, 0.1), Vector2(4.7, 4.7), Color("1f5140"), Color("c9dc74"), Color("40295c"), true)
	Casa.mueble(self, "caldero", CALDERO, 0, 1.15)
	adornos.fuego(CALDERO + Vector3(0, 0.02, 0.1), 0, Vector2(2.3, 0.75), Color("c8ff6a"), Color("22a850"), 0.42)
	adornos.fuego(CALDERO + Vector3(0, 0.02, 0.85), 0, Vector2(1.2, 0.42), Color("c8ff6a"), Color("22a850"), 0.42)
	adornos.vela(CALDERO + Vector3(0, 0.3, 0.9), 1.1, 3.4, 0.9, Color("6dff7a"))
	for i in 9:
		var a := i * TAU / 9.0
		adornos.obra.caja(CALDERO + Vector3(cos(a) * 0.86, 0.07, sin(a) * 0.86), Vector3(0.6, 0.13, 0.13), madera, Basis(Vector3.UP, -a + 0.35), 0.045)
	adornos.niebla(CALDERO, Vector2(5.4, 5.4), Color("7dff8a"), 0.14, 2)
	Casa.caja(self, Vector3(0, 0.24, -8.6), Vector3(2.4, 0.48, 1.4), madera)
	adornos.obra.caja(Vector3(0, 0.48, -8.6), Vector3(2.56, 0.07, 1.54), verde, Basis.IDENTITY, 0.02)
	for x: float in [-0.9, -0.3, 0.3, 0.9]:
		adornos.obra.caja(Vector3(x, 0.24, -7.89), Vector3(0.46, 0.28, 0.03), verde, Basis.IDENTITY, 0.012)
	monstruo = poner_monstruo("remedios", Vector3(0, 0.5, -8.5))
	for lado: float in [-1.0, 1.0]:
		adornos.poner("velas", Vector3(lado * 1.02, 0.51, -8.05), lado * 40.0, 0.8)
		adornos.colgar("farol", Vector3(lado * 2.0, 3.9, -9.9), 0.3, lado * 20.0, 1.2)
		adornos.apoyar("calabaza", Vector3(lado * 1.62, 0, -8.1 - lado * 0.25), lado * -14.0, 1.35 + lado * 0.2, Color.WHITE, false)
	adornos.vela(Vector3(0, 0.3, -7.6), 0.6, 2.6, 0.0, Color("ff9a3a"))
	adornos.obra.caja(Vector3(0, 3.5, -10.95), Vector3(3.5, 0.78, 0.06), madera, Basis.IDENTITY, 0.02)
	adornos.pizarra(Vector3(0, 3.5, -10.93), 0, Vector2(3.2, 0.72), ["Hoy: sopa de sapo", "Mañana: la que sobre"], verde)


func _alacenas(madera: Material, verde: Material) -> void:
	Casa.mueble(self, "cocina", Vector3(-4.6, 0, -10.1), 18)
	adornos.vela(Vector3(-4.2, 0.8, -9.35), 1.0, 3.6, 0.8, Decorado.CALIDA)
	adornos.poner("ollas", Vector3(-2.55, 3.35, -10.96), 0, 1.05)
	Casa.mueble(self, "estante", Vector3(-2.5, 1.6, -10.84), 0, 1.0, false)
	var baldas := adornos.alacena(Vector3(3.35, 0, -11.0), 0, Vector3(2.7, 2.75, 0.5), verde, madera)
	adornos.en(baldas[0], "frascos", -0.72, 0, 1.0)
	adornos.en(baldas[0], "jarron", 0.1, 30, 0.75)
	adornos.en(baldas[0], "setas", 0.58, 0, 0.8)
	adornos.en(baldas[0], "dentadura", 1.05, -20, 1.5)
	adornos.en(baldas[1], "calavera", -1.05, 25, 1.1)
	adornos.en(baldas[1], "frascos", -0.2, 180, 1.0, Color("ffe2c0"))
	adornos.en(baldas[1], "libros", 0.85, -15, 1.2)
	adornos.en(baldas[2], "frascos", 0.68, 0, 1.0, Color("d8ffd0"))
	adornos.en(baldas[2], "tomate", -0.05, 0, 1.2)
	adornos.en(baldas[2], "tomate", 0.12, 90, 1.0)
	adornos.en(baldas[2], "jarron", -0.5, 0, 0.8, Color("9fd8c0"))
	adornos.en(baldas[2], "palmatoria", -1.0, 0, 1.2)
	adornos.en(baldas[3], "calabaza", -0.75, 12, 1.1)
	adornos.en(baldas[3], "caldero", 0.3, 0, 0.42)
	adornos.en(baldas[3], "velas", 1.0, 0, 0.9)
	adornos.poner("escoba", Vector3(5.15, 0, -10.66), 30, 1.1, Color.WHITE, true, Vector3(-8, 0, -6))
	adornos.apoyar("saco", Vector3(5.0, 0, -9.9), -40, 1.1)
	Casa.mueble(self, "estante", Vector3(5.34, 1.6, -6.6), -90, 1.0, false)
	Casa.mueble(self, "estante", Vector3(-5.34, 1.7, -2.2), 90, 1.0, false)


# Bajo la ventana, el fregadero. El pato se baña en el cubo.
func _fregadero(verde: Material, piedra: Material) -> void:
	adornos.ventana(Vector3(-5.5, 1.35, -6.6), 90, Vector2(1.15, 2.15), verde, Vector2(-0.1, 0.32), 0.7)
	adornos.cortinas(Vector3(-5.5, 3.72, -6.6), 90, 1.95, 1.75, Casa.tela(Color("c2503c"), Color("f2e4c4"), 0.06, 0.15), verde, 0.7)
	adornos.obra.caja(Vector3(-5.18, 0.44, -6.6), Vector3(0.62, 0.88, 1.92), verde, Basis.IDENTITY, 0.02)
	adornos.obra.caja(Vector3(-5.16, 0.92, -6.6), Vector3(0.72, 0.09, 2.02), piedra, Basis.IDENTITY, 0.03)
	for i in 3:
		adornos.obra.caja(Vector3(-4.86, 0.46, -7.22 + i * 0.62), Vector3(0.03, 0.66, 0.52), verde, Basis.IDENTITY, 0.012)
		adornos.obra.caja(Vector3(-4.83, 0.52, -7.02 + i * 0.62), Vector3(0.04, 0.1, 0.035), adornos.oro, Basis.IDENTITY, 0.014)
	Casa.choque(self, Vector3(-5.16, 0.48, -6.6), Vector3(0.7, 0.96, 2.0))
	adornos.poner("cubo", Vector3(-5.14, 0.96, -6.25), 0, 0.85, Color("9fc4d8"))
	adornos.poner("pato", Vector3(-5.14, 1.0, -6.25), 60, 0.85)
	adornos.poner("jarron", Vector3(-5.22, 0.96, -7.3), 0, 0.8)
	adornos.poner("setas", Vector3(-5.1, 0.96, -6.85), 70, 0.62)


# La mesa de trabajo, los sacos y todo lo que cuelga de las vigas.
func _despensa(madera: Material) -> void:
	Casa.mueble(self, "mesa_larga", Vector3(4.5, 0, -3.4), 90)
	adornos.poner("calavera", Vector3(4.45, 0.93, -3.35), -70)
	adornos.poner("libros", Vector3(4.65, 0.93, -4.15), -60, 1.1)
	adornos.poner("frascos", Vector3(4.78, 0.93, -3.1), -90, 0.8)
	adornos.poner("palmatoria", Vector3(4.3, 0.93, -3.85), 200, 1.2)
	adornos.poner("calabaza", Vector3(4.35, 0.93, -4.25), -100, 0.75)
	adornos.poner("gato", Vector3(4.5, 0.93, -2.52), -90)
	adornos.poner("ollas", Vector3(5.48, 3.0, -4.4), -90)
	adornos.cuadro(Vector3(5.49, 2.6, -2.2), -90, Vector2(0.9, 1.12), 12, false, -4.0)
	adornos.cuadro(Vector3(5.49, 2.7, -8.8), -90, Vector2(0.95, 1.18), 6, true, 3.0)
	adornos.apoyar("planta", Vector3(-4.85, 0, -0.62))
	adornos.apoyar("saco", Vector3(4.85, 0, -0.6), 200, 1.2)
	adornos.apoyar("saco", Vector3(4.25, 0, -0.45), 160, 0.95)
	adornos.apoyar("saco", Vector3(5.0, 0, -1.5), 230)
	adornos.apoyar("calabaza", Vector3(3.6, 0, -0.55), 190, 1.3, Color.WHITE, false)
	adornos.apoyar("calabaza", Vector3(-3.95, 0, -0.45), 150, 1.0, Color.WHITE, false)
	for datos: Array in [[-5.15, -8.55, 1.3], [5.2, -8.1, 1.1], [-5.2, -5.3, 0.8], [1.75, -10.75, 0.85], [-1.6, -10.75, 1.0], [5.25, -5.4, 0.7]]:
		adornos.poner("setas", Vector3(datos[0], 0, datos[1]), datos[1] * 77.0, datos[2])
	var cuelga := {-3.3: [["ajos", -4.0], ["hierbas", -3.45], ["jamon", -2.85], ["ajos", -2.25], ["hierbas", 2.2], ["jamon", 2.8], ["ajos", 3.35], ["hierbas", 3.95]],
		-7.7: [["jamon", -4.35], ["ajos", -3.75], ["hierbas", -3.2], ["ajos", 3.1], ["jamon", 3.7], ["hierbas", 4.3]], -5.5: [["hierbas", -4.2], ["ajos", 4.2]]}
	for z: float in cuelga:
		for cosa: Array in cuelga[z]:
			adornos.poner(cosa[0], Vector3(cosa[1], 3.92, z + 0.14), cosa[1] * 50.0, 1.15)
	for x: float in [-1.35, 1.5, 1.78]:
		adornos.poner("murcielago", Vector3(x, 3.92, -5.5), x * 60.0, 0.95)
	adornos.poner("arania", Vector3(-4.6, 3.1, -9.0), 30, 1.1)
	adornos.obra.caja(Vector3(-4.6, 3.6, -9.0), Vector3(0.012, 1.0, 0.012), adornos.oro)
	adornos.obra.caja(Vector3(0, 0.02, -0.75), Vector3(1.5, 0.04, 0.8), madera, Basis.IDENTITY, 0.015)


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
	await decir("remedios", "¡Llegan tarde al ensayo! Me echaron de once coros, pero este es mío. Son sapos. Y le faltan voces.")
	await decir("abelardo", "Les tocará gritar, susurrar o hacer de sapo. Cambia en cada verso. Miren la tira de abajo.")
	todos("micro")
	await decir("abelardo", "Si les da igual la dignidad, pulsen M y canten con su propia voz.")
	await decir("remedios", "«Sopa de sapo», en re menor. ¡Y que nadie la pruebe!")


func dirigir() -> void:
	var antes := {}
	while jugando():
		todos("cancion")
		await esperar(_inicio(0) - 3.0 * PULSO)
		if not jugando():
			return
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
			if jugando():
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
			if Micro.hay():
				_avisar_un_rato("Cantas con el micrófono. M: apagarlo" if Micro.listo() else "M: cantar con el micrófono (solo mide el volumen, no graba nada)")


# El último aviso manda: el que había antes ya no lo borra.
func _avisar_un_rato(frase: String) -> void:
	partida.marcador.poner_cuenta(frase)
	if _borra_aviso:
		_borra_aviso.kill()
	if frase:
		_borra_aviso = create_tween()
		_borra_aviso.tween_callback(partida.marcador.poner_cuenta.bind("")).set_delay(9.0)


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
	_pista.text = CON_VOZ[_mio] if Micro.listo() else PAPELES[_mio][1]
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
		var cantaba := Micro.listo()
		Ajustes.poner("microfono", not cantaba)
		if not cantaba:
			Micro.pedir()
		var frase := "Micrófono apagado" if cantaba else "Enciendo el micrófono"
		if _pista: # cantando, el aviso va con la pista: arriba está la letra
			_avisar_un_rato("")
			_pista.text = "%s. %s" % [frase, PAPELES[_mio][1] if cantaba else CON_VOZ[_mio]]
		else:
			_avisar_un_rato(frase)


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
