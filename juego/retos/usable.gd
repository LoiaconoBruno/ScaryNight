class_name Usable
extends Node3D
## Un punto de la sala que responde a la tecla E.

## que(jugador) -> String: lo que se lee en pantalla. Vacío: no se puede usar.
var que: Callable
## hacer(jugador): lo que pasa al pulsar.
var hacer: Callable


func _ready() -> void:
	add_to_group("usables")


func que_hace(jugador: Jugador) -> String:
	return que.call(jugador)


func usar(jugador: Jugador) -> void:
	jugador.manos.gesto()
	hacer.call(jugador)
