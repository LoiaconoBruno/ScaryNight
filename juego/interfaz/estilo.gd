class_name Estilo
## Colores y letras de todo lo que se ve en pantalla.

const NOCHE := Color("1e1029")
const BERENJENA := Color("351d4b")
const VIOLETA := Color("65468c")
const ECTO := Color("b7d3b6")
const PIZZA := Color("ffc145")
const HUESO := Color("f7eefc")
const SUAVE := Color("d6c4e6")
const ROJO := Color("ff6a5c")

## La letra de la casa, modelada como los personajes: sale de arte/taller/letra.mjs.
const PLASTILINA: FontFile = preload("res://juego/interfaz/letra.ttf")

static var _letras: Dictionary[float, FontVariation] = {}
static var _dibujos: Dictionary[String, ImageTexture] = {}


## A partir de 0,5 es la de la casa, para títulos, botones y carteles. Por debajo, la que
## trae Godot, que cansa menos en las frases largas.
static func letra(gordo := 0.0) -> FontVariation:
	if gordo >= 0.5:
		gordo = 1.0
	if not _letras.has(gordo):
		var variante := FontVariation.new()
		variante.base_font = PLASTILINA if gordo >= 0.5 else ThemeDB.fallback_font
		if gordo >= 0.5:
			variante.fallbacks = [ThemeDB.fallback_font] # los nombres pueden llevar letras que la nuestra no tiene
		else:
			variante.variation_embolden = gordo
		_letras[gordo] = variante
	return _letras[gordo]


static func texto(frase: String, tam := 20, tono := HUESO, gordo := 0.2, borde := 0) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = frase
	etiqueta.add_theme_font_override("font", letra(gordo))
	etiqueta.add_theme_font_size_override("font_size", tam)
	etiqueta.add_theme_color_override("font_color", tono)
	if borde > 0:
		etiqueta.add_theme_color_override("font_outline_color", NOCHE)
		etiqueta.add_theme_constant_override("outline_size", borde)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiqueta


static func fondo(tono: Color, radio := 12, margen := 14, filo := Color.TRANSPARENT) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = tono
	caja.set_corner_radius_all(radio)
	caja.content_margin_left = margen
	caja.content_margin_right = margen
	caja.content_margin_top = margen * 0.6
	caja.content_margin_bottom = margen * 0.6
	if filo.a > 0.0:
		caja.border_color = filo
		caja.set_border_width_all(2)
	return caja


static func panel(tono := Color(NOCHE, 0.82), radio := 12, margen := 16) -> PanelContainer:
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", fondo(tono, radio, margen))
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return caja


static func boton(frase: String, principal := false) -> Button:
	var nodo := Button.new()
	nodo.text = frase
	nodo.custom_minimum_size = Vector2(0, 52)
	nodo.add_theme_font_override("font", letra(0.6))
	nodo.add_theme_font_size_override("font_size", 21)
	var base := PIZZA if principal else BERENJENA
	var tinta := NOCHE if principal else HUESO
	for estado: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		nodo.add_theme_color_override(estado, tinta)
	nodo.add_theme_color_override("font_disabled_color", Color(tinta, 0.45))
	nodo.add_theme_stylebox_override("normal", fondo(base, 10, 22))
	nodo.add_theme_stylebox_override("hover", fondo(base.lightened(0.14), 10, 22))
	nodo.add_theme_stylebox_override("pressed", fondo(base.darkened(0.14), 10, 22))
	nodo.add_theme_stylebox_override("disabled", fondo(Color(base, 0.45), 10, 22))
	nodo.add_theme_stylebox_override("focus", _foco())
	nodo.pressed.connect(func() -> void: Sonido.efecto("boton", -8.0))
	return nodo


## Una bolita, sola o en su carril: para las barras y los interruptores.
static func bolita(ancho: int, alto: int, donde: float, tono: Color, carril := Color.TRANSPARENT) -> ImageTexture:
	var clave := "%d %d %.1f %s %s" % [ancho, alto, donde, tono.to_html(), carril.to_html()]
	if not _dibujos.has(clave):
		# Al doble de tamaño, para que en pantallas grandes no se vea borrosa.
		var imagen := Image.create_empty(ancho * 2, alto * 2, false, Image.FORMAT_RGBA8)
		var radio := float(alto)
		for x in ancho * 2:
			for y in alto * 2:
				var punto := Vector2(x + 0.5, y + 0.5)
				var fuera := punto.distance_to(Vector2(clampf(punto.x, radio, ancho * 2 - radio), radio)) - radio
				var bola := punto.distance_to(Vector2(lerpf(radio, ancho * 2 - radio, donde), radio)) - radio + (7.0 if carril.a > 0.0 else 1.0)
				var color := Color(carril, carril.a * clampf(0.5 - fuera, 0.0, 1.0))
				imagen.set_pixel(x, y, color.blend(Color(tono, clampf(0.5 - bola, 0.0, 1.0))))
		_dibujos[clave] = ImageTexture.create_from_image(imagen)
		_dibujos[clave].set_size_override(Vector2i(ancho, alto))
	return _dibujos[clave]


static func vestir_barra(barra: Slider) -> void:
	var carril := fondo(VIOLETA.darkened(0.25), 5, 0)
	carril.content_margin_top = 5
	carril.content_margin_bottom = 5
	var lleno := carril.duplicate() as StyleBoxFlat
	lleno.bg_color = PIZZA
	barra.add_theme_stylebox_override("slider", carril)
	for estado: String in ["grabber_area", "grabber_area_highlight"]:
		barra.add_theme_stylebox_override(estado, lleno)
	for estado: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		barra.add_theme_icon_override(estado, bolita(24, 24, 0.5, HUESO))
	barra.add_theme_stylebox_override("focus", _foco())


static func vestir_interruptor(casilla: CheckButton) -> void:
	casilla.add_theme_icon_override("checked", bolita(50, 28, 1.0, NOCHE, PIZZA))
	casilla.add_theme_icon_override("unchecked", bolita(50, 28, 0.0, SUAVE, VIOLETA.darkened(0.25)))
	casilla.add_theme_stylebox_override("focus", _foco())


static func _foco() -> StyleBoxFlat:
	var foco := fondo(Color.TRANSPARENT, 12, 22, HUESO)
	foco.set_expand_margin_all(3)
	return foco


## Una tecla dibujada, para los avisos.
static func tecla(frase: String, tam := 18) -> PanelContainer:
	var caja := PanelContainer.new()
	var estilo := fondo(HUESO, 6, 9)
	estilo.border_color = SUAVE.darkened(0.25)
	estilo.border_width_bottom = 4
	estilo.content_margin_top = 1
	estilo.content_margin_bottom = 3
	caja.add_theme_stylebox_override("panel", estilo)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var etiqueta := texto(frase, tam, NOCHE, 0.7)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(etiqueta)
	caja.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return caja


## Una porción de pizza dibujada, de 36 por 46.
static func porcion(tam := 1.0) -> Control:
	var masa := Polygon2D.new()
	masa.polygon = PackedVector2Array([Vector2(0, 6), Vector2(17, 0), Vector2(34, 6), Vector2(17, 44)])
	masa.color = PIZZA
	masa.scale = Vector2.ONE * tam
	for donde: Vector2 in [Vector2(12, 13), Vector2(22, 12), Vector2(17, 25)]:
		var rodaja := Polygon2D.new()
		rodaja.color = Color("e5402f")
		var bordes := PackedVector2Array()
		for i in 10:
			bordes.append(donde + Vector2.from_angle(TAU * i / 10.0) * 3.6)
		rodaja.polygon = bordes
		masa.add_child(rodaja)
	var sitio := Control.new()
	sitio.custom_minimum_size = Vector2(36, 46) * tam
	sitio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sitio.add_child(masa)
	return sitio
