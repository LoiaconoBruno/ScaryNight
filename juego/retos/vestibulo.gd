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
var _boton: Label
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
	var madera := Casa.color(Color("4a2f58"))
	Casa.sala(self, medidas, Casa.papel(Color("3a2453"), Color("4d3170"), Color("54385f")), Casa.suelo(0, Color("6b4460"), Color("3d2743")), Casa.color(Color("2a1a3b")), madera)
	Casa.caja(self, Vector3(0, 0.011, -5.5), Vector3(1.9, 0.02, 10.6), Casa.suelo(2, Color("7a2450"), Color("c98a4a"), 0.95), false)
	# Escalera que no lleva a ninguna parte.
	for i in 9:
		Casa.caja(self, Vector3(4.05, 0.1 + i * 0.2, -3.2 - i * 0.42), Vector3(1.9, 0.2, 0.42), madera)
		Casa.caja(self, Vector3(4.05, 0.215 + i * 0.2, -3.2 - i * 0.42), Vector3(1.1, 0.03, 0.44), Casa.color(Color("8c2b5b")), false)
		Casa.caja(self, Vector3(3.15, 0.75 + i * 0.2, -3.2 - i * 0.42), Vector3(0.07, 1.1, 0.07), Casa.color(Color("7d5480")), false)
	Casa.choque(self, Vector3(4.05, 1.0, -7.8), Vector3(1.9, 2.0, 1.6))
	Casa.caja(self, Vector3(4.05, 1.85, -7.9), Vector3(1.9, 0.12, 1.9), madera)
	var pasamanos := Casa.caja(self, Vector3(3.15, 2.1, -4.9), Vector3(0.1, 0.1, 4.0), Casa.color(Color("7d5480")), false)
	pasamanos.rotation.x = atan2(0.2, 0.42)
	Casa.mueble(self, "reloj", Vector3(-4.65, 0, -3.4), 90)
	Casa.mueble(self, "perchero", Vector3(-4.3, 0, -1.2), 60)
	Casa.mueble(self, "perchero", Vector3(-3.5, 0, -0.7), 20)
	Casa.mueble(self, "planta", Vector3(4.3, 0, -1.0))
	Casa.mueble(self, "sillon", Vector3(-4.25, 0, -8.6), 70)
	Casa.mueble(self, "candelabro", Vector3(-4.5, 0, -6.2), 90)
	Casa.mueble(self, "candelabro", Vector3(1.75, 0, -10.6))
	_mesa = Casa.mueble(self, "mesa", Vector3(2.0, 0, -7.4), -90)
	var arana := Casa.mueble(self, "lampara", Vector3(0, 3.55, -5.2), 0, 1.5, false)
	Casa.caja(arana, Vector3(0, 0.95, 0), Vector3(0.04, 0.6, 0.04), madera, false)
	Casa.sin_sombra(arana)
	_luces.append(Casa.llama(self, Vector3(0, 3.3, -5.2), Color("a8ffd6"), 2.6, 9.5, true))
	_luces.append(Casa.llama(self, Vector3(-4.0, 1.7, -6.2), Color("8dffc9"), 1.5, 4.5))
	_luces.append(Casa.llama(self, Vector3(1.75, 1.8, -10.0), Color("8dffc9"), 1.5, 4.5))
	colgar_cuadro(Vector3(-2.6, 0.95, -10.9), 0, 1.25)
	if partida == null or partida.fase == Partida.Fase.ESPERA:
		_calle()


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
	for x: float in [-4.5, -2.4, 2.6, 5.2]:
		Casa.caja(fuera, Vector3(x, 0.5, 5.0 + absf(x) * 0.4), Vector3(0.12, 1.4, 0.12), Casa.color(Color("151021")), false)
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
	_boton = Estilo.texto("", 21, Estilo.PIZZA, 0.7)
	letras.add_child(_boton)
	Marcador.colocar(partida.marcador.capa, caja, 0.0, 0.0, 24, 24)


func _pintar_lista() -> void:
	var gente := partida.jugadores()
	if _lista.get_child_count() != gente.size():
		for viejo in _lista.get_children():
			_lista.remove_child(viejo)
			viejo.queue_free()
		for alguien in gente:
			_lista.add_child(Estilo.texto(alguien.nombre() + (" (tú)" if alguien.es_mio else ""), 22, alguien.personaje().color, 0.6))
	_boton.text = "Pulsa Intro para empezar la noche" if manda() else "Empieza quien creó la partida"


func _unhandled_key_input(evento: InputEvent) -> void:
	if _panel and evento is InputEventKey and evento.pressed and evento.keycode == KEY_L and Red.enlace() != "":
		DisplayServer.clipboard_set(Red.enlace())
		partida.marcador.gritar("Enlace copiado", Estilo.ECTO, 0.7)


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
	await esperar(0.5)
	get_node("Calle").queue_free()
	await esperar(1.6)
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


## Para la portada: la lámpara alumbra menos y no quema a quien posa debajo.
func media_luz() -> void:
	_luces[0].fuerza = 1.1
