class_name Notas
extends Control
## Una tira de notas que corren hacia una marca. Con ella se canta, se baila y se
## hace el concurso final. Quien la usa le va diciendo qué hora es en la canción.

signal juzgada(nota: Dictionary, bien: bool)

## Con mi menú abierto, las teclas son para el menú y no para la canción.
static var sordas := false

## Tecla → acciones que valen, color y lo que se dibuja: ángulo de flecha o letrero.
const TECLAS := {
	"arriba": [["flecha_arriba"], Color("ffc145"), 0.0],
	"abajo": [["flecha_abajo"], Color("8fd3ff"), 180.0],
	"izquierda": [["flecha_izquierda"], Color("ff93ab"), -90.0],
	"derecha": [["flecha_derecha"], Color("b8f06a"), 90.0],
	"vuelta": [["saltar"], Color("c79bff"), "ESPACIO"],
	"salta": [["saltar"], Color("ff9d3c"), "SALTA"],
	"agacha": [["agacharse"], Color("8fd3ff"), "AGÁCHATE"],
	"grita": [["flecha_arriba"], Color("ff7a5c"), 0.0],
	"susurra": [["flecha_abajo"], Color("a9c4ff"), 180.0],
	"sapo": [["flecha_izquierda", "flecha_derecha"], Color("8dd06a"), "SAPO"],
}
const ANCHO := 780.0
const ALTO := 96.0
const MARCA := 120.0

var tiempo := 0.0
## Píxeles por segundo.
var velocidad := 250.0
var margen := 0.19
## Aquí se puede cantar con el micrófono. Las teclas siguen valiendo.
var micro := false
var _notas: Array[Dictionary] = []
var _destello := 0.0
var _destello_color := Color.WHITE


func _init() -> void:
	custom_minimum_size = Vector2(ANCHO, ALTO)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


## Añade una nota en el segundo t. Con duración, hay que mantener la tecla.
func poner(t: float, tecla: String, dura := 0.0, oculta := false, tarde := 0.0) -> void:
	_notas.append({"t": t, "k": tecla, "d": dura, "oculta": oculta, "tarde": tarde, "bien": 0.0, "hecha": false, "acierto": false})


func vaciar() -> void:
	_notas.clear()


## De 0 a 1: cuánto se ha acertado entre dos momentos.
func resumen(desde: float, hasta: float) -> float:
	var total := 0
	var bien := 0
	for nota in _notas:
		if nota.t >= desde - 0.01 and nota.t < hasta:
			total += 1
			bien += int(nota.acierto)
	return float(bien) / total if total else 1.0


## La nota que toca ahora mismo, o ninguna.
func actual() -> Dictionary:
	for nota in _notas:
		if not nota.hecha and tiempo >= nota.t - margen:
			return nota
	return {}


func pendientes() -> Array[Dictionary]:
	return _notas.filter(func(n: Dictionary) -> bool: return not n.hecha)


## Alguien ha tocado una tecla.
func tocar(tecla: String) -> void:
	var mejor := _mas_cercana(tiempo)
	if not mejor.is_empty():
		_juzgar(mejor, mejor.k == tecla or TECLAS[mejor.k][0] == TECLAS[tecla][0])


func _mas_cercana(cuando: float) -> Dictionary:
	var mejor := {}
	for nota in _notas:
		if nota.hecha or nota.d > 0.0:
			continue
		var falta: float = cuando - nota.t
		if falta > -margen and falta < margen + nota.tarde and (mejor.is_empty() or absf(falta) < absf(cuando - mejor.t)):
			mejor = nota
	return mejor


# Un «croac» por el micrófono solo cuenta si toca hacer de sapo. Un ruido no estropea el baile.
func _oir_croac() -> void:
	var hace := Micro.golpe()
	if hace < 0.0:
		return
	var nota := _mas_cercana(tiempo - hace)
	if nota.get("k") == "sapo":
		_juzgar(nota, true)


func _juzgar(nota: Dictionary, bien: bool) -> void:
	nota.hecha = true
	nota.acierto = bien
	_destello = 1.0
	_destello_color = Estilo.ECTO if bien else Estilo.ROJO
	juzgada.emit(nota, bien)


func sujeta(tecla: String) -> bool:
	if micro and (Micro.grita() if tecla == "grita" else Micro.susurra()):
		return true
	return not sordas and TECLAS[tecla][0].any(func(a: String) -> bool: return Input.is_action_pressed(a))


func _process(delta: float) -> void:
	_destello = maxf(0.0, _destello - delta * 4.0)
	for tecla: String in ["arriba", "abajo", "izquierda", "derecha", "vuelta", "agacha"]:
		if not sordas and Input.is_action_just_pressed(TECLAS[tecla][0][0]):
			tocar("sapo" if tecla in ["izquierda", "derecha"] and actual().get("k") == "sapo" else tecla)
	if micro:
		_oir_croac()
	for nota in _notas:
		if nota.hecha:
			continue
		if nota.d <= 0.0:
			if tiempo > nota.t + margen + nota.tarde:
				_juzgar(nota, false)
		elif tiempo >= nota.t:
			if tiempo < nota.t + nota.d:
				nota.bien += delta if sujeta(nota.k) else 0.0
			else:
				_juzgar(nota, nota.bien > nota.d * 0.55)
	queue_redraw()


func _draw() -> void:
	var medio := ALTO * 0.5
	draw_style_box(Estilo.fondo(Color(Estilo.NOCHE, 0.84), 18, 0), Rect2(0, 0, ANCHO, ALTO))
	draw_circle(Vector2(MARCA, medio), 37.0, Color(_destello_color, _destello * 0.5))
	draw_arc(Vector2(MARCA, medio), 34.0, 0, TAU, 40, Estilo.HUESO, 4.0, true)
	if micro and Micro.listo(): # el círculo se llena con la voz: así se ve que oye
		draw_circle(Vector2(MARCA, medio), 6.0 + 26.0 * Micro.fuerza(), Color(Estilo.HUESO, 0.4))
	for nota in _notas:
		var x: float = MARCA + (nota.t - tiempo) * velocidad
		var largo: float = nota.d * velocidad
		if x > ANCHO + 60.0 or x + largo < -60.0 or (nota.hecha and nota.d <= 0.0 and nota.acierto):
			continue
		var tono: Color = Estilo.VIOLETA if nota.oculta else TECLAS[nota.k][1]
		if nota.hecha and not nota.acierto:
			tono = Color(0.45, 0.4, 0.5, 0.5)
		if largo > 0.0:
			draw_style_box(Estilo.fondo(Color(tono, 0.45), 24, 0), Rect2(x - 24, medio - 24, largo + 48, 48))
			var hecho := clampf(nota.bien / nota.d, 0.0, 1.0) * largo
			if hecho > 1.0:
				draw_style_box(Estilo.fondo(tono, 24, 0), Rect2(x - 24, medio - 24, hecho + 48, 48))
		_dibujar_tecla(Vector2(maxf(x, MARCA) if largo > 0.0 and x + largo > MARCA else x, medio), nota, tono)


func _dibujar_tecla(centro: Vector2, nota: Dictionary, tono: Color) -> void:
	var que: Variant = TECLAS[nota.k][2]
	var letra := Estilo.letra(1.0)
	if nota.oculta:
		draw_circle(centro, 27.0, tono)
		draw_string(letra, centro + Vector2(-20, 13), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, 38, Estilo.HUESO)
	elif que is String:
		var ancho: float = 34.0 + que.length() * 10.5
		draw_style_box(Estilo.fondo(tono, 13, 0), Rect2(centro.x - 27, centro.y - 25, ancho, 50))
		draw_string(letra, Vector2(centro.x - 27, centro.y + 7), que, HORIZONTAL_ALIGNMENT_CENTER, ancho, 19, Estilo.NOCHE)
	else:
		draw_circle(centro, 27.0, tono)
		draw_set_transform(centro, deg_to_rad(que))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -18), Vector2(16, 0), Vector2(6, 0), Vector2(6, 16), Vector2(-6, 16), Vector2(-6, 0), Vector2(-16, 0)]), Estilo.NOCHE)
		draw_set_transform(Vector2.ZERO)
