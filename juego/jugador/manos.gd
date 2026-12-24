class_name Manos
extends Node3D
## Las manos que ve cada jugador en su propia pantalla, y lo que lleva en ellas.

const ABAJO := Vector3(0, -0.42, 0)

var _izquierda: Node3D
var _derecha: Node3D
var _caja: Node3D
var _linterna: Node3D
var _tapa: Node3D
var _t := 0.0
var _gesto := 0.0


func preparar(personaje: Dictionary) -> void:
	_izquierda = _mano(personaje, 1.0)
	_derecha = _mano(personaje, -1.0)
	_caja = _poner("pizza_cerrada")
	_linterna = _poner("linterna")
	_caja.visible = false
	_linterna.visible = false


func _mano(personaje: Dictionary, lado: float) -> Node3D:
	var nodo := _poner("mano")
	nodo.scale = Vector3(lado, 1, 1)
	for malla in Modelo.mallas(nodo):
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(i) as BaseMaterial3D
			var material := original.duplicate() as BaseMaterial3D
			# La figura viene en blanco: la manga y la piel las pone cada personaje.
			material.albedo_color = personaje.manga if material.resource_name.begins_with("r0.9") else personaje.piel
			malla.set_surface_override_material(i, material)
	return nodo


func _poner(nombre: String) -> Node3D:
	var nodo := Modelo.traer(nombre)
	for malla in Modelo.mallas(nodo):
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)
	return nodo


## Un pequeño empujón hacia delante al agarrar o usar algo.
func gesto() -> void:
	_gesto = 1.0


## Lo que se queda en la cabeza asoma por arriba de la pantalla.
func tapar_vista(cosa: String, tam: float) -> void:
	if is_instance_valid(_tapa):
		_tapa.queue_free()
	_tapa = null
	if cosa == "":
		return
	_tapa = _poner(cosa)
	_tapa.scale = Vector3.ONE * tam * 0.55
	_tapa.position = Vector3(0, 0.17, -0.3)


func mover(delta: float, velocidad: Vector3, jugador: Jugador) -> void:
	_t += delta * (1.2 + Vector2(velocidad.x, velocidad.z).length() * 2.0)
	_gesto = maxf(0.0, _gesto - delta * 3.5)
	var pizza := jugador.lleva_pizza()
	var linterna := jugador.linterna and not pizza
	_caja.visible = pizza
	_linterna.visible = linterna
	var vaiven := Vector3(sin(_t * 1.6) * 0.008, absf(cos(_t * 1.6)) * 0.01, 0)
	var empuje := Vector3(0, 0.05, -0.12) * sin(_gesto * PI)
	var izquierda := Vector3(-0.3, -0.27, -0.42) + ABAJO * 0.35
	var derecha := Vector3(0.3, -0.27, -0.42) + ABAJO * 0.35
	var inclina_i := Vector3(-70, 12, 8)
	var inclina_d := Vector3(-70, -12, -8)
	if pizza:
		izquierda = Vector3(-0.35, -0.47, -0.5)
		derecha = Vector3(0.35, -0.47, -0.5)
		inclina_i = Vector3(-52, 0, -30)
		inclina_d = Vector3(-52, 0, 30)
		_caja.position = _caja.position.lerp(Vector3(0, -0.45, -0.62) + vaiven, 1.0 - exp(-14.0 * delta))
		_caja.rotation_degrees.x = 9.0
	else:
		_caja.position = Vector3(0, -0.7, -0.4)
	if linterna:
		derecha = Vector3(0.24, -0.26, -0.4)
		inclina_d = Vector3(-88, 0, -6)
		_linterna.position = derecha + vaiven + Vector3(-0.012, 0.03, -0.11)
	var ritmo := 1.0 - exp(-14.0 * delta)
	_izquierda.position = _izquierda.position.lerp(izquierda + vaiven + empuje, ritmo)
	_derecha.position = _derecha.position.lerp(derecha + vaiven + empuje, ritmo)
	_izquierda.rotation_degrees = inclina_i
	_derecha.rotation_degrees = inclina_d
