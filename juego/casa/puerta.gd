class_name Puerta
extends Node3D
## Puerta entre dos salas. Gira sobre su lado izquierdo.

var abierta := false
var _hoja: Node3D
var _choque: StaticBody3D
var _giro: Tween


func _ready() -> void:
	add_child(Modelo.traer("marco"))
	_hoja = Node3D.new()
	_hoja.position = Vector3(-Casa.PUERTA.x * 0.5, 0, 0)
	add_child(_hoja)
	var figura := Modelo.traer("puerta")
	figura.position.x = Casa.PUERTA.x * 0.5
	_hoja.add_child(figura)
	_choque = Casa.choque(self, Vector3(0, Casa.PUERTA.y * 0.5, 0), Vector3(Casa.PUERTA.x, Casa.PUERTA.y, 0.25))


func abrir() -> void:
	if abierta:
		return
	abierta = true
	_choque.process_mode = Node.PROCESS_MODE_DISABLED
	Sonido.en(self, "puerta_abre")
	_girar(100.0, 1.5, Tween.TRANS_BACK)


func cerrar(de_golpe := true) -> void:
	if not abierta:
		return
	abierta = false
	_choque.process_mode = Node.PROCESS_MODE_INHERIT
	_girar(0.0, 0.22 if de_golpe else 1.2, Tween.TRANS_QUAD)
	if de_golpe:
		Sonido.efecto("portazo")


## Sin animación, para quien llega a mitad de partida.
func poner(como_abierta: bool) -> void:
	abierta = como_abierta
	_choque.process_mode = Node.PROCESS_MODE_DISABLED if abierta else Node.PROCESS_MODE_INHERIT
	_hoja.rotation_degrees.y = 100.0 if abierta else 0.0


## Alguien golpea o empuja desde el otro lado.
func temblar() -> void:
	var paso := create_tween()
	for i in 6:
		paso.tween_property(self, "position:x", randf_range(-0.03, 0.03), 0.05)
	paso.tween_property(self, "position:x", 0.0, 0.05)


func _girar(grados: float, segundos: float, tipo: Tween.TransitionType) -> void:
	if _giro:
		_giro.kill()
	_giro = create_tween()
	_giro.tween_property(_hoja, "rotation_degrees:y", grados, segundos).set_trans(tipo).set_ease(Tween.EASE_OUT)
