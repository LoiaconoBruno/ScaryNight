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

static var _letras: Dictionary[float, FontVariation] = {}


## Letra más o menos gorda, siempre a partir de la que trae Godot.
static func letra(gordo := 0.0) -> FontVariation:
	if not _letras.has(gordo):
		var variante := FontVariation.new()
		variante.base_font = ThemeDB.fallback_font
		variante.variation_embolden = gordo
		if gordo > 0.8:
			variante.spacing_glyph = 1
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
	var foco := fondo(Color.TRANSPARENT, 12, 22, HUESO)
	foco.set_expand_margin_all(3)
	nodo.add_theme_stylebox_override("focus", foco)
	nodo.pressed.connect(func() -> void: Sonido.efecto("boton", -8.0))
	return nodo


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
