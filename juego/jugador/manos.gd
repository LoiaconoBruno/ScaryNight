class_name Manos
extends Node3D
## Las manos que ve cada jugador en su propia pantalla, y lo que lleva en ellas.
## Cada cosa viene ya agarrada por su mano: suben y bajan juntas, y nunca se separan.
## Nada asoma hasta que la mano que lo va a coger se ha ido: en pantalla nunca hay más de dos.

## Por aquí se agarra la caja: el canto derecho. El izquierdo es su reflejo.
const CANTO := Vector3(0.296, 0.0, -0.06)
const ESPEJO := Basis(Vector3.LEFT, Vector3.UP, Vector3.BACK)
## Desde dónde sube lo que se saca, y cuántas veces por segundo lo haría.
const ABAJO := Vector3(0, -0.42, 0.1)
const PRISA := 7.0

var _izquierda: Node3D
var _derecha: Node3D
var _caja: Node3D
var _caja_derecha: Node3D
var _linterna: Node3D
var _tapa: Node3D
## Cuánto asoma cada cosa: 0, fuera de la pantalla; 1, en su sitio.
var _asoma: Dictionary[Node3D, float] = {}
var _lado := 0.0
## Cuánto sujeta la caja mi mano derecha: al apagar la linterna, vuelve a ella.
var _sujeta := 1.0
var _t := 0.0
var _gesto := 0.0


func preparar(personaje: Dictionary) -> void:
	_izquierda = _poner("mano", self)
	_derecha = _poner("mano", self)
	_caja = _poner("pizza_cerrada", self)
	_caja_derecha = _poner("mano_caja", _caja)
	_caja_derecha.position = CANTO
	_poner("mano_caja", _caja).transform = Transform3D(ESPEJO, CANTO * Vector3(-1, 1, 1))
	_linterna = _poner("linterna", self)
	_poner("mano_linterna", _linterna)
	_linterna.basis = Basis.looking_at(Vector3(-0.27, 0.2, -0.94), Vector3(-0.1, 1, 0))
	for cosa: Node3D in [_izquierda, _derecha, _caja, _linterna]:
		_asoma[cosa] = 0.0
		cosa.visible = false
	vestir(personaje)


## Las mangas y la piel de cada cual: de una visita o de un monstruo.
func vestir(colores: Dictionary) -> void:
	for malla in Modelo.mallas(self):
		for i in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(i) as BaseMaterial3D
			if original.resource_name == "todo":
				continue
			var material := malla.get_surface_override_material(i) as BaseMaterial3D
			if not material:
				material = original.duplicate()
				malla.set_surface_override_material(i, material)
			# La mano viene en blanco: aquí se le ponen la manga y la piel.
			material.albedo_color = colores.manga if original.resource_name.begins_with("r0.9") else colores.piel


func _poner(nombre: String, en: Node3D) -> Node3D:
	var nodo := Modelo.traer(nombre)
	for malla in Modelo.mallas(nodo):
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	en.add_child(nodo)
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
	_tapa = _poner(cosa, self)
	_tapa.scale = Vector3.ONE * tam * 0.55
	_tapa.position = Vector3(0, 0.17, -0.3)


func mover(delta: float, velocidad: Vector3, pizza: bool, linterna: bool) -> void:
	_t += delta * (1.2 + Vector2(velocidad.x, velocidad.z).length() * 2.0)
	_gesto = maxf(0.0, _gesto - delta * 3.5)
	var vaiven := Vector3(sin(_t * 1.6) * 0.008, absf(cos(_t * 1.6)) * 0.01, 0) + Vector3(0, 0.05, -0.12) * sin(_gesto * PI)
	if not pizza: # sale volando: aquí no baja, desaparece
		_asoma[_caja] = 0.0
	# Con la linterna en la derecha, la caja va en la izquierda.
	_lado = lerpf(_lado, 1.0 if linterna else 0.0, 1.0 - exp(-12.0 * delta)) if pizza else float(linterna)
	_caja.rotation_degrees = Vector3(9.0, 4.0 * _lado, _lado * (sin(_t * 1.3) * 1.5 - 3.0))
	_sujeta = move_toward(_sujeta, 1.0 if not linterna and _asoma[_linterna] <= 0.0 else 0.0, delta * PRISA)
	if not _caja.visible: # todavía no se ve: que salga ya con las manos que le tocan
		_sujeta = float(not linterna)
	_caja_derecha.visible = _sujeta > 0.0
	_caja_derecha.position = CANTO + Vector3(0.12, -0.3, 0.16) * (1.0 - smoothstep(0.0, 1.0, _sujeta))
	var izquierda_libre := _asoma[_izquierda] <= 0.0
	var derecha_libre := _asoma[_derecha] <= 0.0
	_sacar(_caja, pizza, izquierda_libre and (linterna or derecha_libre), Vector3(0, -0.43, -0.64).lerp(Vector3(-0.29, -0.42, -0.68), _lado) + vaiven, delta)
	_sacar(_linterna, linterna, derecha_libre and not (_caja.visible and _caja_derecha.visible), Vector3(0.235, -0.22, -0.45) + vaiven * Vector3(-1, 1, 1), delta)
	_sacar(_izquierda, not pizza, true, Vector3(-0.29, -0.35, -0.36) + vaiven, delta)
	_sacar(_derecha, not pizza and not linterna, _asoma[_linterna] <= 0.0, Vector3(0.29, -0.35, -0.36) + vaiven * Vector3(-1, 1, 1), delta)
	# Vacías, como quien anda de puntillas: el dorso hacia arriba y los dedos hacia delante.
	var suelta := _mano_hacia(Vector3(0.16, 0.42, -1), Vector3(0.25, -1, -0.4))
	_izquierda.basis = suelta
	_derecha.basis = ESPEJO * suelta


# Lo que se guarda baja siempre; lo que se saca espera a que haya sitio.
func _sacar(cosa: Node3D, dentro: bool, hay_sitio: bool, sitio: Vector3, delta: float) -> void:
	if not dentro or hay_sitio:
		_asoma[cosa] = move_toward(_asoma[cosa], 1.0 if dentro else 0.0, delta * PRISA)
	cosa.visible = _asoma[cosa] > 0.0
	cosa.position = sitio + ABAJO * (1.0 - smoothstep(0.0, 1.0, _asoma[cosa]))


## Cuántas manos se ven ahora mismo. Lo miran las pruebas.
func cuantas() -> int:
	var hay := int(_izquierda.visible) + int(_derecha.visible) + int(_linterna.visible)
	return hay + (1 + int(_caja_derecha.visible) if _caja.visible else 0)


## Una mano abierta con los dedos y la palma hacia donde se pida.
static func _mano_hacia(dedos: Vector3, palma: Vector3) -> Basis:
	var y := dedos.normalized()
	var x := y.cross(palma).normalized()
	return Basis(x, y, x.cross(y))
