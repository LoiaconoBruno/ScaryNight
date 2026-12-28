extends Reto
## Sala 0. Sirve de sala de espera; después, el tío Abelardo cierra la puerta,
## presenta la pizza y enseña los controles con una lección de modales.

const ORDENES := {
	"reverencia": ["¡Reverencia!", "C"],
	"brinco": ["¡Un brinco!", "ESPACIO"],
	"quietos": ["¡Quietos!", "NI PARPADEAR"],
	"vuelta": ["¡Dadme la espalda!", "GIRA CON EL RATÓN"],
}
const REGANOS := [
	"Eso no ha sido una reverencia. Eso ha sido buscar una lentilla.",
	"He visto percheros con más gracia.",
	"En mi época, por menos, te retrataban.",
	"Otra vez, y ahora como si tuvierais columna.",
]

var _luna: OmniLight3D
var _luces: Array[OmniLight3D] = []
var _mesa: Node3D
var _panel: Control
var _lista: VBoxContainer
## Los que ya salen en la lista, con su nombre: si cambia algo, se vuelve a escribir.
var _apuntados := []
var _boton: Label
var _juego: Label
var _de_malo: Label
var _cartel: VBoxContainer
var _orden := ""
var _turno := 0
var _queda := 0.0
var _tiempo := 0.0
var _hecho := false
var _estropeado := false
var _aguante := 0.0


func _init() -> void:
	medidas = Vector3(10, 4.8, 11)
	titulo = "El vestíbulo"
	quien = "abelardo"
	ambiente = [Color("7d62a8"), 0.62, Color("150b20"), 0.012]
	musica_previa = "tema"
	factor = 0.9


func amueblar() -> void:
	var madera := Casa.madera(Color("5b3a63"))
	var clara := Casa.madera(Color("8a5f86"))
	var terciopelo := Casa.tela(Color("9a2350"))
	Casa.sala(self, medidas, Casa.papel(Color("3b2458"), Color("5c3c8c"), Color("5e3f68"), 1.0, 0.72), Casa.suelo(4, Color("8a5a62"), Color("46293f")), Casa.techo(0, Color("2f1d45"), Color("59387c"), Vector2(2.0, 1.84)), madera)
	Casa.vigas(self, medidas, Vector2(2.0, 1.84), madera, Vector2(0.24, 0.24))
	adornos.pintar([clara])
	adornos.alfombra(Vector3(0, 0, -5.5), Vector2(2.1, 10.4), Color("7d2350"), Color("d29a52"), Color("43184a"), false, 0.0, 1.05)
	_escalera(madera, clara)
	adornos.rincones(1.1)
	adornos.polvo(80)
	_pared_del_fuego(madera, terciopelo)
	_fondo()
	_entrada()
	_mesa = Casa.mueble(self, "mesa", Vector3(2.0, 0, -7.4), -90)
	adornos.alfombra(Vector3(2.0, 0.004, -7.4), Vector2(2.0, 2.0), Color("2f4a7d"), Color("d29a52"), Color("1f2a52"), true, 0.0, 0.8)
	# La araña grande, con sus trece velas.
	adornos.obra.caja(Vector3(0, 4.45, -5.5), Vector3(0.4, 0.12, 0.4), madera, Basis.IDENTITY, 0.04)
	adornos.colgar("arana_grande", Vector3(0, 4.4, -5.5), 0.1, 11.0, 1.15, Color("ffb48c"))
	_luces.append(Casa.llama(self, Vector3(0, 3.0, -5.5), Color("a8ffd6"), 2.6, 9.5, true))
	_luces.append(Casa.llama(self, Vector3(-3.3, 0.8, -7.6), Color("ff9a4a"), 1.9, 5.5))
	_luces.append(Casa.llama(self, Vector3(2.4, 1.8, -10.0), Color("8dffc9"), 1.4, 4.5))
	if partida == null or partida.fase == Partida.Fase.ESPERA:
		_calle()


# Ventana, reloj y una chimenea con dientes, con el sillón del abuelo al lado.
func _pared_del_fuego(madera: Material, terciopelo: ShaderMaterial) -> void:
	adornos.ventana(Vector3(-5.0, 1.3, -4.4), 90, Vector2(1.3, 2.6), madera, Vector2(0.12, 0.3), 1.0)
	adornos.cortinas(Vector3(-5.0, 4.12, -4.4), 90, 2.5, 3.95, terciopelo)
	Casa.mueble(self, "reloj", Vector3(-4.68, 0, -2.45), 90)
	Casa.mueble(self, "chimenea", Vector3(-5.0, 0, -7.6), 90)
	adornos.fuego(Vector3(-4.72, 0.14, -7.6), 90, Vector2(1.0, 0.85))
	adornos.vela(Vector3(-4.15, 0.55, -7.6), 1.2, 4.8, 1.25, Decorado.CALIDA)
	adornos.cuadro(Vector3(-4.99, 2.72, -7.6), 90, Vector2(1.0, 1.25), 0, true)
	adornos.poner("velas", Vector3(-4.62, 1.58, -6.7), 20, 0.85)
	adornos.poner("velas", Vector3(-4.62, 1.58, -8.5), 200, 0.7)
	adornos.poner("busto_pato", Vector3(-4.6, 1.58, -8.05), 80, 0.7)
	adornos.poner("calavera", Vector3(-4.58, 1.57, -7.15), 100, 0.9)
	Casa.mueble(self, "sillon", Vector3(-3.95, 0, -9.75), 25)
	adornos.poner("libros", Vector3(-3.1, 0, -10.3), 30, 1.1)
	adornos.poner("gato", Vector3(-3.95, 0.52, -9.72), 30, 0.95)
	adornos.apoyar("pedestal", Vector3(-4.65, 0, -10.6), 0, Vector3(0.9, 0.72, 0.9), Color("8d6aa0"))
	adornos.poner("gramofono", Vector3(-4.65, 0.7, -10.6), 40)
	adornos.colgar("jaula", Vector3(-2.95, 4.34, -9.9), 0.75, 30, 1.25)
	adornos.apoyar("candelabro", Vector3(-4.62, 0, -5.95), 90)


# La pared de la puerta que da al pasillo, vigilada por dos armaduras.
func _fondo() -> void:
	colgar_cuadro(Vector3(-2.6, 0.95, -10.9), 0, 1.25)
	adornos.apoyar("armadura", Vector3(-1.28, 0, -10.62), 6)
	adornos.apoyar("armadura", Vector3(1.45, 0, -10.62), -8)
	adornos.poner("escudo", Vector3(0, 3.4, -10.96), 0, 1.25)
	adornos.apoyar("candelabro", Vector3(2.4, 0, -10.6))
	adornos.poner("trofeo", Vector3(2.45, 2.75, -10.98), 0, 1.15)
	adornos.apoyar("pedestal", Vector3(3.55, 0, -10.55), 0, 1.0, Color("8d6aa0"))
	adornos.poner("busto", Vector3(3.55, 0.97, -10.55), -12, 1.0)
	adornos.poner("fantasmita", Vector3(3.9, 2.0, -8.15), -38, 1.15)
	adornos.poner("murcielago", Vector3(-2.75, 4.56, -2.76), 20)
	adornos.poner("murcielago", Vector3(-2.45, 4.56, -2.76), -15, 0.85)
	adornos.poner("murcielago", Vector3(3.3, 4.56, -9.2), 70)


func _entrada() -> void:
	Casa.mueble(self, "perchero", Vector3(-4.3, 0, -1.2), 60)
	Casa.mueble(self, "perchero", Vector3(-3.5, 0, -0.7), 20)
	adornos.apoyar("planta", Vector3(4.3, 0, -1.0))
	adornos.apoyar("paraguero", Vector3(1.35, 0, -0.4), 200)
	adornos.poner("trofeo", Vector3(-4.98, 3.0, -1.2), 90)
	adornos.cuadro(Vector3(-2.3, 2.15, -0.01), 180, Vector2(0.8, 1.0), 7, false, 4.0)
	adornos.cuadro(Vector3(2.6, 2.15, -0.01), 180, Vector2(0.8, 1.0), 12, false, -3.0)
	for lado: float in [-1.0, 1.0]:
		adornos.poner("aplique", Vector3(lado * 1.35, 2.0, -0.01), 180)
	adornos.poner("arania", Vector3(4.2, 3.35, -0.7), 210, 1.2)
	adornos.obra.caja(Vector3(4.2, 3.95, -0.7), Vector3(0.012, 1.3, 0.012), adornos.oro)
	# Los antepasados suben por la escalera.
	for datos: Array in [[1, -2.35, 1.95, 3.0], [2, -4.05, 2.75, -4.0], [3, -5.75, 3.1, 2.0], [5, -7.5, 3.35, -2.0]]:
		adornos.cuadro(Vector3(4.99, datos[2], datos[1]), -90, Vector2(0.82, 1.02), datos[0], datos[0] % 2 == 1, datos[3])
	adornos.poner("aplique", Vector3(4.98, 2.2, -3.2), -90)
	adornos.poner("aplique", Vector3(4.98, 3.05, -6.62), -90)


# Escalera que no lleva a ninguna parte, con su alfombra y su barandilla.
func _escalera(madera: Material, clara: Material) -> void:
	var alfombrilla := Casa.madera(Color("8c2b5b"), 0.0, 0.95)
	adornos.pintar([alfombrilla])
	for i in 9:
		var alto := (i + 1) * 0.2
		var z := -3.2 - i * 0.42
		adornos.obra.caja(Vector3(4.05, alto - 0.03, z + 0.02), Vector3(1.96, 0.06, 0.48), clara)
		adornos.obra.caja(Vector3(4.05, alto * 0.5 - 0.03, z), Vector3(1.86, alto - 0.06, 0.42), madera)
		adornos.obra.caja(Vector3(4.05, alto + 0.008, z), Vector3(1.05, 0.02, 0.47), alfombrilla)
		adornos.obra.caja(Vector3(4.05, alto - 0.1, z + 0.225), Vector3(1.05, 0.2, 0.03), alfombrilla)
		for cuarto: float in [-0.11, 0.1]:
			adornos.poner("balaustre", Vector3(3.17, alto, z + cuarto), 0, Vector3(1, 0.95, 1))
		Casa.choque(self, Vector3(4.05, alto * 0.5, z), Vector3(1.9, alto, 0.42))
	Casa.choque(self, Vector3(4.05, 1.0, -7.8), Vector3(1.9, 2.0, 1.6))
	adornos.obra.caja(Vector3(4.05, 1.86, -7.75), Vector3(1.96, 0.1, 1.7), clara)
	adornos.obra.caja(Vector3(4.05, 0.9, -7.75), Vector3(1.86, 1.82, 1.6), madera)
	for i in 6:
		adornos.poner("balaustre", Vector3(3.17, 1.9, -7.08 - i * 0.27), 0, Vector3(1, 0.95, 1))
	for i in 6:
		adornos.poner("balaustre", Vector3(3.45 + i * 0.28, 1.9, -8.52), 0, Vector3(1, 0.95, 1))
	var sube := atan2(0.2, 0.42)
	adornos.obra.caja(Vector3(3.17, 1.81, -4.9), Vector3(0.11, 0.075, Vector2(1.72, 3.6).length()), clara, Basis(Vector3.RIGHT, sube), 0.03)
	adornos.obra.caja(Vector3(3.17, 2.69, -7.7), Vector3(0.11, 0.075, 1.75), clara, Basis.IDENTITY, 0.03)
	adornos.obra.caja(Vector3(4.1, 2.69, -8.52), Vector3(1.9, 0.075, 0.11), clara, Basis.IDENTITY, 0.03)
	adornos.poner("poste", Vector3(3.17, 0, -2.88), -20)
	adornos.poner("poste", Vector3(3.17, 1.3, -6.86), -20)


# La noche que se ve por la puerta hasta que se cierra.
func _calle() -> void:
	var fuera := Node3D.new()
	fuera.name = "Calle"
	add_child(fuera)
	Casa.caja(fuera, Vector3(0, -0.12, 9.0), Vector3(30, 0.2, 18), Casa.color(Color("2c3a4c")), false)
	Casa.caja(fuera, Vector3(0, -0.01, 6.0), Vector3(1.8, 0.05, 11), Casa.color(Color("5d5470")), false)
	var disco := MeshInstance3D.new()
	disco.mesh = SphereMesh.new()
	disco.mesh.radius = 1.3
	disco.mesh.height = 2.6
	var brillo := Casa.color(Color("f2f7d0"))
	brillo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	brillo.disable_fog = true
	disco.material_override = brillo
	disco.position = Vector3(3.4, 7.2, 18)
	fuera.add_child(disco)
	for lado: float in [-1.0, 1.0]:
		adornos.poner("farola", Vector3(lado * 1.35, 0, 3.4), 180.0 + lado * 25.0)
		adornos.halo(Vector3(lado * 1.35, 2.8, 3.4), 0.9, Color("ffd9a0"), 0.6)
		for i in 4:
			adornos.poner("verja", Vector3(lado * (2.2 + i * 2.05), 0, 6.4), 0)
		Casa.mueble(fuera, "arbol", Vector3(lado * 4.6, 0, 9.5 + lado), lado * 70.0, 1.2, false)
	for datos: Array in [["lapida", -2.5, 4.3, 160.0], ["lapida_pato", 2.6, 4.6, 200.0], ["lapida", 3.7, 3.3, 215.0], ["lapida", -3.8, 5.5, 150.0], ["calabaza", -1.15, 1.2, 170.0], ["calabaza", 1.2, 1.35, 195.0]]:
		adornos.poner(datos[0], Vector3(datos[1], 0, datos[2]), datos[3])
	adornos.niebla(Vector3(0, 0, 8.5), Vector2(26, 15), Color("6f8fc8"), 0.4, 2)
	Casa.choque(fuera, Vector3(0, 1.3, 0.7), Vector3(2.4, 2.6, 0.2))
	_luna = Casa.luz(fuera, Vector3(0.6, 2.6, 2.2), Color("a9c4ff"), 2.2, 7.0)


func construir(con_entrada: bool) -> void:
	super(con_entrada)
	if partida and partida.fase == Partida.Fase.ESPERA:
		entrada.poner(true)
		_hacer_panel()


# ---------- Sala de espera ----------

func _hacer_panel() -> void:
	var caja := Estilo.panel(Color(Estilo.NOCHE, 0.88), 14, 26)
	_panel = caja
	var letras := VBoxContainer.new()
	letras.add_theme_constant_override("separation", 6)
	caja.add_child(letras)
	if not Red.en_solitario:
		letras.add_child(Estilo.texto("Código de la partida", 18, Estilo.SUAVE))
		letras.add_child(Estilo.texto(Red.codigo, 58, Estilo.PIZZA, 1.2))
		var ayuda := Estilo.texto("Pulsa L para copiar el enlace y mandárselo a tus amigos" if Red.enlace() != "" else "Tus amigos entran con este código", 17, Estilo.SUAVE)
		letras.add_child(ayuda)
		letras.add_child(HSeparator.new())
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 0)
	letras.add_child(_lista)
	if not Red.en_solitario:
		letras.add_child(HSeparator.new())
		_juego = _fila(letras, "M")
		_de_malo = _fila(letras, "N")
	_boton = Estilo.texto("", 21, Estilo.PIZZA, 0.7)
	letras.add_child(_boton)
	Marcador.colocar(partida.marcador.capa, caja, 0.0, 0.0, 24, 24)


# Solo quien creó la partida elige, así que solo a esa persona se le enseñan las teclas.
func _fila(letras: Control, tecla: String) -> Label:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	if manda():
		fila.add_child(Estilo.tecla(tecla, 16))
	var letra := Estilo.texto("", 19, Estilo.HUESO, 0.4)
	fila.add_child(letra)
	letras.add_child(fila)
	return letra


func _pintar_lista() -> void:
	var gente := partida.jugadores()
	if _juego:
		_juego.text = "Se juega a: " + ("Uno es el malo" if partida.de_caza else "La noche en la mansión")
		_de_malo.get_parent().visible = partida.de_caza
		_de_malo.text = "Hace de malo: " + (partida.nombre_de(partida.malo) if partida.jugador(partida.malo) else "a suertes")
	var estan := gente.map(func(j: Jugador) -> String: return "%d %s" % [j.id, j.nombre()])
	if estan != _apuntados:
		_apuntados = estan
		for viejo in _lista.get_children():
			_lista.remove_child(viejo)
			viejo.queue_free()
		for alguien in gente:
			var fila := HBoxContainer.new()
			fila.add_theme_constant_override("separation", 10)
			fila.add_child(Estilo.texto(alguien.nombre() + (" (tú)" if alguien.es_mio else ""), 22, alguien.personaje().color, 0.6))
			if alguien.nombre() != alguien.personaje().nombre:
				var papel := Estilo.texto("hace de " + str(alguien.personaje().nombre), 16, Estilo.SUAVE)
				papel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				fila.add_child(papel)
			_lista.add_child(fila)
	if not manda():
		_boton.text = "Empieza quien creó la partida"
	elif partida.de_caza and gente.size() < 2:
		_boton.text = "Falta al menos un amigo para empezar"
	else:
		_boton.text = "Pulsa Intro para empezar" + ("" if partida.de_caza else " la noche")


func _unhandled_key_input(evento: InputEvent) -> void:
	if not _panel or partida.pausa or not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	match evento.keycode:
		KEY_L:
			if Red.enlace() != "":
				DisplayServer.clipboard_set(Red.enlace())
				partida.marcador.gritar("Enlace copiado", Estilo.ECTO, 0.7)
		KEY_M:
			if _juego and manda():
				partida.elegir(not partida.de_caza, partida.malo)
				Sonido.efecto("boton", -8.0)
		KEY_N:
			if _juego and manda() and partida.de_caza:
				partida.elegir(true, _siguiente(partida.malo))
				Sonido.efecto("boton", -8.0)


# A suertes, y después cada uno de los que están, por orden.
func _siguiente(quien: int) -> int:
	var turnos: Array[int] = [0]
	for alguien in partida.jugadores():
		turnos.append(alguien.id)
	return turnos[(turnos.find(quien) + 1) % turnos.size()]


# ---------- El portazo ----------

func al_presentar() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
	if has_node("Calle"):
		_portazo()


func _portazo() -> void:
	Sonido.musica("", 0.1)
	Sonido.efecto("trueno", 0.0)
	partida.marcador.fundir(Color(0.85, 0.9, 1.0, 0.9), 0.5)
	entrada.cerrar()
	partida.yo().sacudir(1.0)
	partida.penumbra(0.12, 0.05)
	for luz in _luces:
		luz.viva = 0.0
	adornos.avivar(0.0)
	await esperar(0.5)
	get_node("Calle").queue_free()
	await esperar(0.6)
	if not partida.yo().linterna:
		partida.yo().linterna = true
		Sonido.efecto("clic", -4.0)
	partida.marcador.poner_nota("La linterna se enciende y se apaga con la F", 5.0)
	await esperar(1.0)
	create_tween().tween_method(adornos.avivar, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_BOUNCE)
	for luz in _luces:
		Sonido.efecto("vela", -8.0, randf_range(0.9, 1.2))
		create_tween().tween_property(luz, "viva", 1.0, 0.3)
		await esperar(0.35)
	partida.penumbra(1.0, 1.0)
	Sonido.musica("vestibulo", 2.0)


func presentar() -> void:
	partida.pizza.aparecer(_mesa.global_position + Vector3.UP * 0.8)
	await esperar(4.2)
	await decir("abelardo", "Más visitas. A los últimos todavía los tenemos de percheros.")
	await decir("abelardo", "Soy el tío Abelardo. Trescientos años colgado y nadie me ha puesto recto.")
	await decir("abelardo", "Aquí nadie se ríe desde 1726. Haced reír a la familia y se abrirán las puertas. Si no… siempre faltan percheros.")
	if partida.pizza.lleva == 0:
		soltar("abelardo", "¿Y esa pizza de la mesa? Yo no he pedido nada. Llevadla, que gotea.")
	else:
		await decir("abelardo", "¿Y esa pizza? Yo no he pedido nada. Y firmar el recibo, menos.")
	for i in 60:
		if partida.pizza.lleva != 0:
			break
		if i == 30:
			soltar("abelardo", "La pizza. En la mesa. Tecla E. No muerde: eso es en la biblioteca.")
		await esperar(0.5)
	if partida.pizza.lleva == 0:
		partida.pizza.dar(partida.jugadores().pick_random().id)
	await decir("abelardo", "%s la lleva. Hay una sola: se pasa, se lanza y se enfría. Como los matrimonios." % partida.nombre_de(partida.pizza.lleva))
	await decir("abelardo", "Y ahora, modales. Haced lo que yo diga, y deprisa.")


# ---------- La lección de modales ----------

func dirigir() -> void:
	var turno := 0
	var bolsa: Array = []
	while jugando():
		if bolsa.is_empty():
			bolsa = ORDENES.keys()
			bolsa.shuffle()
		var cual: String = "reverencia" if turno == 0 else bolsa.pop_back()
		var plazo := maxf(3.2 - turno * 0.2, 1.9)
		turno += 1
		var ronda := nueva_ronda()
		todos("orden", [ronda, cual, plazo])
		partida.decir("abelardo", ORDENES[cual][0], 1.2)
		var votos := await esperar_votos(plazo + 1.0)
		var como := puntuar(votos)
		await esperar(1.3)
		if como == -1 and jugando():
			await decir("abelardo", REGANOS[turno % REGANOS.size()])


func al_pasar(clave: String, datos: Variant) -> void:
	if clave != "orden":
		return
	_turno = datos[0]
	_orden = datos[1]
	_queda = datos[2]
	_tiempo = 0.0
	_hecho = false
	_estropeado = false
	_aguante = 0.0
	if _cartel:
		_cartel.queue_free()
	_cartel = VBoxContainer.new()
	_cartel.add_theme_constant_override("separation", 8)
	var frase := Estilo.texto(ORDENES[_orden][0], 58, Estilo.PIZZA, 1.3, 16)
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartel.add_child(frase)
	var tecla := Estilo.tecla(ORDENES[_orden][1], 24)
	tecla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cartel.add_child(tecla)
	Marcador.colocar(partida.marcador.capa, _cartel, 0.5, 0.3)
	Sonido.efecto("orden", -6.0)


func _process(delta: float) -> void:
	if _panel:
		_pintar_lista()
	if _orden == "":
		return
	_tiempo += delta
	_queda -= delta
	var mio := partida.yo()
	var quieto := mio.velocity.length() < 0.6 and not mio.agachado
	match _orden:
		"reverencia":
			_aguante = _aguante + delta if mio.agachado else 0.0
			_hecho = _hecho or _aguante > 0.2
		"brinco":
			_hecho = _hecho or mio.velocity.y > 2.0
		"vuelta":
			var hasta := cuadro.global_position - mio.global_position
			_hecho = _hecho or mio.frente().dot(hasta.normalized()) < -0.5
		"quietos":
			if _tiempo > 0.8 and not quieto:
				_estropeado = true
			_hecho = _queda <= 0.0 and not _estropeado
	if _hecho or _estropeado or _queda <= 0.0:
		_orden = ""
		_cartel.queue_free()
		_cartel = null
		votar(_turno, _hecho)


func al_reir() -> void:
	if _cartel:
		_cartel.queue_free()
		_cartel = null
	_orden = ""
	cuadro.reir(2.5)
	Sonido.en(cuadro, "risa_abelardo")


func celebrar() -> void:
	await esperar(2.2)
	await decir("abelardo", "Ja. Je. Eso no ha sido risa: ha sido polvo.")
	await decir("abelardo", "La primera puerta la abre la cortesía. Las demás, el ridículo. Pasad, pasad.")


func premios() -> Array:
	return [["Reverencia con crujido", "fallos", 2], ["Modales de palacio", "aciertos", 3]]


# Quien llega cuando la puerta ya se ha cerrado se perdió el portazo, pero no la música.
func poner_estado(_datos: Variant) -> void:
	if partida.fase != Partida.Fase.PRESENTACION and partida.fase != Partida.Fase.ESPERA:
		Sonido.musica("vestibulo")
