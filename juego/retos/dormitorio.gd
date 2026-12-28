extends Reto
## Sala 5. Paquito, el monstruo de debajo de la cama, tiene miedo de la gente.
## Se le busca a oscuras. A ratos se disfraza de visita, y hay que ver quién sobra.

## Cómo se dice, modelo, sitio, giro, tamaño y altura a la que asoma.
const ESCONDITES := [
	["debajo de la cama", "cama", Vector3(-5.0, 0, -4.9), 90.0, 1.2, 0.3],
	["en el armario", "armario", Vector3(6.05, 0, -4.2), -90.0, 1.1, 0.5],
	["detrás del biombo", "biombo", Vector3(-4.7, 0, -11.2), 35.0, 1.15, 0.3],
	["en el baúl", "baul", Vector3(-1.9, 0, -7.6), 25.0, 1.25, 0.4],
	["en el cesto de la ropa", "cesto", Vector3(5.7, 0, -7.9), 0.0, 1.15, 0.4],
	["en la bañera", "banera", Vector3(4.4, 0, -11.9), -55.0, 1.2, 0.5],
	["detrás del espejo", "espejo", Vector3(1.9, 0, -9.4), -25.0, 1.1, 0.4],
	["debajo de la cama pequeña", "cama", Vector3(2.7, 0, -4.1), 0.0, 0.8, 0.2],
	["detrás del sillón", "sillon", Vector3(-5.6, 0, -8.2), 80.0, 1.15, 0.3],
]
const TRASTOS := [
	["pato", "El pato. Otra vez."], ["calcetin", "Un calcetín. El izquierdo, claro."], ["sapo", "Un sapo echando la siesta."],
	["cojin", "Un cojín sospechoso. Es inocente."], ["calavera", "Una calavera. Dice que está ocupado."],
	["dentadura", "La dentadura. Te sigue de sala en sala."], ["brazo_suelto", "Un brazo de don Evaristo. Te saluda."],
]
## Se busca, se busca, se descubre al que sobra…
const ACTOS := ["busca", "busca", "cubos", "busca", "cubos"]
const PUNTOS := 20.0
const FALSOS := {"beto": "Betto", "vane": "Banne", "pura": "Doña Purra", "ramirez": "Rramírez"}
const SUSTO := ["¡AAAH! ¡UNA PERSONA! ¡Con cara y todo!", "¡No me hagáis nada! ¡Tengo peluches a mi cargo!", "¡Casi me da algo! ¡Y mira que ya soy el algo!"]
const DISIMULA := [
	"Hola, compañeros de piernas.", "Qué bien se respira con… ¿los codos?", "Me encanta tener solo dos ojos.",
	"Yo también pago cosas. Con dinero. De persona.", "¿Habéis visto qué suelo? Muy de suelo.",
]
const PILLADO := ["¿En qué lo habéis notado? ¡Si lo tenía ensayado!", "¡Era el cubo! ¡Seguro que ha sido el cubo!"]

var _puntos: Array[Usable] = []
var _acto := ""
var _donde := -1
var _mirados: Array[int] = []
var _hallado := false
var _susto: Tween
var _extra := 0.0
## El que sobra y los percheros que pasean para despistar. El primero es Paquito.
var _figuras: Array[Muneco] = []
var _falsos: Array = [] # quiénes se han disfrazado en la ronda de los cubos
var _metas: Array[Vector3] = []
var _pausas: Array[float] = []
var _luces: Array[OmniLight3D] = []
var _armario_hasta := 0.0


func _init() -> void:
	medidas = Vector3(13.5, 4.2, 14)
	titulo = "El dormitorio"
	quien = "paquito"
	ambiente = [Color("7484d0"), 0.42, Color("0a0c20"), 0.022]
	musica_previa = "nana"


func amueblar() -> void:
	var madera := Casa.madera(Color("4b4688"))
	var blanca := Casa.madera(Color("8f95cf"))
	adornos.tono = Color("a9c0ff")
	Casa.sala(self, medidas, Casa.papel(Color("232c66"), Color("4658a8"), Color("4b4688"), 0.9, 0.6, 3, Color("ffdf8f")), Casa.suelo(0, Color("6a5f98"), Color("3a3166")), Casa.techo(1, Color("0b1030"), Color("2b3a86")), madera)
	adornos.pintar([blanca])
	adornos.alfombra(Vector3(0.2, 0, -7.4), Vector2(5.2, 5.2), Color("3d3f96"), Color("f0d27a"), Color("1d1f52"), true)
	adornos.alfombra(Vector3(0, 0.002, -2.1), Vector2(1.9, 3.8), Color("5b3f96"), Color("f0d27a"), Color("1d1f52"), false, 0.0, 0.9)
	adornos.alfombra(Vector3(-3.0, 0.002, -4.9), Vector2(1.5, 2.3), Color("8a4a86"), Color("f0d27a"), Color("1d1f52"), false, 0.0, 0.8)
	adornos.alfombra(Vector3(0, 0.002, -12.7), Vector2(1.9, 2.4), Color("5b3f96"), Color("f0d27a"), Color("1d1f52"), false, 0.0, 0.9)
	for i in ESCONDITES.size():
		var datos: Array = ESCONDITES[i]
		var nodo := Casa.mueble(self, datos[1], datos[2], datos[3], datos[4])
		var punto := usable(datos[2] + Vector3.UP * 0.7, _que_mirar.bind(i), _mirar_en.bind(i), 0.5)
		punto.set_meta("mueble", nodo)
		_puntos.append(punto)
	_dosel(blanca)
	_juguetes(madera)
	_noche(blanca)
	Casa.mueble(self, "perchero", Vector3(-2.6, 0, -13.4), 10)
	Casa.mueble(self, "planta", Vector3(6.1, 0, -13.3))
	Casa.mueble(self, "mesa", Vector3(-6.1, 0, -2.6), 90, 0.75)
	adornos.poner("luna_lampara", Vector3(-6.12, 0.61, -2.6), 60, 1.15)
	adornos.vela(Vector3(-5.95, 0.95, -2.6), 0.9, 3.4, 0.9, Color("ffe7a0"), 0.0)
	_luces.append(Casa.llama(self, Vector3(-5.6, 1.4, -2.6), Color("ffe0a8"), 1.2, 4.2))
	colgar_cuadro(Vector3(-6.65, 0.95, -7.0), 90, 0.95)
	monstruo = poner_monstruo("paquito", Vector3(-1.2, 0, -11.0))
	monstruo.visible = false


# La cama grande tiene cuatro postes, cielo de tela y cortinas.
func _dosel(blanca: Material) -> void:
	var tela := Casa.tela(Color("6a4fb4"), Color("f0d27a"), 0.06)
	var cielo := Casa.madera(Color("4a3a90"), 0.0, 0.95)
	adornos.pintar([tela, cielo])
	var centro := Vector3(-5.12, 0, -4.9)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var pie := centro + Vector3(x * 1.42, 0, z * 1.24)
			adornos.obra.caja(pie + Vector3(0, 1.55, 0), Vector3(0.1, 3.1, 0.1), blanca, Basis.IDENTITY, 0.025)
			adornos.obra.caja(pie + Vector3(0, 3.16, 0), Vector3(0.17, 0.17, 0.17), adornos.oro, Basis(Vector3(1, 1, 0).normalized(), 0.8), 0.03)
			adornos.obra.cortina(Transform3D(Basis(Vector3.UP, PI * 0.5 - PI * 0.5 * z), pie + Vector3(-x * 0.3, 3.0, z * 0.02)), 0.66, 2.75, tela, x * z, 0.62, 5, 0.03)
	adornos.obra.caja(centro + Vector3(0, 3.06, 0), Vector3(2.96, 0.06, 2.6), cielo)
	adornos.obra.guardamalleta(Transform3D(Basis(Vector3.UP, PI * 0.5), centro + Vector3(1.4, 3.06, 0)), 2.6, 0.42, tela, 4, 0.08)
	for z: float in [-1.0, 1.0]:
		adornos.obra.guardamalleta(Transform3D(Basis(Vector3.UP, PI * 0.5 - PI * 0.5 * z), centro + Vector3(0, 3.06, z * 1.2)), 2.95, 0.42, tela, 4, 0.08)
	adornos.poner("zapatillas", Vector3(-3.3, 0.012, -5.3), 80, 1.1)


func _juguetes(madera: Material) -> void:
	adornos.colgar("movil", Vector3(2.7, 4.2, -4.0), 0.55, 20, 1.3)
	adornos.apoyar("oso", Vector3(4.15, 0, -3.35), -50, 1.25, Color.WHITE, false)
	adornos.apoyar("bloques", Vector3(1.2, 0, -5.45), 20, 1.2, Color.WHITE, false)
	adornos.apoyar("caballito", Vector3(-3.0, 0, -1.15), 40, 1.1)
	adornos.apoyar("caja_sorpresa", Vector3(5.85, 0, -1.2), -130, 1.15)
	adornos.apoyar("castillo_carton", Vector3(3.6, 0, -0.35), 180, 0.75)
	adornos.apoyar("globos", Vector3(6.2, 0, -5.7), 0, 1.0, Color.WHITE, false)
	adornos.poner("libros", Vector3(-6.15, 0, -1.75), 20, 1.1)
	adornos.poner("bloques", Vector3(-1.1, 0, -13.35), 200, 1.0, Color.WHITE, true)
	Casa.mueble(self, "estante", Vector3(2.6, 1.75, -13.84), 0, 1.0, false)
	Casa.mueble(self, "estante", Vector3(-6.6, 1.75, -9.9), 90, 1.0, false)
	adornos.poner("oso", Vector3(2.2, 2.54, -13.82), 10, 0.8)
	adornos.poner("fantasmita", Vector3(-5.3, 2.7, -12.8), 35, 1.15)
	adornos.poner("fantasmita", Vector3(5.4, 2.8, -6.3), -60, 1.0)
	adornos.poner("fantasmita", Vector3(0.9, 3.0, -12.6), -8, 0.85)
	for donde: Vector3 in [Vector3(-5.3, 3.0, -12.8), Vector3(5.4, 3.05, -6.3), Vector3(0.9, 3.25, -12.6)]:
		adornos.vela(donde, 0.55, 2.8, 1.0, Color("a9c8ff"), 0.4)
	for datos: Array in [[-4.3, -13.99, 0.0, 10, 2.0], [-3.35, -13.99, 0.0, 9, 2.45], [4.3, -13.99, 0.0, 7, 2.2], [-3.2, -0.01, 180.0, 5, 2.2], [3.4, -0.01, 180.0, 11, 2.35]]:
		adornos.cuadro(Vector3(datos[0], datos[4], datos[1]), datos[2], Vector2(0.72, 0.9), datos[3], datos[3] == 10, sin(datos[0] * 5.0) * 5.0)
	adornos.cuadro(Vector3(6.74, 2.3, -5.9), -90, Vector2(0.85, 1.06), 6, true)
	adornos.obra.caja(Vector3(0, 0.02, -0.6), Vector3(1.4, 0.03, 0.6), madera, Basis.IDENTITY, 0.01)


# La ventana es la única luz de verdad. Del techo cuelgan la luna y las estrellas.
func _noche(blanca: Material) -> void:
	var tela := Casa.tela(Color("3f4fa8"), Color("f0d27a"))
	adornos.ventana(Vector3(6.75, 1.1, -10.0), -90, Vector2(1.6, 2.6), blanca, Vector2(0.1, 0.3), 1.5)
	adornos.cortinas(Vector3(6.75, 3.78, -10.0), -90, 2.7, 3.6, tela)
	Casa.foco(self, Vector3(6.3, 3.0, -10.0), Vector3(-1.0, 0.0, -8.0), Color("8fa6ff"), 3.0, 12.0, 30.0)
	adornos.colgar("luna_carton", Vector3(-1.2, 4.2, -9.6), 0.25, 15, 1.1)
	adornos.vela(Vector3(-1.2, 3.1, -9.3), 1.0, 4.6, 1.5, Color("ffe7a0"), 0.0)
	var estrella := Casa.color(Color("ffe08a"), 0.5, 0.8)
	for i in 14:
		var a := i * 2.4
		var donde := Vector3(cos(a) * (1.6 + i * 0.27), 3.75 - 0.35 * sin(i * 1.9), -7.2 + sin(a) * (1.7 + i * 0.27))
		adornos.obra.caja(Vector3(donde.x, (donde.y + 4.2) * 0.5, donde.z), Vector3(0.008, 4.2 - donde.y, 0.008), adornos.oro)
		for giro: float in [0.0, PI / 3.0, PI * 2.0 / 3.0]:
			adornos.obra.caja(donde, Vector3(0.26, 0.075, 0.035), estrella, Basis(Vector3.UP, a) * Basis(Vector3.BACK, giro), 0.012)
		adornos.halo(donde, 0.5, Color("ffe49a"), 0.34)
	adornos.rincones(0.9)
	adornos.polvo(90, Color("b8c8ff"))


# ---------- Jugador 1 ----------

func presentar() -> void:
	await esperar(1.0)
	await decir("abelardo", "Chist. Aquí vive Paquito, el monstruo de debajo de la cama. Os tiene pánico.")
	await decir("abelardo", "Buscadlo con la linterna y mirad en los muebles con la E. La pizza, en la otra mano, como los camareros.")
	soltar("paquito", "No hay nadie. Soy… una manta. Las mantas no hablan. Adiós.")
	await esperar(3.4)


func dirigir() -> void:
	var i := 0
	while jugando():
		_acto = ACTOS[i % ACTOS.size()]
		i += 1
		if _acto == "busca":
			await _buscar()
		else:
			await _descubrir()


func _buscar() -> void:
	var sitios := range(ESCONDITES.size())
	sitios.erase(_donde)
	_hallado = false
	todos("esconde", sitios.pick_random())
	var espera := 0.0
	var pistas := 0
	while jugando() and not _hallado:
		await esperar(0.5)
		espera += 0.5
		if is_zero_approx(fmod(espera, 3.5)):
			todos("ruido", randi() % 3)
		if espera > 24.0 + 18.0 * pistas:
			pistas += 1
			soltar("abelardo", "Yo no digo nada. Pero %s hay alguien respirando." % ESCONDITES[_donde][0])
	if jugando():
		partida.sumar(PUNTOS)
		partida.decir("paquito", SUSTO.pick_random(), 2.6)
		await esperar(3.6)


func _descubrir() -> void:
	await decir("abelardo", "Un momento. ¿No sois uno de más? Paquito se ha disfrazado de visita.")
	if not jugando():
		return
	_hallado = false
	var quienes := FALSOS.keys()
	quienes.shuffle()
	# Contando a los jugadores, siempre hay al menos cuatro figuras.
	quienes.resize(maxi(1, 4 - partida.jugadores().size()))
	var sitios := huecos().duplicate()
	sitios.shuffle()
	var donde: Dictionary[int, Vector3] = {}
	for alguien in partida.jugadores():
		donde[alguien.id] = sitios.pop_back()
	todos("cubos", [quienes, sitios.slice(0, quienes.size()), donde])
	await esperar(2.2)
	soltar("abelardo", "Señalad con la E al que sobra. Si os equivocáis, el inocente va al armario.")
	var espera := 0.0
	while jugando() and not _hallado:
		await esperar(0.25)
		espera += 0.25
		for i in _figuras.size():
			if _figuras[i].position.distance_to(_metas[i]) < 0.1 and _pausas[i] <= 0.0:
				todos("paseo", [i, _otro_sitio(_figuras[i].position), randf_range(0.2, 1.6)])
		if is_zero_approx(fmod(espera, 7.0)):
			soltar("paquito", DISIMULA.pick_random())
	if jugando():
		partida.sumar(PUNTOS)
		partida.decir("paquito", PILLADO.pick_random(), 2.6)
		await esperar(3.6)


# Un hueco cercano al que se llegue en línea recta.
func _otro_sitio(desde: Vector3) -> Vector3:
	var fisica := get_world_3d().direct_space_state
	var opciones := huecos().filter(func(h: Vector3) -> bool:
		var d := (h - position).distance_to(desde)
		return d > 1.0 and d < 3.8 and fisica.intersect_ray(PhysicsRayQueryParameters3D.create(position + desde + Vector3.UP * 0.4, h + Vector3.UP * 0.4, 1)).is_empty())
	return (opciones.pick_random() as Vector3) - position if opciones else desde


func al_avisar(id: int, clave: String, datos: Variant) -> void:
	if not jugando():
		return
	match clave:
		"mira":
			if _acto != "busca" or _hallado or datos in _mirados:
				return
			partida.apuntar(id, "registros")
			if datos == _donde:
				_hallado = true
				partida.apuntar(id, "hallazgos")
				todos("hallado", [datos, id])
			else:
				todos("trasto", [datos, id, randi() % TRASTOS.size()])
				_poco(1.5)
		"acuso":
			if _acto != "cubos" or _hallado:
				return
			if datos == 0:
				_hallado = true
				partida.apuntar(id, "olfato")
				todos("pillado", id)
			elif datos < 0:
				todos("perchero", -int(datos))
				_poco(2.0)
			elif partida.jugador(datos):
				partida.apuntar(datos, "acusado")
				todos("al_armario", datos)
				soltar("abelardo", "¡Al armario, %s! Por sospechoso." % partida.nombre_de(datos))
				_poco(3.0)


func _poco(puntos: float) -> void:
	puntos = minf(puntos, 18.0 - _extra)
	_extra += puntos
	partida.sumar(puntos)


func celebrar() -> void:
	await esperar(2.2)
	await decir("paquito", "Je. Jeje. ¡JAJAJA! ¡Pero si sois más tontos que yo! ¡Ya no me dais miedo!")
	await decir("paquito", "¿La pizza? Mía no es. Yo solo ceno calcetines. Izquierdos.")


func premios() -> Array:
	return [["Siempre bajo sospecha", "acusado", 1], ["Olfato para los cubos", "olfato", 1], ["Miró hasta en la bañera", "registros", 5], ["Amistad eterna con Paquito", "hallazgos", 2]]


# ---------- Todos ----------

func quien_habla(cual: String) -> Node3D:
	if cual == "paquito":
		if _figuras:
			return _figuras[0]
		if _acto == "busca" and _donde >= 0 and not monstruo.visible:
			return _puntos[_donde]
	return super(cual)


func al_presentar() -> void:
	partida.yo().linterna = true
	partida.penumbra(0.6, 1.0)


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"esconde":
			_acto = "busca"
			_donde = datos
			_mirados.clear()
			_guardar()
		"ruido":
			var mueble: Node3D = _puntos[_donde].get_meta("mueble")
			Sonido.en(_puntos[_donde], ["hipo", "risita", "estornudo"][datos], 2.0)
			_temblar(mueble, 0.02)
		"trasto":
			_mirados.append(datos[0])
			_asomar(datos[0], TRASTOS[datos[2]][0])
			if datos[1] == partida.yo().id:
				partida.marcador.poner_nota(TRASTOS[datos[2]][1])
		"hallado":
			_encontrar(datos[0], datos[1])
		"cubos":
			_acto = "cubos"
			_falsos = datos[0]
			# Los sitios se apuntan ya, por si alguien entra en la casa durante el apagón.
			_guardar()
			for sitio: Vector3 in datos[1]:
				_metas.append(sitio - position)
			_apagon(datos[0], datos[1], datos[2])
		"paseo":
			if datos[0] < _figuras.size():
				_metas[datos[0]] = datos[1]
				_pausas[datos[0]] = datos[2]
		"pillado":
			_pillar(datos)
		"perchero":
			_romper(datos)
		"al_armario":
			_encerrar(datos)


func _temblar(mueble: Node3D, cuanto: float) -> void:
	var paso := create_tween()
	for k in 6:
		paso.tween_property(mueble, "rotation:z", cuanto if k % 2 else -cuanto, 0.05)
	paso.tween_property(mueble, "rotation:z", 0.0, 0.05)


func _que_mirar(_quien: Jugador, i: int) -> String:
	return "Mirar " + str(ESCONDITES[i][0]) if jugando() and _acto == "busca" and i not in _mirados and not monstruo.visible else ""


func _mirar_en(_quien: Jugador, i: int) -> void:
	Sonido.efecto("registrar", -5.0, randf_range(1.0, 1.2))
	avisar("mira", i)


# Un trasto salta del mueble y vuelve a caer dentro.
func _asomar(i: int, cosa: String) -> void:
	var datos: Array = ESCONDITES[i]
	_temblar(_puntos[i].get_meta("mueble"), 0.05)
	var figura := Modelo.traer(cosa)
	add_child(figura)
	figura.position = datos[2] + Vector3.UP * 0.6
	figura.scale = Vector3.ONE * 0.2
	Sonido.en(figura, "cuac" if cosa == "pato" else ("croac" if cosa == "sapo" else "pop"), 1.0)
	var paso := create_tween()
	paso.tween_property(figura, "position:y", 1.75, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.parallel().tween_property(figura, "scale", Vector3.ONE * 1.25, 0.3)
	paso.parallel().tween_property(figura, "rotation:y", TAU, 1.5)
	paso.tween_property(figura, "scale", Vector3.ONE * 0.01, 0.25)
	paso.tween_callback(figura.queue_free)


func _encontrar(i: int, id: int) -> void:
	var datos: Array = ESCONDITES[i]
	var hacia := partida.jugador(id).global_position - position if partida.jugador(id) else Vector3(0, 0, -7)
	var lado: Vector3 = (hacia - datos[2]) * Vector3(1, 0, 1)
	monstruo.position = datos[2] + lado.normalized() * 0.35 + Vector3.UP * float(datos[5])
	monstruo.rotation.y = atan2(lado.x, lado.z)
	monstruo.escala = 0.1
	monstruo.visible = true
	Sonido.en(monstruo, "grito_paquito", 5.0)
	_temblar(_puntos[i].get_meta("mueble"), 0.12)
	_relampago(2.6)
	monstruo.temblar(3.0)
	_susto = create_tween()
	var paso := _susto
	paso.tween_property(monstruo, "escala", 0.72, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.tween_interval(2.4)
	paso.tween_property(monstruo, "escala", 0.05, 0.25)
	paso.tween_callback(func() -> void:
		if jugando():
			monstruo.visible = false
			Sonido.en(monstruo, "pop", 0.0))
	if id == partida.yo().id:
		partida.yo().sacudir(1.2)
	partida.marcador.gritar("¡Lo encontraste tú!" if id == partida.yo().id else "¡%s lo ha encontrado!" % partida.nombre_de(id), Estilo.ECTO, 1.1)


# Un susto se ve: fogonazo, luz un rato y otra vez a oscuras.
func _relampago(segundos: float) -> void:
	partida.penumbra(6.0, 0.03)
	var paso := create_tween()
	paso.tween_callback(partida.penumbra.bind(3.0, 0.4)).set_delay(0.12)
	paso.tween_callback(func() -> void:
		if jugando():
			partida.penumbra(0.6, 0.6)).set_delay(segundos)


# ---------- Los del cubo ----------

func _apagon(quienes: Array, sitios: Array, donde: Dictionary) -> void:
	var mio := partida.yo()
	Sonido.efecto("apagon", 0.0)
	partida.marcador.oscurecer(1.0, 0.1)
	mio.control = Jugador.Mando.QUIETO
	await esperar(0.6)
	if _acto != "cubos": # se han saltado la sala en pleno apagón
		return
	_disfrazar(quienes, sitios.map(func(s: Vector3) -> Vector3: return s - position))
	if donde.has(mio.id):
		mio.colocar(donde[mio.id], randf() * TAU)
	mio.ponerse("cubo", 9999.0)
	await esperar(0.5)
	if _acto != "cubos":
		return
	partida.marcador.oscurecer(0.0, 0.5)
	mio.control = Jugador.Mando.LIBRE


# Paquito y los percheros, cada uno con su cubo y un nombre que no cuela.
func _disfrazar(quienes: Array, sitios: Array) -> void:
	_guardar()
	for i in quienes.size():
		var figura := poner_monstruo(quienes[i], sitios[i])
		var gorro: Array = partida.SOMBREROS.cubo
		figura.ponerse("cubo", gorro[0], gorro[1])
		_figuras.append(figura)
		_metas.append(figura.position)
		_pausas.append(1.0)
		var letra := Label3D.new()
		letra.text = FALSOS[quienes[i]] if i == 0 else "Perchero"
		letra.font = Estilo.letra(0.6)
		letra.font_size = 48
		letra.pixel_size = 0.0035
		letra.outline_size = 14
		letra.outline_modulate = Estilo.NOCHE
		letra.modulate = Jugador.PERSONAJES[FALSOS.keys().find(quienes[i])].color if i == 0 else Estilo.SUAVE
		letra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letra.position.y = figura.alto + 0.25
		figura.add_child(letra)
		var punto := usable(Vector3.ZERO, _que_acusar.bind(letra.text), _acusar.bind(-i), 0.4)
		punto.reparent(figura, false)
		punto.position = Vector3.UP * figura.alto * 0.62


func _guardar() -> void:
	for figura in _figuras:
		figura.queue_free()
	_figuras.clear()
	_metas.clear()
	_pausas.clear()


func _que_acusar(_quien: Jugador, nombre: String) -> String:
	return "Acusar a " + nombre if jugando() and _acto == "cubos" else ""


func _acusar(_quien: Jugador, cual: int) -> void:
	avisar("acuso", cual)


func que_hacer_con(otro: Jugador) -> String:
	return "Acusar a " + otro.nombre() if jugando() and _acto == "cubos" and _figuras else ""


func hacer_con(otro: Jugador) -> void:
	avisar("acuso", otro.id)


func _process(delta: float) -> void:
	for i in _figuras.size():
		var figura := _figuras[i]
		if not is_instance_valid(figura):
			continue
		var falta := (_metas[i] - figura.position) * Vector3(1, 0, 1)
		_pausas[i] -= delta
		if _pausas[i] > 0.0 or falta.length() < 0.06:
			figura.velocidad = Vector3.ZERO
			if i == 0 and falta.length() < 0.06:
				figura.pose = [Muneco.Pose.POLLO, Muneco.Pose.PATOSO, Muneco.Pose.SALUDA, Muneco.Pose.YOGA][int(absf(_metas[i].x * 7.0)) % 4]
			continue
		figura.pose = Muneco.Pose.NINGUNA
		var paso := falta.normalized() * 1.5
		figura.position += paso * minf(delta, falta.length() / 1.5)
		# Los percheros andan de frente. Paquito, de espaldas.
		figura.rotation.y = lerp_angle(figura.rotation.y, atan2(paso.x, paso.z) + (PI if i == 0 else 0.0), 1.0 - exp(-8.0 * delta))
		figura.velocidad = Vector3(0, 0, -1.9 if i == 0 else 1.9)
	if _armario_hasta > 0.0:
		_armario_hasta -= delta
		if _armario_hasta <= 0.0:
			_soltar_del_armario()


func _pillar(id: int) -> void:
	if not _figuras:
		return
	var figura := _figuras[0]
	Sonido.en(figura, "grito_paquito", 5.0)
	monstruo.position = figura.position
	monstruo.rotation = figura.rotation
	monstruo.escala = 0.3
	monstruo.visible = true
	monstruo.ponerse("cubo", 0.0, 1.5)
	_guardar()
	partida.yo().ponerse("", 0.01)
	_relampago(2.8)
	var paso := create_tween()
	paso.tween_property(monstruo, "escala", 0.85, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	paso.tween_interval(2.4)
	paso.tween_callback(func() -> void:
		if jugando():
			monstruo.ponerse("")
			monstruo.visible = false)
	partida.marcador.gritar("¡Era él!" if id != partida.yo().id else "¡Lo has calado!", Estilo.ECTO, 1.1)


func _romper(i: int) -> void:
	if i >= _figuras.size():
		return
	var figura := _figuras[i]
	Sonido.en(figura, "golpe_mueble", 2.0)
	partida.marcador.poner_nota("Eso era un perchero. Llevaba aquí desde 1911.")
	figura.pose = Muneco.Pose.ARMARIO
	_metas[i] = figura.position
	_pausas[i] = 3.0
	var paso := create_tween()
	paso.tween_property(figura, "rotation:x", -PI * 0.5, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	paso.tween_interval(1.4)
	paso.tween_property(figura, "rotation:x", 0.0, 0.4)


# El acusado de verdad pasa cuatro segundos en el armario.
func _encerrar(id: int) -> void:
	var alguien := partida.jugador(id)
	if not alguien:
		return
	var mueble: Node3D = _puntos[1].get_meta("mueble")
	Sonido.en(mueble, "portazo", 0.0)
	var paso := create_tween()
	for k in 5:
		paso.tween_callback(_temblar.bind(mueble, 0.05))
		paso.tween_interval(0.75)
	if alguien.es_mio:
		alguien.control = Jugador.Mando.NADA
		alguien.colocar(position + ESCONDITES[1][2] + Vector3(-1.5, 0.02, 0), PI * 0.5)
		partida.marcador.oscurecer(0.94, 0.15)
		partida.marcador.gritar("Al armario. Huele a naftalina.", Estilo.PIZZA, 2.6)
		_armario_hasta = 4.0
	else:
		alguien.visible = false
		create_tween().tween_callback(func() -> void:
			if is_instance_valid(alguien):
				alguien.visible = true).set_delay(4.0)


func _soltar_del_armario() -> void:
	_armario_hasta = 0.0
	partida.marcador.oscurecer(0.0, 0.3)
	partida.yo().control = Jugador.Mando.LIBRE
	Sonido.efecto("puerta_abre", -4.0)


func al_reir() -> void:
	if _armario_hasta > 0.0:
		_soltar_del_armario()
	partida.marcador.oscurecer(0.0, 0.3)
	partida.yo().control = Jugador.Mando.LIBRE
	partida.yo().ponerse("", 0.01)
	_guardar()
	_acto = ""
	if _susto:
		_susto.kill()
	partida.penumbra(3.2, 0.8)
	create_tween().tween_callback(func() -> void:
		monstruo.ponerse("")
		monstruo.position = Vector3(0, 0, -10.6)
		monstruo.rotation = Vector3.ZERO
		monstruo.escala = 1.0
		monstruo.visible = true
		monstruo.reir(5.5)
		Sonido.en(monstruo, "risa_paquito", 4.0)).set_delay(1.2)


func estado() -> Variant:
	return [_acto, _donde, _mirados, _falsos if _acto == "cubos" and not _hallado else [], _metas]


func poner_estado(datos: Variant) -> void:
	if jugando(): # quien entra a mitad también busca a media luz
		partida.penumbra(0.6, 0.1)
	if datos is Array:
		_acto = datos[0] if datos[0] == "busca" else ""
		_donde = datos[1]
		_mirados.assign(datos[2])
		# Quien llega con los cubos puestos encuentra a los mismos sospechosos.
		if datos[3] and datos[4].size() == datos[3].size():
			_acto = "cubos"
			_falsos = datos[3]
			_disfrazar(_falsos, datos[4])
			var gorro: Array = partida.SOMBREROS.cubo
			for alguien in partida.jugadores(): # los demás ya lo llevaban puesto
				alguien.figura.ponerse("cubo", gorro[0], gorro[1])
			partida.yo().ponerse("cubo", 9999.0)
