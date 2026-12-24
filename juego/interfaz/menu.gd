class_name Menu
extends CanvasLayer
## Portada, entrada con código, ajustes y pausa.

signal salir_de_la_partida

var _raiz := Control.new()
var _columna: VBoxContainer
var _portada: Portada
var _en_pausa := false
var _codigo: LineEdit


func _ready() -> void:
	layer = 10
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	inicio("")
	var invitacion := Red.codigo_del_enlace()
	if invitacion != "":
		_invitado(invitacion)


func esconder() -> void:
	_limpiar()
	if _portada:
		_portada.queue_free()
		_portada = null


func _limpiar() -> void:
	for nodo in _raiz.get_children():
		nodo.queue_free()
	_columna = null
	_codigo = null


# ---------- Portada ----------

func inicio(aviso: String) -> void:
	_en_pausa = false
	if not _portada:
		_portada = Portada.new()
		get_parent().add_child.call_deferred(_portada)
	Sonido.musica("tema")
	_empezar_columna()
	_rotulo()
	if aviso != "":
		_aviso(aviso, Estilo.ROJO)
	var perdida := Red.perdida
	var volver: Button
	if perdida != "":
		volver = _opcion("Volver a la partida " + perdida, func() -> void:
			_esperando("Llamando a la puerta…")
			Red.unirse(perdida), true)
	var crear := _opcion("Crear partida", func() -> void:
		_esperando("Abriendo la mansión…")
		Red.crear(), perdida == "")
	_opcion("Unirse con un código", _pedir_codigo)
	_opcion("Jugar en solitario", func() -> void: Red.solo())
	_opcion("Ajustes", _ajustes.bind(inicio.bind("")))
	_columna.add_child(_hueco(4))
	_columna.add_child(Estilo.texto("De 1 a 4 jugadores, con teclado y ratón.\nMejor con auriculares y en Chrome.", 16, Estilo.SUAVE, 0.1))
	(volver if volver else crear).grab_focus()


func _rotulo() -> void:
	var titulo := Estilo.texto("ScaryNight", 82, Estilo.HUESO, 1.5, 18)
	titulo.add_theme_constant_override("line_spacing", 0)
	_columna.add_child(titulo)
	var lema := Estilo.texto("Haz reír a los monstruos\no te quedas de perchero.", 25, Estilo.PIZZA, 0.6, 8)
	_columna.add_child(lema)
	_columna.add_child(_hueco(10))


func _invitado(codigo: String) -> void:
	_empezar_columna()
	_rotulo()
	_columna.add_child(Estilo.texto("Te esperan en la partida " + codigo, 22, Estilo.HUESO, 0.4, 6))
	var entrar := _opcion("Entrar en la mansión", func() -> void:
		_esperando("Llamando a la puerta…")
		Red.unirse(codigo), true)
	_opcion("Ir a la portada", inicio.bind(""))
	entrar.grab_focus()


func _pedir_codigo() -> void:
	_empezar_columna()
	_rotulo()
	_columna.add_child(Estilo.texto("Escribe el código de cuatro letras", 20, Estilo.HUESO, 0.3, 6))
	_codigo = LineEdit.new()
	_codigo.max_length = Red.LARGO_CODIGO
	_codigo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_codigo.custom_minimum_size = Vector2(0, 74)
	_codigo.add_theme_font_override("font", Estilo.letra(1.1))
	_codigo.add_theme_font_size_override("font_size", 44)
	_codigo.add_theme_color_override("font_color", Estilo.NOCHE)
	_codigo.add_theme_color_override("caret_color", Estilo.NOCHE)
	_codigo.add_theme_stylebox_override("normal", Estilo.fondo(Estilo.HUESO, 10, 12))
	_codigo.add_theme_stylebox_override("focus", Estilo.fondo(Color.TRANSPARENT, 10, 12, Estilo.PIZZA))
	_columna.add_child(_codigo)
	var entrar := _opcion("Entrar", func() -> void: _probar_codigo(), true)
	entrar.disabled = true
	_opcion("Volver", inicio.bind(""))
	_codigo.text_changed.connect(func(texto: String) -> void:
		var puesto := _codigo.caret_column
		_codigo.text = texto.to_upper()
		_codigo.caret_column = puesto
		entrar.disabled = texto.length() < Red.LARGO_CODIGO)
	_codigo.text_submitted.connect(func(_texto: String) -> void: _probar_codigo())
	_codigo.grab_focus()


func _probar_codigo() -> void:
	if _codigo and _codigo.text.length() == Red.LARGO_CODIGO:
		var codigo := _codigo.text
		_esperando("Llamando a la puerta…")
		Red.unirse(codigo)


func _esperando(frase: String) -> void:
	_empezar_columna()
	_rotulo()
	var letra := Estilo.texto(frase, 24, Estilo.HUESO, 0.4, 6)
	_columna.add_child(letra)
	# En internet, el servidor puede estar dormido: que se sepa por qué tarda.
	letra.create_tween().tween_callback(letra.set_text.bind("La familia estaba durmiendo.\nTarda un minuto en levantarse…")).set_delay(5.0)
	_opcion("Cancelar", func() -> void:
		Red.salir()
		inicio(""))


# ---------- Ajustes ----------

func _ajustes(volver: Callable) -> void:
	_empezar_columna()
	_columna.add_child(Estilo.texto("Ajustes", 44, Estilo.HUESO, 1.2, 12))
	for fila: Array in [["musica", "Música"], ["efectos", "Efectos"], ["voces", "Voces"]]:
		_regla(fila[0], fila[1], 0.0, 1.0)
	_regla("raton", "Velocidad del ratón", 0.2, 3.0)
	_regla("brillo", "Brillo", 0.6, 2.0)
	var graficos := _opcion("", func() -> void: pass)
	var escribir := func() -> void: graficos.text = "Gráficos: " + Ajustes.GRAFICOS[Ajustes.leer("graficos")]
	graficos.pressed.connect(func() -> void:
		Ajustes.poner("graficos", (int(Ajustes.leer("graficos")) + 1) % Ajustes.GRAFICOS.size())
		escribir.call())
	escribir.call()
	_casilla("invertir", "Invertir arriba y abajo")
	_casilla("balanceo", "Balanceo al caminar")
	if Micro.hay():
		_casilla("microfono", "Cantar con el micrófono")
	_opcion("Volver", volver, true).grab_focus()


func _regla(clave: String, nombre: String, desde: float, hasta: float) -> void:
	var fila := HBoxContainer.new()
	var letra := Estilo.texto(nombre, 20, Estilo.HUESO, 0.3, 5)
	letra.custom_minimum_size.x = 210
	fila.add_child(letra)
	var barra := HSlider.new()
	barra.min_value = desde
	barra.max_value = hasta
	barra.step = 0.05
	barra.value = Ajustes.leer(clave)
	barra.custom_minimum_size = Vector2(210, 34)
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.value_changed.connect(func(valor: float) -> void:
		Ajustes.poner(clave, valor)
		if clave not in ["raton", "brillo"]:
			Sonido.efecto("voz_ba" if clave == "voces" else "boton", -4.0, 1.0, "Voces" if clave == "voces" else "Efectos"))
	fila.add_child(barra)
	_columna.add_child(fila)


func _casilla(clave: String, nombre: String) -> void:
	var casilla := CheckButton.new()
	casilla.text = nombre
	casilla.button_pressed = Ajustes.leer(clave)
	casilla.custom_minimum_size = Vector2(420, 40)
	casilla.add_theme_font_override("font", Estilo.letra(0.3))
	casilla.add_theme_font_size_override("font_size", 20)
	for estado: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		casilla.add_theme_color_override(estado, Estilo.HUESO)
	casilla.add_theme_color_override("font_outline_color", Estilo.NOCHE)
	casilla.add_theme_constant_override("outline_size", 5)
	casilla.toggled.connect(func(puesto: bool) -> void:
		Ajustes.poner(clave, puesto)
		if clave == "microfono" and puesto:
			Micro.pedir())
	_columna.add_child(casilla)


# ---------- Pausa ----------

func vigilar(partida: Partida) -> void:
	if partida.pausa == _en_pausa:
		return
	_en_pausa = partida.pausa
	if _en_pausa:
		_pausa(partida)
	else:
		_limpiar()


func _pausa(partida: Partida) -> void:
	_empezar_columna(true)
	_columna.add_child(Estilo.texto("Un respiro", 50, Estilo.HUESO, 1.3, 12))
	_columna.add_child(Estilo.texto("Tus amigos siguen jugando." if not Red.en_solitario else "La casa sigue ahí fuera.", 19, Estilo.SUAVE, 0.2, 5))
	if Red.codigo != "":
		_columna.add_child(Estilo.texto("Código: " + Red.codigo, 28, Estilo.PIZZA, 0.9, 7))
	_opcion("Seguir", func() -> void:
		partida.pausa = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED, true).grab_focus()
	_opcion("Controles", _controles.bind(partida))
	_opcion("Ajustes", _ajustes.bind(_pausa.bind(partida)))
	_opcion("Salir de la mansión", func() -> void: salir_de_la_partida.emit())


func _controles(partida: Partida) -> void:
	_empezar_columna(true)
	_columna.add_child(Estilo.texto("Controles", 44, Estilo.HUESO, 1.2, 12))
	for fila: Array in [["W A S D", "Caminar"], ["Ratón", "Mirar"], ["Espacio", "Saltar"], ["C", "Agacharse"], ["E", "Agarrar, pasar, buscar, acusar"], ["Clic", "Lanzar la pizza"], ["Flechas", "Cantar y bailar"], ["P", "Abrir este menú"]]:
		var linea := HBoxContainer.new()
		linea.add_theme_constant_override("separation", 16)
		var caja := Estilo.tecla(fila[0], 18)
		caja.custom_minimum_size.x = 112
		linea.add_child(caja)
		linea.add_child(Estilo.texto(fila[1], 20, Estilo.HUESO, 0.3, 5))
		_columna.add_child(linea)
	_opcion("Volver", _pausa.bind(partida), true).grab_focus()


# ---------- Piezas ----------

func _empezar_columna(con_velo := false) -> void:
	_limpiar()
	if con_velo:
		var velo := ColorRect.new()
		velo.color = Color(Estilo.NOCHE, 0.78)
		velo.set_anchors_preset(Control.PRESET_FULL_RECT)
		_raiz.add_child(velo)
	_columna = VBoxContainer.new()
	_columna.add_theme_constant_override("separation", 12)
	_columna.custom_minimum_size.x = 420
	Marcador.colocar(_raiz, _columna, 0.0, 0.5, 84, 0)


func _opcion(frase: String, accion: Callable, principal := false) -> Button:
	var nodo := Estilo.boton(frase, principal)
	nodo.pressed.connect(accion)
	_columna.add_child(nodo)
	return nodo


func _aviso(frase: String, tono: Color) -> void:
	var caja := Estilo.panel(Color(Estilo.NOCHE, 0.9), 10, 16)
	var letra := Estilo.texto(frase, 19, tono, 0.4)
	letra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	letra.custom_minimum_size.x = 380
	caja.add_child(letra)
	_columna.add_child(caja)


func _hueco(alto: float) -> Control:
	var nada := Control.new()
	nada.custom_minimum_size.y = alto
	nada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return nada
