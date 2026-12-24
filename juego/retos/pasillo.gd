extends Reto
## Sala 1. Trasto lanza los muebles de su madre: se salta lo bajo, se agacha uno
## ante lo que vuela y se busca el hueco cuando llega un armario. Avisa siempre mal.

enum Tipo { BAJO, ALTO, CARRIL, PATO }

const CARRIL := 1.45
const SALIDA := -29.0
const CARGA := 1.0
## Objeto → tamaño, cuánto se eleva y giro. Los altos vuelan; los bajos ruedan.
const COSAS := {
	Tipo.BAJO: {"bañera": ["banera", 0.86, 0.0, 90.0], "cojín": ["cojin", 2.1, 0.0, 0.0], "baúl": ["baul", 0.74, 0.0, 0.0]},
	Tipo.ALTO: {"piano": ["piano", 0.88, 1.2, 0.0], "sillón": ["sillon", 1.42, 1.2, 0.0], "lámpara": ["lampara", 1.35, 1.25, 0.0]},
	Tipo.CARRIL: {"armario": ["armario", 0.92, 0.0, 0.0], "reloj": ["reloj", 1.15, 0.0, 0.0], "piano": ["piano", 0.92, 0.0, 0.0]},
}
const MENTIRAS := ["un cojín", "una pluma", "un globo", "una servilleta", "un pañuelo", "un canapé", "una mariposa", "un beso"]
const EXAGERA := ["¡VA EL PIANO DE COLA!", "¡VA EL ARMARIO CON MI ABUELA DENTRO!", "¡VA LA CASA ENTERA!"]
const PIQUES := ["¡Mamáaa, los vivos me están esquivando!", "¿Eso ha dolido? Decidme que ha dolido.", "Llevo castigado desde 1743. Tengo mucho entrenamiento.", "¡Ese era de la vajilla buena!"]
const MADRE := ["¡Trasto! ¡Como hayas tocado el piano, bajo!", "¡Trasto! ¿Has hecho los deberes de latín?", "¡Trasto, que esas visitas son para cenar! ¡Digo, para la cena!"]

var _filas: Array[Dictionary] = []
var _oleada := 0
var _tiempo := 0.0
var _velocidad := 8.0
var _golpe := false
var _votada := true
var _viento := 0.0


func _init() -> void:
	medidas = Vector3(5.2, 3.8, 33)
	titulo = "El pasillo"
	quien = "trasto"
	ambiente = [Color("7090c4"), 0.72, Color("101830"), 0.014]
	musica_previa = "pasillo"
	factor = 0.32


func amueblar() -> void:
	var moldura := Casa.color(Color("33284f"))
	Casa.sala(self, medidas, Casa.papel(Color("1d3a50"), Color("29546c"), Color("43355c"), 1.0, 0.5), Casa.suelo(0, Color("5d4a72"), Color("352a4c")), Casa.color(Color("17152c")), moldura)
	Casa.caja(self, Vector3(0, 0.011, -medidas.z * 0.5), Vector3(4.2, 0.02, medidas.z - 1.0), Casa.suelo(2, Color("2d5570"), Color("d0a04e"), 1.4), false)
	for i in 5:
		var z := -4.5 - i * 5.6
		for lado: float in [-1.0, 1.0]:
			var x := lado * medidas.x * 0.5
			if (i + int(lado > 0)) % 2 == 0:
				_puerta_falsa(Vector3(x, 0, z), -90.0 * lado)
			else:
				_retrato(Vector3(x - lado * 0.04, 1.95, z), -90.0 * lado, i)
		_aplique(Vector3((-1.0 if i % 2 else 1.0) * (medidas.x * 0.5 - 0.12), 2.05, z - 2.6))
	colgar_cuadro(Vector3(-2.52, 0.95, -2.3), 90)
	monstruo = poner_monstruo("trasto", Vector3(0, 0.55, SALIDA - 1.2))
	monstruo.flota = 0.16
	monstruo.escala = 1.25
	Casa.luz(self, Vector3(0, 2.4, SALIDA + 1.6), Color("b9a8ff"), 4.0, 8.0)


func _puerta_falsa(donde: Vector3, giro: float) -> void:
	var nodo := Casa.mueble(self, "puerta", donde, giro, 0.88, false)
	Casa.caja(nodo, Vector3(0, 1.2, -0.02), Vector3(1.75, 2.45, 0.06), Casa.color(Color("2b2144")), false)


func _retrato(donde: Vector3, giro: float, cual: int) -> void:
	var nodo := Node3D.new()
	nodo.position = donde
	nodo.rotation_degrees = Vector3(0, giro, [-6.0, 3.0, 9.0][cual % 3])
	add_child(nodo)
	Casa.caja(nodo, Vector3.ZERO, Vector3(0.78, 0.96, 0.06), Casa.color(Color("a87a34"), 0.45), false)
	Casa.caja(nodo, Vector3(0, 0, 0.02), Vector3(0.62, 0.8, 0.05), Casa.color(Color("1e4a4d")), false)
	var figura := Modelo.traer(["pato", "sapo", "calavera", "pato", "dentadura"][cual])
	figura.scale = Vector3(1, 1, 0.35) * [0.95, 1.0, 1.7, 0.95, 2.6][cual]
	figura.position = Vector3(0, -0.34, 0.05)
	nodo.add_child(figura)


func _aplique(donde: Vector3) -> void:
	var nodo := Modelo.traer("candelabro")
	nodo.scale = Vector3.ONE * 0.5
	nodo.position = donde - Vector3.UP * 0.4
	add_child(nodo)
	Casa.llama(self, donde + Vector3(-signf(donde.x) * 0.3, 0.3, 0), Color("8dffe0"), 2.3, 6.4)


func sitio(puesto: int) -> Vector3:
	return position + Vector3(-1.2 + 0.8 * puesto, 0.02, -1.8)


# ---------- Lo que dice el jugador 1 ----------

func presentar() -> void:
	await esperar(1.0)
	await decir("abelardo", "Este es Trasto, un sobrino. Cuando lance algo bajo, saltad. Si vuela, agachaos. Si es un armario, buscad el hueco.")
	await decir("trasto", "¡Son los muebles de mi madre! ¡Y yo aviso, eh! ¡Que soy un profesional!")
	todos("viento", 1.0)
	await decir("abelardo", "Consejo: que no muera nadie. Mancha mucho la alfombra.")


func dirigir() -> void:
	var n := 0
	var bolsa: Array = []
	var racha := 0
	while jugando():
		n += 1
		var filas: Array = []
		if n == 4 or (n > 6 and randf() < 0.12):
			filas = [[Tipo.PATO, "pato", 1, 0.0]]
			partida.decir("trasto", EXAGERA.pick_random(), 1.6)
		else:
			for i in (1 if n < 6 or randf() < 0.45 else 2):
				if bolsa.is_empty():
					bolsa = [Tipo.BAJO, Tipo.ALTO, Tipo.CARRIL]
					bolsa.shuffle()
				var tipo: Tipo = [Tipo.BAJO, Tipo.ALTO, Tipo.CARRIL][n - 1] if n < 4 else bolsa.pop_back()
				filas.append([tipo, COSAS[tipo].keys().pick_random(), randi_range(-1, 1), i * 9.5])
			partida.decir("trasto", "¡Va %s!" % MENTIRAS.pick_random(), 1.5)
		var velocidad := minf(8.0 + n * 0.28, 12.0)
		var ronda := nueva_ronda()
		todos("oleada", [ronda, filas, velocidad])
		var votos := await esperar_votos(CARGA + (absf(SALIDA) + 13.0) / velocidad + 1.0)
		var como := 0
		if filas[0][0] != Tipo.PATO:
			como = puntuar(votos)
		await esperar(0.9)
		if not jugando():
			break
		racha = racha + 1 if como == 1 else 0
		if como == -1:
			await decir("trasto", ["¡TODOS! ¡Les he dado a TODOS! ¡Otra vez, otra vez!", "¡Pleno! ¡Esto lo cuento en el recreo!"].pick_random())
		elif racha >= 3 or n % 5 == 0:
			racha = 0
			await decir("trasto", PIQUES.pick_random())
			if randf() < 0.6:
				todos("madre")
				await decir("mama", MADRE.pick_random())


func celebrar() -> void:
	await esperar(2.6)
	await decir("trasto", "¡Que le ha dado en toda la…! ¡Ay, que me desmonto! ¡Pasad, pasad, que viene mi madre!")
	await decir("trasto", "¿Firmar una pizza? Ni loco. Lo último que firmé fue el boletín de notas, y ya veis: desde 1743.")
	todos("madre")
	await decir("mama", "¡TRASTO! ¿QUIÉN HA MOVIDO EL PIANO?")


func premios() -> Array:
	return [["Más golpes de piano en la cara", "piano", 1], ["Imán para muebles", "golpes", 3], ["Atropellado por un pato", "pato", 1], ["Cintura de anguila", "aciertos", 6]]


# ---------- Lo que ven todos ----------

func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"oleada":
			_lanzar(datos[0], datos[1], datos[2])
		"viento":
			_viento = datos
			Sonido.efecto("viento", -6.0)
		"madre":
			puerta.temblar()
			Sonido.en(puerta, "golpes_puerta", 2.0)


func _lanzar(ronda: int, filas: Array, velocidad: float) -> void:
	_recoger()
	_oleada = ronda
	_tiempo = 0.0
	_velocidad = velocidad
	_golpe = false
	_votada = false
	monstruo.botar(0.35)
	monstruo.gesto_lanzar()
	Sonido.en(monstruo, "telequinesis", 2.0)
	for datos: Array in filas:
		var fila := {"tipo": datos[0], "cosa": datos[1], "hueco": datos[2], "detras": datos[3], "nodos": [], "x": []}
		if datos[0] == Tipo.PATO:
			fila.nodos.append(_objeto(["pato", 1.6, 0.0, 0.0], 0.0))
			fila.x.append(0.0)
		else:
			for carril: int in [-1, 0, 1]:
				if datos[0] == Tipo.CARRIL and carril == datos[2]:
					continue
				fila.nodos.append(_objeto(COSAS[datos[0]][datos[1]], carril * CARRIL))
				fila.x.append(carril * CARRIL)
		_filas.append(fila)


func _objeto(cosa: Array, x: float) -> Node3D:
	var nodo := Node3D.new()
	var figura := Modelo.traer(cosa[0])
	figura.scale = Vector3.ONE * cosa[1]
	figura.rotation_degrees.y = cosa[3]
	nodo.add_child(figura)
	nodo.position = Vector3(x, cosa[2], SALIDA)
	nodo.set_meta("cosa", cosa[0])
	nodo.set_meta("alto", cosa[2])
	add_child(nodo)
	return nodo


func _recoger() -> void:
	for fila in _filas:
		for nodo: Node3D in fila.nodos:
			nodo.queue_free()
	_filas.clear()


func _physics_process(delta: float) -> void:
	if not partida or not partida.yo():
		return
	var mio := partida.yo()
	if _viento > 0.0:
		var tope := lerpf(-9.0, -23.0, partida.risa / 100.0)
		var pasa := tope - (mio.global_position.z - position.z)
		if pasa > 0.0 and mio.global_position.z < position.z:
			mio.velocity.z += (6.0 + pasa * 9.0) * delta * 8.0
	if _filas.is_empty():
		return
	_tiempo += delta
	var pasadas := true
	for fila in _filas:
		var z: float = SALIDA - fila.detras + maxf(0.0, _tiempo - CARGA) * _velocidad
		_mover(fila, z)
		var falta: float = mio.global_position.z - position.z - z
		if falta > -0.9:
			pasadas = false
		if not fila.has("dio") and absf(falta) < 0.62 and _toca(fila, mio):
			fila.dio = true
			_golpear(fila, mio)
	if pasadas and not _votada:
		_votada = true
		votar(_oleada, not _golpe)
	if _filas.all(func(f: Dictionary) -> bool: return f.nodos[0].position.z > 1.2):
		Sonido.efecto("estrellado", -9.0, randf_range(0.85, 1.15))
		_recoger()


func _mover(fila: Dictionary, z: float) -> void:
	var tiembla := 0.05 if _tiempo < CARGA else 0.0
	for i: int in fila.nodos.size():
		var nodo: Node3D = fila.nodos[i]
		var sube := 0.0
		match fila.tipo:
			Tipo.PATO:
				sube = absf(sin(_tiempo * 9.0)) * 0.14
				nodo.rotation.z = sin(_tiempo * 9.0) * 0.16
			Tipo.ALTO:
				sube = sin(_tiempo * 5.0 + i) * 0.05
				nodo.rotation.z = sin(_tiempo * 3.0 + i * 2.0) * 0.07
			Tipo.BAJO:
				sube = absf(sin(_tiempo * 13.0 + i)) * 0.05
		nodo.position = Vector3(fila.x[i] + randf_range(-1, 1) * tiembla, nodo.get_meta("alto") + sube, z)


func _toca(fila: Dictionary, mio: Jugador) -> bool:
	match fila.tipo:
		Tipo.BAJO: return mio.global_position.y < 0.4
		Tipo.ALTO: return not mio.agachado
		Tipo.PATO: return absf(mio.global_position.x) < 0.5 and mio.global_position.y < 0.5
	return absf(mio.global_position.x - fila.hueco * CARRIL) > CARRIL * 0.5 - 0.02


func _golpear(fila: Dictionary, mio: Jugador) -> void:
	var cosa: String = fila.nodos[0].get_meta("cosa")
	partida.apuntar_mio(cosa)
	if fila.tipo == Tipo.PATO:
		mio.posar(Muneco.Pose.TERROR)
		mio.ponerse("pato", 6.0)
		Sonido.efecto("cuac", 2.0)
		create_tween().tween_callback(mio.posar.bind(Muneco.Pose.NINGUNA)).set_delay(1.2)
		return
	_golpe = true
	partida.apuntar_mio("golpes")
	mio.golpear(Vector3(randf_range(-2.0, 2.0), 3.4, 7.5))
	mio.ponerse(cosa, 5.0)
	Sonido.efecto("golpe_" + ("piano" if cosa == "piano" else "mueble"), 0.0, randf_range(0.9, 1.1))
	partida.marcador.fundir(Color(1, 1, 1, 0.5), 0.3)


func al_reir() -> void:
	_viento = 0.0
	_recoger()
	monstruo.reir(5.0)
	Sonido.en(monstruo, "risa_trasto", 4.0)


func estado() -> Variant:
	return _viento


func poner_estado(datos: Variant) -> void:
	_viento = datos if datos is float else 0.0
