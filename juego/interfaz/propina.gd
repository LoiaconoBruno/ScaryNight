class_name Propina
extends RefCounted
## «Invítanos una pizza»: las donaciones. Sin enlace, el botón no existe.

## Aquí va la dirección de la página para donar (Ko-fi, Cafecito…). Tiene que empezar por https://
const ENLACE := ""

## Las pruebas ponen aquí uno de mentira para poder ver el botón.
static var enlace := ENLACE


static func hay() -> bool:
	return enlace.begins_with("https://")


## Pequeño y a un lado: invita, no insiste. Se abre en otra pestaña, sin cortar la partida.
static func boton() -> Button:
	var nodo := Estilo.boton("Invítanos una pizza")
	nodo.custom_minimum_size.y = 46
	nodo.add_theme_font_size_override("font_size", 18)
	for estado: String in ["normal", "hover", "pressed", "focus"]:
		(nodo.get_theme_stylebox(estado) as StyleBoxFlat).content_margin_left = 52
	var dibujo := Estilo.porcion(0.72)
	dibujo.position = Vector2(18, 10)
	nodo.add_child(dibujo)
	nodo.pressed.connect(func() -> void: OS.shell_open(enlace))
	return nodo
