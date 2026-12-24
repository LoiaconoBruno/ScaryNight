extends Node
## Del menú a la mansión y vuelta.

const ROBOT := "res://juego/pruebas/robot.gd"
## Con menos imágenes por segundo que estas durante un rato, los gráficos se aligeran.
const POCAS := 28.0
const RATO := 5000

var partida: Partida
var menu: Menu

var _lento_desde := 0


func _ready() -> void:
	name = "Principal"
	Red.entrado.connect(_entrar)
	Red.salido.connect(_volver)
	menu = Menu.new()
	add_child(menu)
	menu.salir_de_la_partida.connect(func() -> void:
		Red.salir()
		_volver(""))
	get_window().size_changed.connect(_pintar)
	Ajustes.cambiado.connect(func(clave: String) -> void:
		if clave == "graficos":
			_pintar())
	_pintar()
	# Los robots de prueba no viajan en la versión que se publica.
	if ResourceLoader.exists(ROBOT):
		add_child(load(ROBOT).new())


func _entrar() -> void:
	menu.esconder()
	partida = Partida.new()
	add_child(partida)
	partida.abandonada.connect(func() -> void:
		Red.salir()
		_volver(""))


func _volver(aviso: String) -> void:
	if partida:
		partida.queue_free()
		partida.name = "PartidaVieja"
		partida = null
	Sonido.callar()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.inicio(aviso)


# Nitidez y sombras: lo que más trabajo da a la tarjeta gráfica.
func _pintar() -> void:
	var rapidos := Ajustes.rapidos()
	get_viewport().scaling_3d_scale = clampf((720.0 if rapidos else 1200.0) / get_window().size.y, 0.35, 1.0)
	get_tree().set_group("sombras", "shadow_enabled", not rapidos)


func _vigilar_ritmo() -> void:
	if Ajustes.leer("graficos") != 0 or Ajustes.va_justo:
		return
	var ahora := Time.get_ticks_msec()
	if Engine.get_frames_per_second() >= POCAS or _lento_desde == 0:
		_lento_desde = ahora
	elif ahora - _lento_desde > RATO:
		Ajustes.va_justo = true
		_pintar()


func _process(_delta: float) -> void:
	if partida:
		menu.vigilar(partida)
		_vigilar_ritmo()
