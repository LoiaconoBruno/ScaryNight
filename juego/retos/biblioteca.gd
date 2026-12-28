extends Reto
## Sala 4. El conde Colmillo solo se mueve cuando nadie lo mira. Mientras uno lo
## vigila, los demás buscan las tres llaves de su aparato dental.

const LLAVES := 3
const PUNTOS_LLAVE := 34.0
const PASO := 2.4
const SEGUNDOS_DE_VISTA := 7.0
const CEGUERA := 1.5
const REGISTRAR := 1.3
## Muebles por llave, de menos a más, según cuántos juegan. Hay nueve.
const REVOLVER := [[2, 4], [3, 6], [5, 8], [6, 8]]
const CASA := Vector3(0, 0, -13.2)
const LAMPARA := Vector3(0, 0, -6.6)

## Cómo se llama, modelo, sitio, giro, tamaño y altura a la que sale lo que esconde.
const REGISTROS := [
	["el globo terráqueo", "globo", Vector3(4.5, 0, -2.1), -40.0, 1.1, 1.45],
	["el sillón", "sillon", Vector3(-4.4, 0, -6.5), 70.0, 1.1, 0.9],
	["la papelera", "cesto", Vector3(1.75, 0, -4.4), 0.0, 0.8, 0.7],
	["el reloj", "reloj", Vector3(-6.2, 0, -8.7), 90.0, 1.0, 1.3],
	["el baúl", "baul", Vector3(3.7, 0, -10.9), -150.0, 1.15, 0.85],
	["la maceta", "planta", Vector3(-5.6, 0, -13.9), 0.0, 1.0, 0.7],
	["el armario", "armario", Vector3(5.2, 0, -14.5), 0.0, 1.0, 1.3],
	["el espejo", "espejo", Vector3(-1.95, 0, -9.0), 35.0, 1.0, 1.3],
	["la bañera de lectura", "banera", Vector3(-3.9, 0, -11.6), 80.0, 1.0, 0.9],
]
const TRASTOS := [
	["calcetin", "Un calcetín de 1890. Sigue tibio."], ["dentadura", "Una dentadura. Te ha sonreído."],
	["pato", "El pato. Estaba estudiando."], ["calavera", "El bibliotecario anterior. Sigue pidiendo silencio."],
	["tomate", "Un tomate usado de marcapáginas."], ["sapo", "Un sapo. Sección de novela romántica."],
	["cojin", "Un cojín con la forma de alguien."], ["jarron", "Un jarrón con agua de otro siglo."],
]
const POSTURAS := [
	Muneco.Pose.TERROR, Muneco.Pose.DIVA, Muneco.Pose.PATOSO, Muneco.Pose.YOGA, Muneco.Pose.POLLO,
	Muneco.Pose.SALUDA, Muneco.Pose.CROAC, Muneco.Pose.ROBOT, Muneco.Pose.ARMARIO, Muneco.Pose.GRITA,
]
const GORROS := ["", "", "cojin", "", "pato", "lampara", "", "jarron", "sapo", "cubo"]
const VICTORIA := ["¡Muertoz de miedo! ¡Zoy impar…! ¡AY! ¡La lámpara!", "¡Oz tengo! ¡Oz ten…! ¡AY! ¿Quién la ha colgado tan baja?", "¡Tiemblen! ¡Tiem…! ¡AY! ¡Todaz laz nochez igual!"]
const LLAVE_DICE := ["¡Una! ¡Ya zolo me aprieta cuando rezpiro!", "¡Doz! ¡Noto el labio! ¡Hola, labio!", "¡Tres! ¡Se afloja! ¡Eses! ¡Puedo decir eses!"]

var _registros: Array[Usable] = []
var _hechos: Array[int] = []
## Muebles que aún hay que revolver para que salga la próxima llave.
var _por_registrar := 0
var _halladas := 0
var _extra := 0.0
var _miran: Dictionary[int, bool] = {}
var _lo_miro := false
var _aviso_mirada := 0.0
var _cansancio := 0.0
var _ciego := 0.0
var _parpado := 0.0
var _segundos_mirando := 0.0
var _saltos := 0
var _ocupado := false
var _lampara: Node3D
var _ojo: Ojo


func _init() -> void:
	medidas = Vector3(13, 4.8, 15)
	titulo = "La biblioteca"
	quien = "colmillo"
	ambiente = [Color("7a5f8e"), 0.42, Color("160d1c"), 0.02]
	musica_previa = "biblioteca"


func amueblar() -> void:
	var madera := Casa.madera(Color("6b3f3c"))
	var clara := Casa.madera(Color("935c48"))
	adornos.tono = Color("ffcf8f")
	Casa.sala(self, medidas, Casa.papel(Color("4c1f38"), Color("7a3450"), Color("6b3f3c"), 1.0, 0.72, 0, Color("c98d4a")), Casa.suelo(4, Color("96604c"), Color("4a2a34")), Casa.techo(0, Color("381a2c"), Color("7c3f4e"), Vector2(2.1667, 2.1429)), madera)
	Casa.vigas(self, medidas, Vector2(2.1667, 2.1429), madera, Vector2(0.24, 0.26))
	adornos.pintar([clara])
	adornos.alfombra(Vector3(0, 0, -7.5), Vector2(2.7, 13.6), Color("6d1f3f"), Color("d6a04e"), Color("2f1a3c"), false, 0.0, 1.35)
	for lado: float in [-1.0, 1.0]:
		var isla := Vector3(lado * 3.5, 0, -8.9 if lado > 0 else -9.9)
		Casa.mueble(self, "libreria", Vector3(lado * 3.7, 0, -4.5), 0, 1.12)
		Casa.mueble(self, "libreria", isla, 0, 1.12)
		Casa.mueble(self, "libreria", Vector3(lado * 6.22, 0, -4.4), -lado * 90.0, 1.12)
		Casa.mueble(self, "libreria", Vector3(lado * 6.22, 0, -11.4), -lado * 90.0, 1.12)
		# Encima, otra fila que llega al techo.
		for z: float in [-4.4, -11.4]:
			adornos.poner("libreria", Vector3(lado * 6.24, 2.97, z), -lado * 90.0, Vector3(1.12, 0.52, 1.0))
		adornos.poner("busto" if lado > 0 else "busto_pato", Vector3(lado * 3.7, 2.96, -4.45), lado * -14.0, 1.0)
		adornos.poner("busto_pato" if lado > 0 else "busto", isla + Vector3(0, 2.96, 0.05), lado * -10.0, 1.0)
		adornos.poner("velas", Vector3(lado * 3.1, 2.98, -4.45), 0, 0.9)
		adornos.poner("aplique", Vector3(lado * 6.48, 2.3, -9.35), -lado * 90.0, 1.25)
		adornos.poner("aplique", Vector3(lado * 1.55, 2.2, -14.98), 0, 1.25)
	_rincon_de_lectura(madera)
	_ventanales(madera, clara)
	for i in REGISTROS.size():
		var datos: Array = REGISTROS[i]
		var nodo := Casa.mueble(self, datos[1], datos[2], datos[3], datos[4])
		var punto := usable(datos[2] + Vector3.UP * minf(datos[5], 1.1), _que_registro.bind(i), _registrar.bind(i), 0.3)
		punto.set_meta("mueble", nodo)
		_registros.append(punto)
	_lampara = Node3D.new()
	_lampara.position = LAMPARA + Vector3.UP * 4.8
	add_child(_lampara)
	Casa.mueble(_lampara, "lampara", Vector3(0, -2.45, 0), 0, 1.25, false)
	Casa.caja(_lampara, Vector3(0, -0.8, 0), Vector3(0.04, 1.7, 0.04), adornos.oro, false)
	Casa.llama(self, LAMPARA + Vector3.UP * 2.9, Color("ffcf9a"), 2.6, 8.5, true)
	Casa.llama(self, Vector3(4.6, 1.8, -5.9), Color("ffb070"), 1.7, 4.5)
	Casa.llama(self, Vector3(-4.6, 2.0, -12.6), Color("b99aff"), 1.7, 5.0)
	Casa.luz(self, CASA + Vector3(0, 2.8, 1.2), Color("ff8fa8"), 2.0, 5.5)
	colgar_cuadro(Vector3(-6.42, 0.95, -2.1), 90)
	monstruo = poner_monstruo("colmillo", CASA)
	monstruo.pose = Muneco.Pose.TERROR
	# Los libros que no quieren volver a su sitio.
	for i in 9:
		var a := i * TAU / 9.0
		adornos.poner("libro_vuela", LAMPARA + Vector3(cos(a) * (2.0 + 0.7 * sin(i * 2.1)), 3.0 + 0.45 * sin(i * 1.7), sin(a) * (2.6 + 0.6 * cos(i * 1.3))), -rad_to_deg(a) + 20.0, 1.15 + 0.25 * sin(i * 3.0))
	adornos.polvo(130, Color("ffd9a8"), 0.6)
	adornos.rincones(1.2)
	for x: float in [-1.4, 1.25, 1.55]:
		adornos.poner("murcielago", Vector3(x, 4.54, -11.8), x * 70.0, 1.05)
	adornos.poner("arania", Vector3(-3.5, 3.3, -12.6), 60, 1.2)
	adornos.obra.caja(Vector3(-3.5, 4.0, -12.6), Vector3(0.012, 1.5, 0.012), adornos.oro)


# La mesa del estudioso, que sigue ahí desde 1788.
func _rincon_de_lectura(madera: Material) -> void:
	var mesa := Casa.mueble(self, "mesa_larga", Vector3(4.6, 0, -6.6), 90)
	Casa.mueble(mesa, "candelabro", Vector3(0.7, 0.93, 0), 0, 0.5, false)
	adornos.poner("calavera", Vector3(4.65, 0.93, -6.2), -100)
	adornos.poner("libros", Vector3(4.75, 0.93, -6.75), -80, 1.15)
	adornos.poner("libros", Vector3(4.3, 0.93, -7.45), 25, 1.0)
	adornos.poner("palmatoria", Vector3(4.3, 0.93, -6.35), 200, 1.2)
	adornos.poner("gato", Vector3(4.65, 0.93, -5.72), -90)
	Casa.mueble(self, "silla", Vector3(3.6, 0, -6.9), 100)
	adornos.invitado(Vector3(3.6, 0, -6.9), 100, "chistera")
	adornos.alfombra(Vector3(4.3, 0.003, -6.7), Vector2(3.2, 3.2), Color("27506a"), Color("d6a04e"), Color("2f1a3c"), true)
	adornos.alfombra(Vector3(-4.3, 0.003, -6.5), Vector2(2.7, 2.7), Color("5a2f6a"), Color("d6a04e"), Color("2f1a3c"), true)
	adornos.poner("libros", Vector3(-3.7, 0, -5.75), 40, 1.2)
	adornos.poner("libros", Vector3(-5.1, 0, -7.35), 110, 1.0)
	adornos.poner("telescopio", Vector3(-6.0, 0, -6.05), 120, 0.95, Color.WHITE, true)
	# Una escalera de mano apoyada en los estantes.
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(-90)) * Basis(Vector3.RIGHT, deg_to_rad(-9)), Vector3(5.62, 0, -3.75))
	for lado: float in [-1.0, 1.0]:
		adornos.obra.caja(base * Vector3(lado * 0.24, 1.7, 0), Vector3(0.055, 3.4, 0.075), madera, base.basis, 0.015)
	for i in 10:
		adornos.obra.caja(base * Vector3(0, 0.3 + i * 0.32, 0), Vector3(0.46, 0.035, 0.055), madera, base.basis, 0.01)


# Dos ventanas, la vidriera de San Pato y el ataúd donde el conde duerme la siesta.
func _ventanales(madera: Material, clara: Material) -> void:
	var tela := Casa.tela(Color("8f1f3a"))
	adornos.ventana(Vector3(-6.5, 1.2, -6.6), 90, Vector2(1.35, 2.8), clara, Vector2(0.12, 0.3), 0.8)
	adornos.cortinas(Vector3(-6.5, 4.25, -6.6), 90, 2.2, 4.1, tela)
	adornos.ventana(Vector3(6.5, 1.2, -6.9), -90, Vector2(1.35, 2.8), clara, Vector2(-0.12, 0.26), 0.8)
	adornos.cortinas(Vector3(6.5, 4.25, -6.9), -90, 2.2, 4.1, tela)
	var arriba := Transform3D(Basis.IDENTITY, Vector3(0, 2.98, -14.98))
	var tam := Vector2(1.5, 1.62)
	var santo := ShaderMaterial.new()
	santo.shader = preload("res://juego/casa/vidriera.gdshader")
	santo.set_shader_parameter("tam", tam)
	adornos.cristal(arriba.translated_local(Vector3(0, tam.y * 0.5, 0.01)), tam, santo)
	adornos.obra.barrido(Obra.ojiva(tam.x, tam.y), Obra.MARCO, arriba, adornos.oro)
	adornos.vela(Vector3(0, 3.7, -14.5), 0.9, 4.0, 0.0, Color("b88cff"), 0.0)
	adornos.apoyar("ataud", Vector3(2.75, 0, -14.96), 0, 1.12)
	adornos.apoyar("atril", Vector3(-1.75, 0, -14.4), 15, 1.05)
	adornos.poner("escudo", Vector3(-2.75, 2.75, -14.98), 0, 1.3)
	adornos.apoyar("armadura", Vector3(-3.0, 0, -14.6), 12, 1.05)
	adornos.cuadro(Vector3(-4.3, 2.2, -14.98), 0, Vector2(1.0, 1.25), 3, true)
	adornos.cuadro(Vector3(3.95, 3.35, -14.98), 0, Vector2(0.7, 0.88), 14, false, 5.0)
	adornos.cuadro(Vector3(6.49, 2.4, -2.0), -90, Vector2(1.1, 1.38), 3, false, -3.0)
	adornos.cuadro(Vector3(6.49, 2.2, -13.6), -90, Vector2(0.8, 1.0), 13, true)
	adornos.cuadro(Vector3(-2.9, 2.2, -0.01), 180, Vector2(1.0, 1.25), 8, true)
	adornos.cuadro(Vector3(2.9, 2.2, -0.01), 180, Vector2(1.0, 1.25), 7, false, 3.0)
	adornos.apoyar("pedestal", Vector3(-5.9, 0, -0.7), 0, 1.0, Color("9a6a66"))
	adornos.poner("busto_pato", Vector3(-5.9, 0.97, -0.7), 140, 1.1)
	adornos.apoyar("candelabro", Vector3(5.9, 0, -0.6), 0, 1.1)
	adornos.obra.caja(Vector3(0, 0.02, -0.7), Vector3(1.5, 0.04, 0.8), madera, Basis.IDENTITY, 0.015)


# ---------- Jugador 1 ----------

func presentar() -> void:
	_esconder_llave()
	await esperar(1.0)
	await decir("colmillo", "¡Tiemblen, mortalez! ¡Zoy el conde Colmillo, el terror de…! ¡Au! Perdón. El aparato.")
	await decir("colmillo", "En 1790 perdí laz trez llavez que lo aflojan. Eztán por ezta zala. Yo no buzco: yo acecho.")
	await decir("abelardo", "Se mueve cuando nadie lo mira. Que alguien lo vigile mientras los demás registran los muebles con la E.")
	if partida.jugadores().size() > 1:
		await decir("abelardo", "La vista se cansa, así que túrnense. Y avisen antes de parpadear, por educación.")
	else:
		await decir("abelardo", "Y tú solo, sin nadie que vigile. Mira, corre, registra y vuelve a mirar. Suerte con eso.")


func dirigir() -> void:
	var sin_mirar := 0.0
	var cada := 1.15 if partida.jugadores().size() > 1 else 1.7
	while jugando():
		await esperar(0.1)
		if _ocupado:
			sin_mirar = 0.0
			continue
		sin_mirar = 0.0 if _miran.values().has(true) else sin_mirar + 0.1
		if sin_mirar >= cada:
			sin_mirar = 0.0
			_acercar()


func _mas_cercano() -> Jugador:
	var mejor: Jugador = null
	for alguien in partida.jugadores():
		if not mejor or _lejos(alguien) < _lejos(mejor):
			mejor = alguien
	return mejor


func _lejos(alguien: Jugador) -> float:
	return monstruo.global_position.distance_to(alguien.global_position)


func _acercar() -> void:
	var victima := _mas_cercano()
	if _lejos(victima) < 2.3:
		_ganar(victima)
		return
	var ahora := monstruo.global_position
	var mejor := ahora
	for alcance: float in [PASO, PASO * 1.7, 20.0]:
		for hueco in huecos():
			if hueco.distance_to(ahora) <= alcance and hueco.distance_to(victima.global_position) < mejor.distance_to(victima.global_position) - 0.3 and hueco.distance_to(victima.global_position) > 1.1:
				mejor = hueco
		if mejor != ahora:
			break
	_saltos += 1
	var hacia := victima.global_position - mejor
	todos("salto", [mejor - position, atan2(hacia.x, hacia.z), POSTURAS[_saltos % POSTURAS.size()], GORROS[_saltos % GORROS.size()]])
	_poco(1.2)


# Lo que se saca sin encontrar llaves no llega nunca a llenar la barra.
func _poco(puntos: float) -> void:
	puntos = minf(puntos, 26.0 - _extra)
	_extra += puntos
	partida.sumar(puntos)


func _ganar(victima: Jugador) -> void:
	_ocupado = true
	partida.apuntar(victima.id, "atrapado")
	todos("atrapa", [victima.id, victima.global_position - position, victima.giro])
	await esperar(1.5)
	# Mientras lo celebra pueden sacar la última llave. Entonces deja de presumir y se ríe.
	if jugando():
		todos("celebra")
		partida.decir("colmillo", VICTORIA.pick_random(), 2.8)
		await esperar(1.2)
	if jugando():
		todos("lamparazo")
		_poco(6.0)
		await esperar(2.2)
	if jugando():
		todos("salto", [CASA, 0.0, Muneco.Pose.DESPISTE, ""])
		await esperar(1.5)
	_ocupado = false


func al_avisar(id: int, clave: String, datos: Variant) -> void:
	match clave:
		"miro":
			_miran[id] = datos
			todos("miran", _miran.keys().filter(func(i: int) -> bool: return _miran[i]))
		"registro":
			if not jugando() or datos in _hechos:
				return
			_hechos.append(datos)
			_por_registrar -= 1
			var hay := _por_registrar <= 0
			if hay:
				_halladas += 1
			todos("hallazgo", [datos, id, LLAVES if hay else randi() % TRASTOS.size(), hay])
			partida.apuntar(id, "llaves" if hay else "trastos")
			if hay:
				_esconder_llave()
				_dar_llave(_halladas)
			else:
				_poco(2.0)


func _dar_llave(cual: int) -> void:
	await esperar(1.0)
	partida.sumar(PUNTOS_LLAVE if cual < LLAVES else 100.0)
	if cual < LLAVES:
		await decir("colmillo", LLAVE_DICE[cual - 1])
		if jugando():
			soltar("abelardo", ["Faltan dos. Y los muebles se han vuelto a llenar solos: aquí ordenan los fantasmas.", "La última. Está donde menos les apetezca meter la mano."][cual - 1])


# Cuantos más buscan, más muebles hacen falta: así cuatro no acaban en un suspiro.
func _esconder_llave() -> void:
	var cuantos: Array = REVOLVER[partida.jugadores().size() - 1]
	_por_registrar = randi_range(cuantos[0], cuantos[1])


func al_irse(id: int) -> void:
	super(id)
	_miran.erase(id)


func celebrar() -> void:
	await esperar(2.4)
	await decir("colmillo", LLAVE_DICE[2] + " ¡Sesenta y seis sapos salados! ¡JA, JA!")
	await decir("colmillo", "Trescientos años sin reírme por miedo a que se me enganchara el labio. ¿Firmar? ¿Lleva ajo? Entonces no.")


func premios() -> Array:
	return [["Parpadeó en el peor momento", "parpadeos", 2], ["Encontró de todo menos la llave", "trastos", 3], ["Ojos de besugo", "mirada", 12], ["Cerrajería dental", "llaves", 2]]


# ---------- Todos ----------

func al_empezar() -> void:
	_ojo = Ojo.new()
	Marcador.colocar(partida.marcador.capa, _ojo, 0.5, 1.0, 0, -34)
	_pintar_cuenta([])


func _pintar_cuenta(ids: Array) -> void:
	var nombres := ids.map(func(id: int) -> String: return "tú" if id == partida.yo().id else partida.nombre_de(id))
	var quienes := "¡Nadie lo mira!"
	if nombres.size() == 1:
		quienes = "Lo miras tú" if nombres[0] == "tú" else "Lo mira " + nombres[0]
	elif nombres.size() > 1:
		quienes = "Lo miran " + ", ".join(nombres.slice(0, -1)) + " y " + nombres[-1]
	partida.marcador.poner_cuenta("%s\nLlaves: %d de %d" % [quienes, _halladas, LLAVES])


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"miran":
			if jugando():
				_pintar_cuenta(datos)
		"salto":
			monstruo.position = datos[0]
			monstruo.rotation = Vector3(0, datos[1], 0)
			monstruo.pose = datos[2]
			var gorro: Array = partida.SOMBREROS.get(datos[3], [0.0, 1.0])
			monstruo.ponerse(datos[3], gorro[0], gorro[1])
			Sonido.en(monstruo, "aparece", 0.0, randf_range(0.9, 1.15))
			partida.penumbra(0.25, 0.03)
			create_tween().tween_callback(partida.penumbra.bind(1.0, 0.25)).set_delay(0.12)
		"atrapa":
			_susto(datos[0], datos[1], datos[2])
		"celebra":
			monstruo.position = LAMPARA
			monstruo.rotation = Vector3.ZERO
			monstruo.pose = Muneco.Pose.ARRIBA
			monstruo.botar(0.3)
		"lamparazo":
			_lamparazo()
		"hallazgo":
			_hallar(datos[0], datos[1], datos[2], datos[3])


func _susto(id: int, donde: Vector3, giro: float) -> void:
	monstruo.position = donde + Basis(Vector3.UP, giro) * Vector3(0, 0, -1.15)
	monstruo.rotation = Vector3(0, giro, 0)
	monstruo.ponerse("")
	monstruo.pose = Muneco.Pose.TERROR
	monstruo.botar(0.4)
	Sonido.en(monstruo, "bu", 5.0)
	if id == partida.yo().id:
		partida.yo().control = Jugador.Mando.LIBRE
		partida.marcador.fundir(Color(1, 0.3, 0.4, 0.7), 0.6)
		partida.yo().sacudir(1.2)
		partida.yo().mirada = 0.12
		partida.marcador.gritar("¡BU!", Estilo.ROJO, 0.6)
	else:
		partida.marcador.gritar("¡Ha pillado a %s!" % partida.nombre_de(id), Estilo.ROJO, 0.8)


func _lamparazo() -> void:
	Sonido.en(monstruo, "lamparazo", 4.0)
	monstruo.pose = Muneco.Pose.NINGUNA
	var golpe := create_tween()
	golpe.tween_property(monstruo, "position:y", 0.45, 0.12)
	golpe.tween_property(monstruo, "rotation:x", -PI * 0.5, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	golpe.parallel().tween_property(monstruo, "position:y", 0.25, 0.3)
	var vaiven := create_tween()
	for i in 6:
		vaiven.tween_property(_lampara, "rotation:z", (0.5 - i * 0.08) * (1.0 if i % 2 else -1.0), 0.42).set_trans(Tween.TRANS_SINE)
	vaiven.tween_property(_lampara, "rotation:z", 0.0, 0.4)


func _que_registro(quien: Jugador, i: int) -> String:
	return "Registrar " + str(REGISTROS[i][0]) if jugando() and i not in _hechos and quien.control == Jugador.Mando.LIBRE else ""


# Con las manos dentro no se anda, pero se puede mirar por encima del hombro.
func _registrar(quien: Jugador, i: int) -> void:
	quien.control = Jugador.Mando.QUIETO
	Sonido.efecto("registrar", -3.0, randf_range(0.9, 1.1))
	partida.marcador.poner_nota("Registrando…", REGISTRAR)
	for k in 4:
		quien.sacudir(0.2)
		await esperar(REGISTRAR * 0.25)
	if jugando() and quien.control == Jugador.Mando.QUIETO:
		quien.control = Jugador.Mando.LIBRE
		avisar("registro", i)


func _hallar(i: int, id: int, cual: int, es_llave: bool) -> void:
	if i not in _hechos:
		_hechos.append(i)
	if es_llave:
		_hechos.clear()
		if not manda():
			_halladas += 1
	var datos: Array = REGISTROS[i]
	var mueble: Node3D = _registros[i].get_meta("mueble")
	var tiembla := create_tween()
	for k in 6:
		tiembla.tween_property(mueble, "rotation:z", 0.05 if k % 2 else -0.05, 0.05)
	tiembla.tween_property(mueble, "rotation:z", 0.0, 0.05)
	var cosa := Modelo.traer("llave" if es_llave else TRASTOS[cual][0])
	cosa.position = datos[2] + Vector3.UP * (datos[5] - 0.2)
	cosa.scale = Vector3.ONE * 0.1
	add_child(cosa)
	var sale := create_tween()
	sale.tween_property(cosa, "position:y", datos[5] + 0.65, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sale.parallel().tween_property(cosa, "scale", Vector3.ONE * (1.9 if es_llave else 1.1), 0.4)
	sale.parallel().tween_property(cosa, "rotation:y", TAU * 2.0, 2.4)
	sale.tween_property(cosa, "scale", Vector3.ONE * 0.01, 0.3)
	sale.tween_callback(cosa.queue_free)
	if es_llave:
		Sonido.en(cosa, "llave", 2.0)
		partida.marcador.gritar("¡Una llave!" if _halladas < LLAVES else "¡La última llave!", Estilo.PIZZA, 1.2)
	else:
		Sonido.en(cosa, "cuac" if TRASTOS[cual][0] == "pato" else "pop", 0.0)
		if id == partida.yo().id:
			partida.marcador.poner_nota(TRASTOS[cual][1])


# ---------- Mi vista ----------

func _lo_veo() -> bool:
	var mio := partida.yo()
	if _ciego > 0.0:
		return false
	var ojos := mio.camara.global_position
	for altura: float in [0.9, 1.75]:
		var punto := monstruo.global_position + Vector3.UP * altura
		if mio.frente().angle_to(punto - ojos) > deg_to_rad(36.0):
			continue
		if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ojos, punto, 1)).is_empty():
			return true
	return false


func _physics_process(delta: float) -> void:
	if not partida or not partida.yo():
		return
	if not jugando():
		if _parpado > 0.0:
			_parpado = move_toward(_parpado, 0.0, delta * 4.0)
			partida.marcador.parpadear(_parpado)
		return
	var veo := _lo_veo()
	_aviso_mirada += delta
	# Se repite cada segundo por si alguien acaba de llegar.
	if veo != _lo_miro or _aviso_mirada > 1.0:
		_aviso_mirada = 0.0
		if veo != _lo_miro or manda():
			_lo_miro = veo
			avisar("miro", veo)
	_cansar(delta, veo)


func _cansar(delta: float, veo: bool) -> void:
	var aguanta := SEGUNDOS_DE_VISTA if partida.jugadores().size() > 1 else SEGUNDOS_DE_VISTA * 1.3
	_ciego = maxf(0.0, _ciego - delta)
	if veo:
		_cansancio += delta / aguanta
		_segundos_mirando += delta
		if _segundos_mirando > 1.0:
			_segundos_mirando = 0.0
			partida.apuntar_mio("mirada")
	else:
		_cansancio = maxf(0.0, _cansancio - delta / 3.0)
	if _cansancio >= 1.0:
		_cansancio = 0.3
		_ciego = CEGUERA
		partida.apuntar_mio("parpadeos")
		Sonido.efecto("parpadeo", -4.0)
	var meta := 1.0 if _ciego > 0.0 else smoothstep(0.55, 1.0, _cansancio) * (0.42 + 0.1 * sin(Time.get_ticks_msec() * 0.02))
	_parpado = lerpf(_parpado, meta, 1.0 - exp(-18.0 * delta))
	partida.marcador.parpadear(_parpado)
	if _ojo:
		_ojo.cansancio = 1.0 if _ciego > 0.0 else _cansancio
		_ojo.mirando = veo
		_ojo.queue_redraw()


func al_reir() -> void:
	_ojo = null
	partida.yo().control = Jugador.Mando.LIBRE
	partida.marcador.poner_cuenta("")
	partida.marcador.limpiar_capa()
	partida.marcador.parpadear(0.0)
	monstruo.position = CASA + Vector3(1.6, 0, 0.6)
	monstruo.rotation = Vector3(0, -0.2, 0)
	monstruo.ponerse("")
	monstruo.pose = Muneco.Pose.RIE
	monstruo.reir(6.0)
	Sonido.en(monstruo, "risa_colmillo", 4.0)


func estado() -> Variant:
	return [_hechos, _halladas, monstruo.position, monstruo.rotation.y, monstruo.pose]


func poner_estado(datos: Variant) -> void:
	if not datos is Array:
		return
	_hechos.assign(datos[0])
	_halladas = datos[1]
	monstruo.position = datos[2]
	monstruo.rotation.y = datos[3]
	monstruo.pose = datos[4]


## El ojo que se va cerrando según se cansa la vista.
class Ojo extends Control:
	var cansancio := 0.0
	var mirando := false

	func _init() -> void:
		custom_minimum_size = Vector2(120, 60)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var medio := Vector2(60, 30)
		var abre := lerpf(24.0, 1.5, cansancio)
		var tono := Estilo.HUESO.lerp(Estilo.ROJO, clampf(cansancio * 1.3 - 0.3, 0.0, 1.0))
		var arriba := PackedVector2Array()
		var abajo := PackedVector2Array()
		for i in 25:
			var x := lerpf(-1.0, 1.0, i / 24.0)
			arriba.append(medio + Vector2(x * 52.0, -abre * (1.0 - x * x)))
			abajo.append(medio + Vector2(-x * 52.0, abre * (1.0 - x * x)))
		var forma := arriba + abajo.slice(1, 24)
		if abre > 3.0:
			draw_colored_polygon(forma, Color(tono, 0.92))
			draw_circle(medio, minf(15.0, abre), Color("8c2b5b") if mirando else Color("6a5a78"))
			draw_circle(medio, minf(7.0, abre), Estilo.NOCHE)
		forma.append(forma[0])
		draw_polyline(forma, Estilo.NOCHE, 5.0, true)
