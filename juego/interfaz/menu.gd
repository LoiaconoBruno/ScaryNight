class_name Menu
extends CanvasLayer
## Portada, entrada con código, ajustes y pausa.

signal salir_de_la_partida

var _raiz := Control.new()
var _columna: VBoxContainer
var _portada: Portada
var _en_pausa := false
var _codigo: LineEdit
var _mi_nombre: LineEdit
## Lo que el navegador llama al pegar. Hay que guardarlo, o deja de existir.
var _al_pegar: JavaScriptObject


func _ready() -> void:
	layer = 10
	add_to_group("tapan_la_foto")
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	if OS.has_feature("web"):
		_al_pegar = JavaScriptBridge.create_callback(func(datos: Array) -> void: pegar(str(datos[0])))
		JavaScriptBridge.get_interface("window").PEGAR = _al_pegar
	inicio("")
	var invitacion := Red.codigo_del_enlace()
	if invitacion != "":
		_invitado(invitacion)


## Escribe un texto copiado en la casilla que tenga el cursor.
func pegar(texto: String) -> void:
	var casilla := get_viewport().gui_get_focus_owner() as LineEdit
	if not casilla:
		return
	if casilla.has_selection():
		casilla.delete_text(casilla.get_selection_from_column(), casilla.get_selection_to_column())
	casilla.insert_text_at_caret(texto.strip_escapes())
	casilla.text_changed.emit(casilla.text)


func esconder() -> void:
	_limpiar()
	if _portada:
		_portada.queue_free()
		_portada = null


func _limpiar() -> void:
	if _mi_nombre: # se pulse lo que se pulse, el nombre escrito se queda guardado
		Ajustes.poner("nombre", Jugador.nombre_limpio(_mi_nombre.text))
		_mi_nombre = null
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
	_casilla_nombre()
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
	_opcion("Jugar en solitario", func() -> void:
		Micro.recordar()
		Red.solo())
	_opcion("Ajustes", _ajustes.bind(inicio.bind("")))
	if aviso == "": # con el aviso y el botón de volver no cabría todo
		_columna.add_child(_hueco(4))
		_columna.add_child(Estilo.texto("De 1 a 4 jugadores, con teclado y ratón.\nMejor con auriculares y en Chrome.", 16, Estilo.SUAVE, 0.1))
	if Propina.hay():
		Marcador.colocar(_raiz, Propina.boton(), 1.0, 1.0, -28, -24)
	_empezar_por(volver if volver else crear)


# Quien aún no ha dicho cómo se llama empieza por ahí. Con Intro pasa al botón principal.
func _empezar_por(principal: Button) -> void:
	_mi_nombre.text_submitted.connect(func(_texto: String) -> void: principal.grab_focus())
	(principal if _mi_nombre.text != "" else _mi_nombre).grab_focus()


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
	_casilla_nombre()
	var entrar := _opcion("Entrar en la mansión", func() -> void:
		_esperando("Llamando a la puerta…")
		Red.unirse(codigo), true)
	_opcion("Ir a la portada", inicio.bind(""))
	_empezar_por(entrar)


func _pedir_codigo() -> void:
	_empezar_columna()
	_rotulo()
	_columna.add_child(Estilo.texto("Escribe el código de cuatro letras", 20, Estilo.HUESO, 0.3, 6))
	_codigo = _campo(Red.LARGO_CODIGO, 44, 74, 1.1)
	_codigo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_codigo.keep_editing_on_text_submit = true # si falta una letra al pulsar Intro, se sigue escribiendo
	_codigo.max_length = 200 # se puede pegar con espacios, o el enlace entero: Red.limpiar deja las cuatro letras
	_columna.add_child(_codigo)
	var entrar := _opcion("Entrar", func() -> void: _probar_codigo(), true)
	entrar.disabled = true
	_opcion("Volver", inicio.bind(""))
	_codigo.text_changed.connect(func(texto: String) -> void:
		var puesto := _codigo.caret_column
		_codigo.text = Red.limpiar(texto)
		_codigo.caret_column = Red.limpiar(texto.left(puesto)).length()
		entrar.disabled = _codigo.text.length() < Red.LARGO_CODIGO)
	_codigo.text_submitted.connect(func(_texto: String) -> void: _probar_codigo())
	_codigo.grab_focus()


func _probar_codigo() -> void:
	if _codigo and _codigo.text.length() == Red.LARGO_CODIGO:
		var codigo := _codigo.text
		_esperando("Llamando a la puerta…")
		Red.unirse(codigo)


func _esperando(frase: String) -> void:
	Micro.recordar()
	_empezar_columna()
	_rotulo()
	var letra := Estilo.texto(frase, 24, Estilo.HUESO, 0.4, 6)
	_columna.add_child(letra)
	# Que se sepa por qué tarda: en internet, el servidor puede estar dormido; tras un corte, mi sitio sigue ocupado.
	letra.create_tween().tween_callback(func() -> void:
		letra.text = "Tu sitio aún figura como ocupado.\nEn medio minuto queda libre…" if Red.respuesta == "llena" else "La familia estaba durmiendo.\nTarda un minuto en levantarse…").set_delay(5.0)
	_opcion("Cancelar", func() -> void:
		Red.salir()
		inicio(""))


# ---------- Ajustes ----------

func _ajustes(volver: Callable) -> void:
	_empezar_columna(true)
	_columna.add_child(Estilo.texto("Ajustes", 44, Estilo.HUESO, 1.2, 12))
	_columna.add_child(_hueco(2))
	var entera := _columna
	var lados := HBoxContainer.new()
	lados.add_theme_constant_override("separation", 72)
	entera.add_child(lados)
	_columna = _media_columna(lados)
	_casilla_nombre()
	for fila: Array in [["musica", "Música"], ["efectos", "Efectos"], ["voces", "Voces"]]:
		_regla(fila[0], fila[1], 0.0, 1.0)
	_regla("raton", "Velocidad del ratón", 0.2, 3.0)
	_regla("brillo", "Brillo", 0.6, 2.0)
	_columna = _media_columna(lados)
	var graficos := _opcion("", func() -> void: pass)
	var escribir := func() -> void: graficos.text = "Gráficos: " + Ajustes.GRAFICOS[Ajustes.leer("graficos")]
	graficos.pressed.connect(func() -> void:
		Ajustes.poner("graficos", (int(Ajustes.leer("graficos")) + 1) % Ajustes.GRAFICOS.size())
		escribir.call())
	escribir.call()
	_interruptor("Pantalla completa", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN).toggled.connect(func(puesta: bool) -> void:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if puesta else DisplayServer.WINDOW_MODE_WINDOWED))
	_casilla("invertir", "Invertir arriba y abajo")
	_casilla("balanceo", "Balanceo al caminar")
	_casilla("sacudidas", "Sacudidas de la cámara")
	if Micro.hay():
		_vigilar_micro(_casilla("microfono", "Cantar con el micrófono"))
	_columna = entera
	_columna.add_child(_hueco(2))
	var atras := _opcion("Volver", volver, true)
	atras.custom_minimum_size.x = 420
	atras.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_mi_nombre.text_submitted.connect(func(_texto: String) -> void: atras.grab_focus())
	atras.grab_focus()


func _media_columna(en: Control) -> VBoxContainer:
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	columna.custom_minimum_size.x = 420
	en.add_child(columna)
	return columna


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
	Estilo.vestir_barra(barra)
	barra.value_changed.connect(func(valor: float) -> void:
		Ajustes.poner(clave, valor)
		if clave not in ["raton", "brillo"]:
			Sonido.efecto("voz_ba" if clave == "voces" else "boton", -4.0, 1.0, "Voces" if clave == "voces" else "Efectos"))
	fila.add_child(barra)
	_columna.add_child(fila)


func _casilla(clave: String, nombre: String) -> CheckButton:
	var casilla := _interruptor(nombre, Ajustes.leer(clave))
	casilla.toggled.connect(func(puesto: bool) -> void:
		Ajustes.poner(clave, puesto)
		if clave == "microfono" and puesto:
			Micro.pedir())
	return casilla


# Si el navegador no deja usar el micrófono, el interruptor vuelve a su sitio y lo dice.
func _vigilar_micro(casilla: CheckButton) -> void:
	var frase := casilla.text
	casilla.create_tween().set_loops().tween_callback(func() -> void:
		if not casilla.button_pressed:
			return
		casilla.text = "El navegador no deja usar el micrófono" if Micro.negado() else frase
		if Micro.negado():
			Ajustes.poner("microfono", false)
			casilla.set_pressed_no_signal(false)).set_delay(0.25)


func _interruptor(nombre: String, puesto: bool) -> CheckButton:
	var casilla := CheckButton.new()
	casilla.text = nombre
	casilla.button_pressed = puesto
	casilla.custom_minimum_size = Vector2(420, 40)
	casilla.add_theme_font_override("font", Estilo.letra(0.3))
	casilla.add_theme_font_size_override("font_size", 20)
	for estado: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		casilla.add_theme_color_override(estado, Estilo.HUESO)
	casilla.add_theme_color_override("font_outline_color", Estilo.NOCHE)
	casilla.add_theme_constant_override("outline_size", 5)
	Estilo.vestir_interruptor(casilla)
	casilla.toggled.connect(func(_puesto: bool) -> void: Sonido.efecto("boton", -10.0))
	_columna.add_child(casilla)
	return casilla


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
	var solos := partida.jugadores().size() == 1
	_columna.add_child(Estilo.texto("La casa sigue ahí fuera." if solos else "Tus amigos siguen jugando.", 19, Estilo.SUAVE, 0.2, 5))
	if Red.codigo != "":
		_columna.add_child(Estilo.texto("Código: " + Red.codigo, 28, Estilo.PIZZA, 0.9, 7))
	_opcion("Seguir", _seguir.bind(partida), true).grab_focus()
	_opcion("Controles", _controles.bind(partida))
	_opcion("Ajustes", _ajustes.bind(_pausa.bind(partida)))
	var a_medias := partida.fase != Partida.Fase.ESPERA
	# Quien creó la partida tiene una salida si algo se atasca, y decide por todos.
	if partida.manda() and a_medias:
		if partida.fase == Partida.Fase.JUEGO and partida.sala != Partida.CAZA:
			_opcion("Saltar esta sala", _seguro.bind(partida, "El reto se da por ganado\ny se abre la puerta.", "Saltar esta sala", partida.saltar_sala))
		_opcion("Volver a la sala de espera", _seguro.bind(partida, "La noche se queda a medias." if solos else "La noche se queda a medias para todos.\nNadie tiene que volver a entrar.", "Volver a la sala de espera", partida.otra_vez))
	var salir := func() -> void: salir_de_la_partida.emit()
	if partida.manda() and not solos:
		_opcion("Salir de la mansión", _seguro.bind(partida, "Creaste tú la partida:\nsi sales, se acaba para todos.", "Salir de la mansión", salir, false))
	else:
		_opcion("Salir de la mansión", salir)


func _seguir(partida: Partida) -> void:
	partida.pausa = false
	# En la pantalla final hay botones que pulsar: el ratón se queda suelto.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if partida.raton_suelto else Input.MOUSE_MODE_CAPTURED


# Lo que no tiene vuelta atrás se pregunta dos veces. Al salir no se sigue jugando: si se pidiera el
# ratón para jugar, el navegador lo daría tarde, ya en la portada.
func _seguro(partida: Partida, frase: String, accion: String, hacer: Callable, y_seguir := true) -> void:
	_empezar_columna(true)
	_columna.add_child(Estilo.texto("¿Seguro?", 50, Estilo.HUESO, 1.3, 12))
	_columna.add_child(Estilo.texto(frase, 22, Estilo.HUESO, 0.3, 6))
	_columna.add_child(_hueco(6))
	_opcion(accion, func() -> void:
		if y_seguir:
			_seguir(partida)
		hacer.call())
	_opcion("Mejor no", _pausa.bind(partida), true).grab_focus()


func _controles(partida: Partida) -> void:
	_empezar_columna(true)
	_columna.add_child(Estilo.texto("Controles", 44, Estilo.HUESO, 1.2, 12))
	var teclas := [["W A S D", "Caminar"], ["Ratón", "Mirar"], ["Espacio", "Saltar"], ["C", "Agacharse"], ["E", "Agarrar, pasar, buscar, acusar"], ["F", "Encender la linterna"], ["Clic", "Lanzar la pizza"], ["Flechas", "Cantar y bailar"], ["P", "Abrir este menú"]]
	if partida.manda():
		teclas.append(["Intro", "Pasar a la frase siguiente"])
	if partida.sala == Partida.CAZA:
		teclas = [["W A S D", "Caminar"], ["Ratón", "Mirar"], ["Espacio", "Saltar"], ["C", "Agacharse"], ["E", "Agarrar porciones y descolgar amigos"], ["F", "Encender la linterna"], ["P", "Abrir este menú"]]
		if partida.yo().es_malo:
			teclas = [["W A S D", "Caminar"], ["Ratón", "Mirar"], ["Espacio", "Saltar"], ["Clic", "Atrapar a quien tengas delante"], ["F", "Usar tu poder"], ["P", "Abrir este menú"]]
	for fila: Array in teclas:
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
	else:
		# Sombra a la izquierda: así las letras se leen sobre el vestíbulo.
		var paso := Gradient.new()
		paso.set_color(0, Color(Estilo.NOCHE, 0.92))
		paso.set_color(1, Color(Estilo.NOCHE, 0.0))
		paso.add_point(0.5, Color(Estilo.NOCHE, 0.72))
		var pinta := GradientTexture2D.new()
		pinta.gradient = paso
		var velo := TextureRect.new()
		velo.texture = pinta
		velo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		velo.stretch_mode = TextureRect.STRETCH_SCALE
		velo.set_anchors_preset(Control.PRESET_FULL_RECT)
		velo.anchor_right = 0.56
		velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


func _campo(largo: int, tam: int, alto: float, gordo: float) -> LineEdit:
	var campo := LineEdit.new()
	campo.max_length = largo
	campo.context_menu_enabled = false # su «Pegar» no va bien en el navegador; con las teclas sí
	campo.custom_minimum_size = Vector2(0, alto)
	campo.add_theme_font_override("font", Estilo.letra(gordo))
	campo.add_theme_font_size_override("font_size", tam)
	campo.add_theme_color_override("font_color", Estilo.NOCHE)
	campo.add_theme_color_override("caret_color", Estilo.NOCHE)
	campo.add_theme_color_override("font_selected_color", Estilo.NOCHE)
	campo.add_theme_color_override("selection_color", Estilo.PIZZA)
	campo.add_theme_color_override("font_placeholder_color", Color(Estilo.NOCHE, 0.55))
	campo.add_theme_stylebox_override("normal", Estilo.fondo(Estilo.HUESO, 10, 14))
	campo.add_theme_stylebox_override("focus", Estilo.fondo(Color.TRANSPARENT, 10, 14, Estilo.PIZZA))
	return campo


# El nombre con el que te verán los demás.
func _casilla_nombre() -> void:
	var fila := HBoxContainer.new()
	var letra := Estilo.texto("Te llamas", 20, Estilo.HUESO, 0.3, 5)
	letra.custom_minimum_size.x = 118
	fila.add_child(letra)
	_mi_nombre = _campo(Jugador.LARGO_NOMBRE, 22, 48, 0.5)
	_mi_nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mi_nombre.placeholder_text = "Escribe tu nombre"
	_mi_nombre.text = Jugador.nombre_limpio(Ajustes.leer("nombre"))
	var campo := _mi_nombre
	campo.text_changed.connect(func(texto: String) -> void:
		var vale := Jugador.letras_validas(texto)
		if vale != texto:
			var puesto := campo.caret_column - (texto.length() - vale.length())
			campo.text = vale
			campo.caret_column = puesto)
	fila.add_child(campo)
	_columna.add_child(fila)


func _hueco(alto: float) -> Control:
	var nada := Control.new()
	nada.custom_minimum_size.y = alto
	nada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return nada
