class_name Marcador
extends CanvasLayer
## Todo lo que cada jugador ve por encima de la casa: el Carcajómetro, el reloj,
## la pizza, lo que dicen los monstruos y los avisos.

const QUIENES := {
	"abelardo": ["Tío Abelardo", Color("ffc145")],
	"trasto": ["Trasto", Color("8fe3ff")],
	"mama": ["La madre de Trasto", Color("ff93ab")],
	"remedios": ["Remedios", Color("b8f06a")],
	"evaristo": ["Don Evaristo", Color("9fd4ff")],
	"colmillo": ["Conde Colmillo", Color("ff8a9b")],
	"paquito": ["Paquito", Color("c79bff")],
	"condesa": ["La Condesa", Color("e8d6ff")],
	"telefono": ["Teléfono", Color("f7eefc")],
	"beto": ["Beto", Color("ff7a5c")],
	"vane": ["Vane", Color("ffc145")],
	"pura": ["Doña Pura", Color("ff93ab")],
	"ramirez": ["Ramírez", Color("ff9d3c")],
	"sapo": ["Un sapo", Color("b8f06a")],
}

## Altura de la tira de notas y del letrero que lleva encima. Debajo caben los subtítulos.
const TIRA := -112.0
const SOBRE_TIRA := -214.0

## Sitio donde cada reto pone lo suyo.
var capa := Control.new()

var _raiz := Control.new()
## Todo lo que se lee. El velo y los párpados van aparte.
var _letreros := Control.new()
var _barra: ProgressBar
var _risa: VBoxContainer
var _de_quien: Label
var _hora: Label
var _frio: HBoxContainer
var _grados: Label
var _lleva: Label
var _aviso: HBoxContainer
var _aviso_texto: Label
var _voz: PanelContainer
var _voz_quien: Label
var _voz_texto: Label
var _voz_pasa: HBoxContainer
var _grito: Label
var _cuenta: Label
var _nota: Label
var _titulo: Label
var _punto: Panel
var _premios: BoxContainer
var _parpados: Array[ColorRect] = []
var _velo := ColorRect.new()
var _raton: PanelContainer
var _hasta_voz := 0.0
## Cómo se llama quien lleva a cada personaje, para cuando hable.
var _apodos: Dictionary[String, String] = {}
var _meta_risa := 0.0


func _ready() -> void:
	layer = 5
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	for i in 2:
		var parpado := ColorRect.new()
		parpado.color = Color("120819")
		parpado.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parpado.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		_raiz.add_child(parpado)
		_parpados.append(parpado)
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_velo.color = Color(0, 0, 0, 0)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_velo)
	_letreros.set_anchors_preset(Control.PRESET_FULL_RECT)
	_letreros.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_letreros)
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letreros.add_child(capa)
	_hacer_risa()
	_hacer_esquinas()
	_hacer_avisos()
	_hacer_voz()
	parpadear(0.0)


func _hacer_risa() -> void:
	_risa = VBoxContainer.new()
	_risa.add_theme_constant_override("separation", 4)
	_risa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colocar(_risa, 0.5, 0.0, 0, 18)
	_de_quien = Estilo.texto("", 18, Estilo.HUESO, 0.5, 6)
	_de_quien.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_risa.add_child(_de_quien)
	_barra = ProgressBar.new()
	_barra.custom_minimum_size = Vector2(400, 24)
	_barra.show_percentage = false
	_barra.step = 0.01
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vacio := Estilo.fondo(Color(Estilo.NOCHE, 0.85), 12, 0, Estilo.HUESO)
	_barra.add_theme_stylebox_override("background", vacio)
	var lleno := Estilo.fondo(Estilo.PIZZA, 9, 0)
	lleno.set_expand_margin_all(-4)
	_barra.add_theme_stylebox_override("fill", lleno)
	_risa.add_child(_barra)
	_risa.visible = false


func _hacer_esquinas() -> void:
	_hora = Estilo.texto("", 34, Estilo.HUESO, 0.9, 8)
	_colocar(_hora, 1.0, 0.0, -24, 14)
	_frio = HBoxContainer.new()
	_frio.add_theme_constant_override("separation", 10)
	_frio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frio.add_child(Estilo.porcion())
	var letras := VBoxContainer.new()
	letras.add_theme_constant_override("separation", -4)
	letras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grados = Estilo.texto("", 22, Estilo.PIZZA, 0.7, 6)
	_lleva = Estilo.texto("", 16, Estilo.HUESO, 0.2, 5)
	letras.add_child(_grados)
	letras.add_child(_lleva)
	_frio.add_child(letras)
	_colocar(_frio, 0.0, 0.0, 24, 18)
	_frio.visible = false


func _hacer_avisos() -> void:
	_punto = Panel.new()
	_punto.add_theme_stylebox_override("panel", Estilo.fondo(Color(Estilo.HUESO, 0.75), 4, 0))
	_punto.custom_minimum_size = Vector2(6, 6)
	_punto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colocar(_punto, 0.5, 0.5, 0, 0)
	_aviso = HBoxContainer.new()
	_aviso.add_theme_constant_override("separation", 10)
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.add_child(Estilo.tecla("E"))
	_aviso_texto = Estilo.texto("", 21, Estilo.HUESO, 0.5, 7)
	_aviso.add_child(_aviso_texto)
	_colocar(_aviso, 0.5, 0.5, 0, 74)
	_aviso.visible = false
	_grito = Estilo.texto("", 64, Estilo.PIZZA, 1.3, 16)
	_grito.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_colocar(_grito, 0.5, 0.3, 0, 0)
	_grito.modulate.a = 0.0
	_titulo = Estilo.texto("", 46, Estilo.HUESO, 1.2, 14)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_colocar(_titulo, 0.5, 0.22, 0, 0)
	_titulo.modulate.a = 0.0
	_cuenta = Estilo.texto("", 22, Estilo.PIZZA, 0.6, 7)
	_cuenta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_colocar(_cuenta, 0.5, 0.0, 0, 84)
	_nota = Estilo.texto("", 24, Estilo.HUESO, 0.5, 8)
	_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_colocar(_nota, 0.5, 0.5, 0, 120)
	_premios = BoxContainer.new()
	_premios.add_theme_constant_override("separation", 10)
	_premios.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colocar(_premios, 0.5, 0.4, 0, 0)
	_raton = Estilo.panel(Color(Estilo.PIZZA, 0.95), 10, 18)
	_raton.add_child(Estilo.texto("Haz clic para mirar con el ratón", 19, Estilo.NOCHE, 0.6))
	_colocar(_raton, 0.5, 0.5, 0, 175)
	_raton.visible = false


func _hacer_voz() -> void:
	_voz = Estilo.panel(Color(Estilo.NOCHE, 0.86), 14, 24)
	var letras := VBoxContainer.new()
	letras.add_theme_constant_override("separation", 0)
	letras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voz_quien = Estilo.texto("", 18, Estilo.PIZZA, 0.8)
	_voz_texto = Estilo.texto("", 24, Estilo.HUESO, 0.3)
	_voz_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_voz_texto.custom_minimum_size.x = 740
	var arriba := HBoxContainer.new()
	arriba.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voz_quien.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arriba.add_child(_voz_quien)
	_voz_pasa = HBoxContainer.new()
	_voz_pasa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voz_pasa.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	_voz_pasa.add_child(Estilo.tecla("Intro", 13))
	_voz_pasa.add_child(Estilo.texto("Siguiente", 15, Estilo.SUAVE, 0.2))
	arriba.add_child(_voz_pasa)
	letras.add_child(arriba)
	letras.add_child(_voz_texto)
	_voz.add_child(letras)
	_colocar(_voz, 0.5, 1.0, 0, -12)
	_voz.visible = false


# Ancla un control en un punto de la pantalla y lo deja crecer desde ahí.
func _colocar(nodo: Control, x: float, y: float, mas_x: float, mas_y: float) -> void:
	colocar(_letreros, nodo, x, y, mas_x, mas_y)


static func colocar(padre: Control, nodo: Control, x: float, y: float, mas_x := 0.0, mas_y := 0.0) -> void:
	nodo.anchor_left = x
	nodo.anchor_right = x
	nodo.anchor_top = y
	nodo.anchor_bottom = y
	nodo.offset_left = mas_x
	nodo.offset_right = mas_x
	nodo.offset_top = mas_y
	nodo.offset_bottom = mas_y
	nodo.grow_horizontal = Control.GROW_DIRECTION_BOTH if is_equal_approx(x, 0.5) else (Control.GROW_DIRECTION_END if x < 0.5 else Control.GROW_DIRECTION_BEGIN)
	nodo.grow_vertical = Control.GROW_DIRECTION_BEGIN if y > 0.75 else (Control.GROW_DIRECTION_BOTH if y > 0.15 else Control.GROW_DIRECTION_END)
	padre.add_child(nodo)


## Con el menú abierto, lo del juego no se lee por debajo.
func apartar(si: bool) -> void:
	_letreros.visible = not si


## Nada por delante de la imagen: ni letreros, ni fundidos, ni párpados.
func despejar_para_la_foto(si: bool) -> void:
	_raiz.visible = not si


func _process(delta: float) -> void:
	_barra.value = lerpf(_barra.value, _meta_risa, 1.0 - exp(-5.0 * delta))
	_hasta_voz -= delta
	if _voz.visible and _hasta_voz <= 0.0:
		_voz.visible = false


func poner_sala(nombre: String, hora: String) -> void:
	_hora.text = hora
	if nombre == "":
		return
	_titulo.text = nombre
	var paso := Relevo.paso(self, _titulo)
	paso.tween_property(_titulo, "modulate:a", 1.0, 0.5)
	paso.tween_interval(2.4)
	paso.tween_property(_titulo, "modulate:a", 0.0, 0.8)


func poner_risa(valor: float, nombre: String) -> void:
	_risa.visible = nombre != ""
	_de_quien.text = nombre
	if valor < _meta_risa:
		_barra.value = valor
	_meta_risa = valor


func poner_pizza(grados: float, lleva: String) -> void:
	_frio.visible = grados > -90.0
	if not _frio.visible:
		return
	var estado := "Recién hecha"
	for corte: Array in [[56.0, "Caliente"], [42.0, "Templada"], [28.0, "Tibia"], [14.0, "Fría"], [6.0, "Helada"]]:
		if grados < corte[0]:
			estado = corte[1]
	_grados.text = "%s, %d°" % [estado, roundi(grados)]
	_grados.add_theme_color_override("font_color", Estilo.PIZZA.lerp(Color("8fe3ff"), clampf(1.0 - grados / 60.0, 0.0, 1.0)))
	_lleva.text = lleva


func poner_aviso(frase: String) -> void:
	_aviso.visible = frase != ""
	_aviso_texto.text = frase


func poner_cuenta(frase: String) -> void:
	_cuenta.text = frase


## Una línea corta que solo ve este jugador.
func poner_nota(frase: String, segundos := 2.6) -> void:
	_nota.text = frase
	_nota.modulate.a = 1.0
	var paso := Relevo.paso(self, _nota)
	paso.tween_interval(segundos)
	paso.tween_property(_nota, "modulate:a", 0.0, 0.4)


func poner_punto(visto: bool) -> void:
	_punto.visible = visto


func pedir_raton(falta: bool) -> void:
	_raton.visible = falta


func llamar(personaje: String, nombre: String) -> void:
	_apodos[personaje] = nombre


## Con «se_pasa», enseña la tecla con la que se salta a la frase siguiente.
func decir(quien: String, frase: String, segundos: float, se_pasa := false) -> void:
	var datos: Array = QUIENES.get(quien, ["", Estilo.HUESO])
	_voz_quien.text = _apodos.get(quien, datos[0])
	_voz_quien.add_theme_color_override("font_color", datos[1])
	_voz_quien.visible = datos[0] != ""
	_voz_pasa.visible = se_pasa
	_voz_texto.text = frase
	_voz.reset_size()
	_voz.visible = true
	_hasta_voz = segundos


## Palabra enorme en medio de la pantalla.
func gritar(frase: String, tono := Estilo.PIZZA, segundos := 1.0) -> void:
	_grito.text = frase
	_grito.add_theme_color_override("font_color", tono)
	_grito.reset_size()
	_grito.pivot_offset = _grito.size * 0.5
	_grito.scale = Vector2.ONE * 0.4
	_grito.modulate.a = 1.0
	# Con un nombre largo se encoge lo justo para caber.
	var cabe := minf(1.0, (_raiz.size.x - 60.0) / maxf(_grito.size.x, 1.0))
	var paso := Relevo.paso(self, _grito)
	paso.tween_property(_grito, "scale", Vector2.ONE * cabe, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.tween_interval(segundos)
	paso.tween_property(_grito, "modulate:a", 0.0, 0.25)


## Quita de golpe lo que estuviera diciendo, para que no pise lo que viene.
func callar() -> void:
	gritar("", Estilo.PIZZA, 0.0)
	poner_nota("", 0.0)
	poner_aviso("")


## Títulos que reparte Abelardo: [título, nombre, color].
func premiar(lista: Array, segundos := 5.0, abajo := false) -> void:
	_premios.vertical = not abajo
	_premios.anchor_top = 0.94 if abajo else 0.4
	_premios.anchor_bottom = _premios.anchor_top
	_premios.grow_vertical = Control.GROW_DIRECTION_BEGIN if abajo else Control.GROW_DIRECTION_BOTH
	for viejo in _premios.get_children():
		viejo.queue_free()
	for premio: Array in lista:
		var fila := Estilo.panel(Color(Estilo.PIZZA, 0.96), 8, 26)
		var letras := VBoxContainer.new()
		letras.add_theme_constant_override("separation", -4)
		var titulo := Estilo.texto(premio[0], 26, Estilo.NOCHE, 0.9)
		var nombre := Estilo.texto(premio[1], 20, Color("7a2438"), 0.7)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letras.add_child(titulo)
		letras.add_child(nombre)
		fila.add_child(letras)
		_premios.add_child(fila)
	_premios.modulate.a = 0.0
	var paso := Relevo.paso(self, _premios)
	paso.tween_property(_premios, "modulate:a", 1.0, 0.3)
	paso.tween_interval(segundos)
	paso.tween_property(_premios, "modulate:a", 0.0, 0.5)


## Párpados: 0 abiertos, 1 cerrados.
func parpadear(cierre: float) -> void:
	var alto := get_viewport().get_visible_rect().size.y * 0.52 * clampf(cierre, 0.0, 1.0)
	_parpados[0].offset_bottom = alto
	_parpados[1].offset_top = -alto


## Tiñe la pantalla y la aclara poco a poco.
func fundir(tono: Color, segundos: float) -> void:
	_velo.color = tono
	Relevo.paso(self, _velo).tween_property(_velo, "color:a", 0.0, segundos)


func oscurecer(cuanto: float, segundos: float) -> void:
	_velo.color = Color(0.04, 0.01, 0.07, _velo.color.a)
	Relevo.paso(self, _velo).tween_property(_velo, "color:a", cuanto, segundos)


## La pantalla como al principio, se dejara como se dejara.
func despejar() -> void:
	limpiar_capa()
	callar()
	poner_risa(0.0, "")
	poner_cuenta("")
	parpadear(0.0)
	oscurecer(0.0, 0.5)
	_voz.visible = false
	Relevo.paso(self, _titulo).tween_property(_titulo, "modulate:a", 0.0, 0.2)
	guardar_premios()


func guardar_premios() -> void:
	Relevo.paso(self, _premios).tween_property(_premios, "modulate:a", 0.0, 0.2)


func limpiar_capa() -> void:
	for nodo in capa.get_children():
		nodo.queue_free()
