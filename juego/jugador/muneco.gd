class_name Muneco
extends Node3D
## Una figura de plastilina con huesos. Se anima por código, sin animaciones
## grabadas: cada fotograma se decide el giro de cada hueso y se suaviza.
##
## Las figuras miran hacia +Z y su izquierda es +X. En reposo, los brazos de los
## jugadores cuelgan abiertos 35 grados; los monstruos están en su postura de siempre.

enum Pose {
	NINGUNA, ARRIBA, ABAJO, IZQUIERDA, DERECHA, VUELTA,
	ARMARIO, POLLO, ROBOT,
	GRITA, SUSURRA, CROAC,
	SALUDA, TAPA, RIE, TERROR, PATOSO, DIVA, YOGA, DESPISTE,
}

const SUAVE := 16.0
## Del cuello a la coronilla, sin contar moños, rulos ni antenas.
const CORONAS := {"beto": 0.51, "vane": 0.55, "pura": 0.44, "ramirez": 0.5}

# Postura → hueso → giro en grados. Los brazos cuentan desde el reposo abierto.
const POSES := {
	Pose.ARRIBA: {"brazoI": Vector3(0, 0, 118), "antebrazoI": Vector3(0, 0, 62), "brazoD": Vector3(0, 0, -118), "antebrazoD": Vector3(0, 0, -62), "cabeza": Vector3(-8, 0, 0)},
	Pose.ABAJO: {"cadera": Vector3(18, 0, 0), "torso": Vector3(16, 0, 0), "brazoI": Vector3(-38, 0, -28), "antebrazoI": Vector3(-30, 0, -20), "brazoD": Vector3(-38, 0, 28), "antebrazoD": Vector3(-30, 0, 20), "cabeza": Vector3(-26, 0, 0), "piernaI": Vector3(-62, 0, 16), "pantorrillaI": Vector3(78, 0, 0), "piernaD": Vector3(-62, 0, -16), "pantorrillaD": Vector3(78, 0, 0)},
	Pose.IZQUIERDA: {"cadera": Vector3(0, 0, -10), "torso": Vector3(0, 14, 16), "brazoI": Vector3(-10, 0, 62), "antebrazoI": Vector3(0, 0, 0), "brazoD": Vector3(-70, 0, 50), "antebrazoD": Vector3(-10, 0, 42), "cabeza": Vector3(0, 30, 8), "piernaD": Vector3(0, 0, -14)},
	Pose.DERECHA: {"cadera": Vector3(0, 0, 10), "torso": Vector3(0, -14, -16), "brazoD": Vector3(-10, 0, -62), "antebrazoD": Vector3(0, 0, 0), "brazoI": Vector3(-70, 0, -50), "antebrazoI": Vector3(-10, 0, -42), "cabeza": Vector3(0, -30, -8), "piernaI": Vector3(0, 0, 14)},
	Pose.VUELTA: {"brazoI": Vector3(0, 0, 80), "brazoD": Vector3(0, 0, -80), "piernaI": Vector3(-20, 0, 20), "pantorrillaI": Vector3(60, 0, 0), "cabeza": Vector3(-14, 0, 0)},
	Pose.ARMARIO: {"torso": Vector3(0, 0, 14), "cadera": Vector3(0, 0, 8), "brazoI": Vector3(0, 0, -34), "brazoD": Vector3(0, 0, 34), "cabeza": Vector3(0, 0, 14)},
	Pose.POLLO: {"torso": Vector3(24, 0, 0), "brazoI": Vector3(24, 0, 34), "antebrazoI": Vector3(-20, 0, -110), "brazoD": Vector3(24, 0, -34), "antebrazoD": Vector3(-20, 0, 110), "cabeza": Vector3(-30, 0, 0), "piernaI": Vector3(-24, 0, 10), "pantorrillaI": Vector3(40, 0, 0), "piernaD": Vector3(-24, 0, -10), "pantorrillaD": Vector3(40, 0, 0)},
	Pose.ROBOT: {"brazoI": Vector3(0, 0, 55), "antebrazoI": Vector3(0, 0, 90), "brazoD": Vector3(0, 0, -55), "antebrazoD": Vector3(0, 0, 90), "cabeza": Vector3(0, 45, 0)},
	Pose.GRITA: {"torso": Vector3(-14, 0, 0), "cabeza": Vector3(-24, 0, 0), "brazoI": Vector3(-20, 0, 72), "antebrazoI": Vector3(0, 0, 20), "brazoD": Vector3(-20, 0, -72), "antebrazoD": Vector3(0, 0, -20)},
	Pose.SUSURRA: {"torso": Vector3(20, 0, 0), "cabeza": Vector3(14, 0, 0), "brazoD": Vector3(-64, 0, 34), "antebrazoD": Vector3(-88, 0, 20), "brazoI": Vector3(-10, 0, -26), "piernaI": Vector3(-20, 0, 0), "pantorrillaI": Vector3(34, 0, 0), "piernaD": Vector3(-20, 0, 0), "pantorrillaD": Vector3(34, 0, 0)},
	Pose.CROAC: {"cadera": Vector3(20, 0, 0), "torso": Vector3(10, 0, 0), "cabeza": Vector3(-34, 0, 0), "brazoI": Vector3(-34, 0, 14), "antebrazoI": Vector3(-20, 0, 0), "brazoD": Vector3(-34, 0, -14), "antebrazoD": Vector3(-20, 0, 0), "piernaI": Vector3(-84, 0, 44), "pantorrillaI": Vector3(104, 0, 0), "piernaD": Vector3(-84, 0, -44), "pantorrillaD": Vector3(104, 0, 0)},
	Pose.SALUDA: {"brazoI": Vector3(0, 0, 105), "antebrazoI": Vector3(0, 0, 25), "cabeza": Vector3(0, 0, 8)},
	Pose.TAPA: {"torso": Vector3(18, 0, 0), "brazoI": Vector3(-96, 0, -14), "antebrazoI": Vector3(-70, 0, -30), "brazoD": Vector3(-96, 0, 14), "antebrazoD": Vector3(-70, 0, 30), "cabeza": Vector3(20, 0, 0)},
	Pose.RIE: {"torso": Vector3(-12, 0, 0), "cabeza": Vector3(-22, 0, 0), "brazoI": Vector3(-44, 0, -30), "antebrazoI": Vector3(-50, 0, -40), "brazoD": Vector3(-44, 0, 30), "antebrazoD": Vector3(-50, 0, 40)},
	Pose.TERROR: {"brazoI": Vector3(-20, 0, 120), "antebrazoI": Vector3(0, 0, 20), "brazoD": Vector3(-20, 0, -120), "antebrazoD": Vector3(0, 0, -20), "cabeza": Vector3(-10, 0, 0)},
	Pose.PATOSO: {"cadera": Vector3(0, 0, 24), "torso": Vector3(0, 0, -30), "brazoI": Vector3(0, 0, 70), "brazoD": Vector3(-60, 0, 0), "cabeza": Vector3(0, 0, -20)},
	Pose.DIVA: {"cadera": Vector3(0, 20, -14), "torso": Vector3(0, -30, 18), "brazoI": Vector3(0, 0, 130), "antebrazoI": Vector3(0, 0, 60), "brazoD": Vector3(0, 0, -20), "antebrazoD": Vector3(0, 0, 90), "cabeza": Vector3(-16, 30, 0)},
	Pose.YOGA: {"brazoI": Vector3(0, 0, 145), "brazoD": Vector3(0, 0, -145), "antebrazoI": Vector3(0, 0, 12), "antebrazoD": Vector3(0, 0, -12), "cabeza": Vector3(0, 0, 0), "torso": Vector3(0, 0, 10)},
	Pose.DESPISTE: {"cabeza": Vector3(-10, 60, 0), "torso": Vector3(0, 20, 0), "brazoI": Vector3(0, 0, -26), "brazoD": Vector3(0, 0, 26)},
}

## Se mueve por el suelo a esta velocidad, en metros por segundo (hacia su frente, +Z).
var velocidad := Vector3.ZERO
var agachado := false
var en_aire := false
var lleva_pizza := false
var lleva_linterna := false
var pose := Pose.NINGUNA:
	set(valor):
		if valor == Pose.VUELTA and pose != Pose.VUELTA:
			_vuelta = 1.0
		pose = valor

## Los monstruos flotan o respiran; los vivos, no tanto.
var flota := 0.0
var respira := 0.012
var escala := 1.0

var esqueleto: Skeleton3D
var alto := 1.8

var _huesos: Dictionary[String, int] = {}
var _giros: Dictionary[String, Quaternion] = {}
var _malla: Node3D
var _t := randf() * 10.0
var _paso := 0.0
var _baja := 0.0
var _vuelta := 0.0
var _hablando := 0.0
var _riendo := 0.0
var _temblor := 0.0
var _aplasta := 0.0
var _lanza := 0.0
var _compas := 0.0
var _sombrero: Node3D
var _anclaje: BoneAttachment3D
var _corona := 0.0


func cargar(nombre: String) -> void:
	if _malla:
		_malla.queue_free()
	_huesos.clear()
	_giros.clear()
	esqueleto = null
	_anclaje = null
	_sombrero = null
	if not Modelo.hay(nombre):
		return
	_malla = Modelo.traer(nombre)
	add_child(_malla)
	for nodo: Skeleton3D in _malla.find_children("*", "Skeleton3D", true, false):
		esqueleto = nodo
		for i in esqueleto.get_bone_count():
			_huesos[esqueleto.get_bone_name(i)] = i
	alto = 0.0
	for malla in Modelo.mallas(_malla):
		alto = maxf(alto, malla.get_aabb().end.y)
	var cuello := esqueleto.get_bone_global_rest(_huesos.cabeza).origin.y if _huesos.has("cabeza") else 0.0
	_corona = CORONAS.get(nombre, alto - cuello)


func hablar(segundos: float) -> void:
	_hablando = segundos


func reir(segundos: float) -> void:
	_riendo = segundos


func temblar(fuerza := 1.0) -> void:
	_temblor = fuerza


## Sube los brazos y los baja de golpe, como quien lanza algo sin tocarlo.
func gesto_lanzar(segundos := 1.0) -> void:
	_lanza = segundos


## Mueve los brazos de un lado a otro con la música.
func compas(pulso: int) -> void:
	_compas = 1.0 if pulso % 2 == 0 else -1.0


## Quita o devuelve los brazos (los pierde don Evaristo).
func poner_brazos(puestos: bool) -> void:
	for hueso: String in ["brazoI", "brazoD"]:
		if _huesos.has(hueso):
			esqueleto.set_bone_pose_scale(_huesos[hueso], Vector3.ONE * (1.0 if puestos else 0.001))


## Se aplasta y rebota, como plastilina.
func botar(cuanto := 0.25) -> void:
	_aplasta = cuanto


## Pone algo en la cabeza. Vacío: lo quita.
func ponerse(nombre: String, sube := 0.0, tam := 1.0) -> void:
	if is_instance_valid(_sombrero):
		_sombrero.queue_free()
	_sombrero = null
	if nombre == "":
		return
	_sombrero = Modelo.traer(nombre)
	_sombrero.scale = Vector3.ONE * tam
	en_la_cabeza().add_child(_sombrero)
	_sombrero.position.y = _corona + sube


## Punto más alto de la cabeza, con su inclinación.
func coronilla() -> Transform3D:
	var base := en_la_cabeza().global_transform.orthonormalized()
	return base.translated_local(Vector3.UP * _corona * escala)


## Nodo que sigue al hueso de la cabeza, que está en el cuello.
func en_la_cabeza() -> Node3D:
	if not esqueleto or not _huesos.has("cabeza"):
		return self
	if not _anclaje:
		_anclaje = BoneAttachment3D.new()
		_anclaje.bone_name = "cabeza"
		esqueleto.add_child(_anclaje)
	return _anclaje


func _process(delta: float) -> void:
	_t += delta
	_hablando = maxf(0.0, _hablando - delta)
	_riendo = maxf(0.0, _riendo - delta)
	_lanza = maxf(0.0, _lanza - delta)
	_temblor = move_toward(_temblor, 0.0, delta * 1.5)
	_aplasta = lerpf(_aplasta, 0.0, 1.0 - exp(-7.0 * delta))
	_vuelta = maxf(0.0, _vuelta - delta * 2.4)
	_baja = lerpf(_baja, _bajada(), 1.0 - exp(-SUAVE * delta))
	_colocar_cuerpo()
	if esqueleto:
		_colocar_huesos(delta)


func _bajada() -> float:
	match pose:
		Pose.ABAJO: return 0.24
		Pose.CROAC: return 0.42
		Pose.SUSURRA, Pose.POLLO: return 0.06
		Pose.TERROR: return 0.0
	return 0.42 if agachado else 0.0


func _colocar_cuerpo() -> void:
	if not _malla:
		return
	var rapidez := velocidad.length()
	var bote := absf(sin(_paso)) * minf(rapidez, 4.0) * 0.018
	var aire := sin(_t * 1.6) * flota
	var risa := absf(sin(_t * 21.0)) * 0.05 if _riendo > 0.0 else 0.0
	_malla.position = Vector3(0, (bote + aire + risa + sin(_vuelta * PI) * 0.35 - _baja) * escala, 0)
	if _temblor > 0.0:
		_malla.position += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.03 * _temblor
	_malla.rotation = Vector3(0, _vuelta * TAU, sin(_paso) * minf(rapidez, 4.0) * 0.012)
	var alza := 1.0 + sin(_t * 2.1) * respira - _aplasta + risa * 0.6
	_malla.scale = Vector3(1.0 / sqrt(maxf(alza, 0.3)), alza, 1.0 / sqrt(maxf(alza, 0.3))) * escala


func _colocar_huesos(delta: float) -> void:
	var meta: Dictionary[String, Vector3] = {}
	_paso += velocidad.length() * delta * 2.6
	_andar(meta)
	if agachado:
		_sumar(meta, {"cadera": Vector3(16, 0, 0), "torso": Vector3(14, 0, 0), "cabeza": Vector3(-24, 0, 0), "piernaI": Vector3(-84, 0, 14), "pantorrillaI": Vector3(104, 0, 0), "piernaD": Vector3(-84, 0, -14), "pantorrillaD": Vector3(104, 0, 0)})
	elif en_aire:
		_sumar(meta, {"brazoI": Vector3(0, 0, 60), "brazoD": Vector3(0, 0, -60), "piernaI": Vector3(-34, 0, 6), "pantorrillaI": Vector3(50, 0, 0), "piernaD": Vector3(10, 0, -6), "pantorrillaD": Vector3(34, 0, 0)})
	if POSES.has(pose):
		var elegida: Dictionary = POSES[pose]
		for hueso: String in elegida:
			meta[hueso] = elegida[hueso]
	if lleva_pizza:
		meta["brazoI"] = Vector3(-52, 0, -22)
		meta["antebrazoI"] = Vector3(-42, 0, -14)
		meta["brazoD"] = Vector3(-52, 0, 22)
		meta["antebrazoD"] = Vector3(-42, 0, 14)
	elif lleva_linterna and pose == Pose.NINGUNA:
		meta["brazoD"] = Vector3(-58, 0, 22)
		meta["antebrazoD"] = Vector3(-26, 0, 0)
	if _hablando > 0.0:
		_sumar(meta, {"cabeza": Vector3(sin(_t * 17.0) * 7.0, sin(_t * 5.0) * 6.0, sin(_t * 7.0) * 4.0)})
	if _riendo > 0.0:
		_sumar(meta, {"cabeza": Vector3(-14 + sin(_t * 21.0) * 9.0, 0, 0), "torso": Vector3(-6 + sin(_t * 21.0) * 4.0, 0, 0)})
	if _compas != 0.0:
		_sumar(meta, {"brazoD": Vector3(-16.0 * _compas, 0, 22.0 * _compas), "torso": Vector3(0, 0, 5.0 * _compas), "cabeza": Vector3(0, 0, -7.0 * _compas)})
	if _lanza > 0.0:
		var fuerza := 55.0 if _lanza > 0.18 else -70.0
		_sumar(meta, {"brazoI": Vector3(-fuerza, 0, fuerza * 0.4), "brazoD": Vector3(-fuerza, 0, -fuerza * 0.4), "torso": Vector3(-fuerza * 0.25, 0, 0)})
	if _huesos.has("muebles"):
		meta["muebles"] = Vector3(0, fmod(_t * 40.0, 360.0), 0)
	var ritmo := 1.0 - exp(-SUAVE * delta)
	for hueso in _huesos:
		var g: Vector3 = meta.get(hueso, Vector3.ZERO)
		var quiere := Quaternion.from_euler(Vector3(deg_to_rad(g.x), deg_to_rad(g.y), deg_to_rad(g.z)))
		var ahora: Quaternion = _giros.get(hueso, Quaternion.IDENTITY).slerp(quiere, ritmo)
		_giros[hueso] = ahora
		esqueleto.set_bone_pose_rotation(_huesos[hueso], ahora)


# Brazos caídos y piernas que se balancean con el paso.
func _andar(meta: Dictionary[String, Vector3]) -> void:
	if not _huesos.has("piernaI"):
		return
	var fuerza := clampf(velocidad.length() / 4.0, 0.0, 1.0)
	var sentido := -1.0 if velocidad.z < -0.1 else 1.0
	var v := sin(_paso) * fuerza * sentido
	meta["piernaI"] = Vector3(-34 * v, 0, 0)
	meta["piernaD"] = Vector3(34 * v, 0, 0)
	meta["pantorrillaI"] = Vector3(maxf(0.0, -cos(_paso)) * 46 * fuerza, 0, 0)
	meta["pantorrillaD"] = Vector3(maxf(0.0, cos(_paso)) * 46 * fuerza, 0, 0)
	meta["brazoI"] = Vector3(30 * v, 0, -24)
	meta["brazoD"] = Vector3(-30 * v, 0, 24)
	meta["antebrazoI"] = Vector3(-14 - 16 * fuerza, 0, 0)
	meta["antebrazoD"] = Vector3(-14 - 16 * fuerza, 0, 0)
	meta["torso"] = Vector3(5 * fuerza, -6 * v, 0)


func _sumar(meta: Dictionary[String, Vector3], mas: Dictionary) -> void:
	for hueso: String in mas:
		meta[hueso] = meta.get(hueso, Vector3.ZERO) + mas[hueso]
