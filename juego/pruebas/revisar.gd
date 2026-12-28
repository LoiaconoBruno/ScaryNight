extends Node
## Carga todos los programas del juego, avisa de los que no se entienden, construye las
## ocho salas y repasa las piezas que comparten todas. Cualquier error que salga por el
## camino cuenta como fallo.
## godot --headless juego/pruebas/revisar.tscn

var _malos := 0
var _oido := Oido.new()


## Apunta los errores que el juego solo escribe y con los que sigue adelante.
class Oido extends Logger:
	var errores: Array[String] = []

	func _log_error(donde: String, archivo: String, linea: int, codigo: String, motivo: String, _editor: bool, tipo: int, _pila: Array[ScriptBacktrace]) -> void:
		if tipo != ERROR_TYPE_WARNING:
			errores.append("%s:%d (%s) %s" % [archivo, linea, donde, motivo if motivo else codigo])


func _ready() -> void:
	OS.add_logger(_oido)
	for ruta in _buscar("res://juego"):
		_mira(load(ruta) != null, ruta + " no se entiende")
	Engine.time_scale = 4.0
	await _relevos()
	await _teclas()
	await _codigos()
	await _salas()
	Sonido.musica("", 0.0)
	OS.remove_logger(_oido)
	for error in _oido.errores:
		_mira(false, error)
	print("revisados, con fallos: ", _malos)
	get_tree().quit(_malos)


func _buscar(carpeta: String) -> Array[String]:
	var lista: Array[String] = []
	for sub in DirAccess.get_directories_at(carpeta):
		lista.append_array(_buscar(carpeta + "/" + sub))
	for archivo in DirAccess.get_files_at(carpeta):
		if archivo.ends_with(".gd"):
			lista.append(carpeta + "/" + archivo)
	return lista


func _mira(bien: bool, si_no: String) -> void:
	if not bien:
		_malos += 1
		print("FALLO ", si_no)


func _pasan(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout


# Lo que se mueve otra vez antes de haber acabado se queda donde dice la última orden.
func _relevos() -> void:
	# Llegar tarde a la cocina: la portada, la música de la sala y, al momento, la canción empezada.
	Sonido.musica("tema")
	await _pasan(1.5)
	Sonido.musica("cocina")
	Sonido.musica("sopa", 0.0, 0.0, 5.0)
	var marcador := Marcador.new()
	add_child(marcador)
	marcador.gritar("¡Uno!", Color.WHITE, 0.5)
	marcador.oscurecer(1.0, 1.2)
	marcador.poner_sala("Una sala", "1:00")
	marcador.premiar([["Título", "Nombre"]], 1.0)
	await _pasan(0.6)
	marcador.gritar("¡Dos!", Color.WHITE, 3.0)
	marcador.fundir(Color.WHITE, 0.2)
	marcador.poner_sala("Otra sala", "2:00")
	marcador.premiar([["Título", "Nombre"]], 5.0)
	await _pasan(1.6)
	var altavoz: AudioStreamPlayer = Sonido._musicas[Sonido._turno]
	_mira(altavoz.playing and altavoz.volume_db > -1.0, "la canción no se oye: %.0f dB" % altavoz.volume_db)
	_mira(marcador._grito.modulate.a > 0.99, "el segundo cartel no se ve")
	_mira(marcador._velo.color.a < 0.01, "la pantalla se queda oscura")
	_mira(marcador._titulo.modulate.a > 0.99, "el segundo rótulo no se ve")
	_mira(marcador._premios.modulate.a > 0.99, "los segundos premios no se ven")
	marcador.despejar()
	await _pasan(0.8)
	for letrero: Control in [marcador._grito, marcador._titulo, marcador._premios]:
		_mira(letrero.modulate.a < 0.01, "queda algo escrito después de despejar")
	Sonido.musica("", 0.0)
	marcador.queue_free()


# Con el menú abierto, las flechas no cantan ni bailan.
func _teclas() -> void:
	var tira := Notas.new()
	add_child(tira)
	for abierto: bool in [true, false]:
		Notas.sordas = abierto
		tira.vaciar()
		tira.poner(0.0, "arriba")
		Input.action_press("flecha_arriba")
		await get_tree().process_frame
		await get_tree().process_frame
		_mira(tira.actual().is_empty() != abierto, "las notas " + ("oyen con el menú abierto" if abierto else "no oyen las teclas"))
		_mira(tira.sujeta("grita") != abierto, "la nota larga " + ("oye con el menú abierto" if abierto else "no oye la tecla"))
		Input.action_release("flecha_arriba")
		await get_tree().process_frame
	tira.queue_free()


# El código de la partida se escribe, se corrige y se pega de mil maneras.
func _codigos() -> void:
	for caso: Array in [["bcdf", "BCDF"], [" b c-d f ", "BCDF"], ["BCDFGH", "BCDF"], ["b4c", "BC"], ["", ""], ["https://casa.example/?sala=bcdf", "BCDF"], ["https://casa.example/?sala=BCDF&otra=1", "BCDF"]]:
		_mira(Red.limpiar(caso[0]) == caso[1], "el código «%s» queda en «%s»" % [caso[0], Red.limpiar(caso[0])])
	var menu := Menu.new()
	add_child(menu)
	menu._pedir_codigo()
	for caso: Array in [["", 0, "bcdf", "BCDF"], ["WXYZ", 0, "bcdf", "BCDF"], ["BCDF", 1, "x", "BXCD"], ["BC", 2, "D1F", "BCDF"]]:
		menu._codigo.text = caso[0]
		menu._codigo.caret_column = caso[1]
		for letra: String in caso[2]:
			var tecla := InputEventKey.new()
			tecla.pressed = true
			tecla.unicode = letra.unicode_at(0)
			get_viewport().push_input(tecla)
			await get_tree().process_frame
			if menu._codigo.text.length() == 3: # a quien le falta una letra y pulsa Intro se le deja seguir
				var intro := InputEventKey.new()
				intro.pressed = true
				intro.keycode = KEY_ENTER
				get_viewport().push_input(intro)
				await get_tree().process_frame
		_mira(menu._codigo.text == caso[3], "al escribir «%s» sobre «%s» queda «%s»" % [caso[2], caso[0], menu._codigo.text])
	for caso: Array in [["", "bcdf\n", "BCDF"], ["ZZ", "https://casa.example/?sala=GHJK", "GHJK"]]:
		menu._codigo.text = caso[0]
		menu._codigo.grab_focus()
		menu._codigo.select_all()
		menu.pegar(caso[1])
		await get_tree().process_frame
		_mira(menu._codigo.text == caso[2], "al pegar «%s» queda «%s»" % [caso[1], menu._codigo.text])
	menu.queue_free()
	await _pasan(0.4)


# Las ocho salas, una detrás de otra, con todos sus muebles.
func _salas() -> void:
	var partida := Partida.new()
	add_child(partida)
	partida.set_process_unhandled_input(false)
	for cual in Partida.SALAS.size() + 1:
		if cual != partida.sala:
			partida._ir_a(cual)
		await _pasan(0.6)
		var piezas := partida.reto.find_children("*", "GeometryInstance3D", true, false).size()
		_mira(partida.sala == cual and piezas > 30, "la sala %d sale con %d piezas" % [cual, piezas])
	partida.queue_free()
	await _pasan(0.4)
