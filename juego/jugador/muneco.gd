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

## Cómo se cierra una mano.
enum Agarre { SUELTA, ABIERTA, PUNO, GARRA, ASA, LINTERNA, CAJA, BANDEJA }

const SUAVE := 16.0
## Lo que mide la mano de cada uno, respecto a la que se modela en el taller.
const MANOS := {"beto": 1.05, "vane": 1.05, "pura": 0.98, "ramirez": 1.18}
## Dónde lleva la caja: su centro, delante, y con la otra mano ocupada, a un lado como los camareros.
const CAJAS := {
	"beto": [Vector3(0, 1.0, 0.47), Vector3(0.3, 1.13, 0.27)],
	"vane": [Vector3(0, 0.98, 0.53), Vector3(0.33, 1.13, 0.27)],
	"pura": [Vector3(0, 0.7, 0.5), Vector3(0.34, 0.83, 0.24)],
	"ramirez": [Vector3(0, 0.93, 0.6), Vector3(0.42, 1.07, 0.25)],
}
## La linterna va cruzada en la palma, y los dedos se doblan alrededor de ella. En medidas de la mano del taller.
const CRUZADA := 0.62
const EN_LA_PALMA := Vector3(-0.004, 0.062, 0.056)
## Grados que se doblan el nudillo, la mitad de los dedos y el pulgar, hacia la palma y hacia los dedos.
const DEDOS := {
	Agarre.SUELTA: [30.0, 40.0, 26.0, 20.0],
	Agarre.ABIERTA: [0.0, 0.0, 0.0, 0.0],
	Agarre.PUNO: [80.0, 95.0, 58.0, 44.0],
	Agarre.GARRA: [12.0, 62.0, 24.0, -8.0],
	Agarre.ASA: [62.0, 74.0, 44.0, 36.0],
	Agarre.LINTERNA: [60.0, 46.0, 26.0, -16.0],
	Agarre.CAJA: [7.0, 4.0, 84.0, 6.0],
	Agarre.BANDEJA: [7.0, 4.0, 14.0, 0.0],
}
## Quien tiene garras no descansa las manos como los demás.
const GARRAS := ["colmillo"]
## Las manos que pide cada postura. Las demás, abiertas.
const MANO_DE := {
	Pose.NINGUNA: Agarre.SUELTA, Pose.POLLO: Agarre.PUNO, Pose.SUSURRA: Agarre.SUELTA, Pose.RIE: Agarre.SUELTA, Pose.ARMARIO: Agarre.SUELTA,
	Pose.DESPISTE: Agarre.SUELTA, Pose.DIVA: Agarre.SUELTA, Pose.VUELTA: Agarre.SUELTA,
}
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
## Hacia arriba o hacia abajo, en radianes: mueve la cabeza y la linterna.
var mirada := 0.0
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

var _nombre := ""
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
var _linterna: Linterna
var _corona := 0.0
## Huesos de las manos, por lado: van aparte porque casi siempre están quietos.
var _dedos: Dictionary[String, Dictionary] = {}
## Cuánto manda lo que se agarra sobre la postura del brazo, por lado, y qué se agarra.
var _tira: Dictionary[String, float] = {"I": 0.0, "D": 0.0}
var _coge: Dictionary[String, int] = {"I": Agarre.SUELTA, "D": Agarre.SUELTA}
## 0, la caja delante con las dos manos; 1, a un lado con una.
var _camarero := 0.0
var _bolso := Vector2.ZERO
var _bolso_va := Vector2.ZERO
var _resbala := 0.45
## Una caja que lleva siempre consigo, para las escenas en las que no hay partida.
var caja: Node3D


func cargar(nombre: String) -> void:
	if _malla:
		_malla.queue_free()
	_huesos.clear()
	_giros.clear()
	esqueleto = null
	_anclaje = null
	_sombrero = null
	_linterna = null
	_dedos.clear()
	_nombre = nombre
	if not Modelo.hay(nombre):
		return
	_malla = Modelo.traer(nombre)
	add_child(_malla)
	for nodo: Skeleton3D in _malla.find_children("*", "Skeleton3D", true, false):
		esqueleto = nodo
		for i in esqueleto.get_bone_count():
			_huesos[esqueleto.get_bone_name(i)] = i
	_preparar_manos()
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
		if _dedos:
			_agarrar(delta)
			_colocar_linterna()
		if _huesos.has("bolso"):
			_colgar_bolso(delta)
	if caja:
		caja.global_transform = sitio_pizza()


# ---------- Las manos ----------

# De cada mano: sus huesos y hacia dónde caen en reposo los dedos y la palma.
func _preparar_manos() -> void:
	for l: String in ["I", "D"]:
		if not _huesos.has("mano" + l):
			continue
		var s := 1.0 if l == "I" else -1.0
		var y := Vector3(s * 0.5736, -0.8192, 0)
		var x := y.cross(Vector3(-s * 0.35, 0, 1)).normalized()
		var suya := {"s": s, "base": Basis(x, y, x.cross(y)), "ahora": Vector4.ZERO}
		for hueso: String in ["brazo", "antebrazo", "mano", "dedos", "puntas", "pulgar"]:
			suya[hueso] = _huesos[hueso + l]
		for hueso: String in ["mano", "dedos", "puntas", "pulgar"]:
			_huesos.erase(hueso + l)
		_dedos[l] = suya


func _agarrar(delta: float) -> void:
	_camarero = move_toward(_camarero, 1.0 if lleva_linterna else 0.0, delta * 5.0)
	var cuerpo := _erguido()
	for l: String in _dedos:
		var suya := _dedos[l]
		var derecha := l == "D"
		var coge := -1
		if derecha and lleva_linterna:
			coge = Agarre.LINTERNA
		elif lleva_pizza:
			coge = Agarre.CAJA if derecha or _camarero < 0.5 else Agarre.BANDEJA
		if coge >= 0:
			_coge[l] = coge
		# Bailando con la linterna, el brazo va por libre y ella lo sigue.
		var manda := coge >= 0 and (coge != Agarre.LINTERNA or pose == Pose.NINGUNA)
		_tira[l] = move_toward(_tira[l], 1.0 if manda else 0.0, delta * 6.0)
		var giro := Quaternion.IDENTITY
		# El brazo que la postura no usa descansa como siempre.
		var descansa: bool = pose == Pose.NINGUNA or not (POSES.get(pose, {}) as Dictionary).has("brazo" + l)
		if _tira[l] > 0.0:
			var sitio := _donde_agarra(suya, _coge[l])
			if suya.has("sitio"): # al cambiar de una cosa a otra, la mano no da un salto
				sitio = (suya.sitio as Transform3D).interpolate_with(sitio, 1.0 - exp(-20.0 * delta))
			suya.sitio = sitio
			_alcanzar(suya, cuerpo * sitio, smoothstep(0.0, 1.0, _tira[l]))
		else:
			suya.erase("sitio")
			if descansa: # caído, con la palma hacia el muslo
				giro = Quaternion(suya.base.y, deg_to_rad(suya.s * 58.0))
			esqueleto.set_bone_pose_rotation(suya.mano, esqueleto.get_bone_pose_rotation(suya.mano).slerp(giro, 1.0 - exp(-SUAVE * delta)))
		var como: int = coge if coge >= 0 else Agarre.SUELTA if descansa else MANO_DE.get(pose, Agarre.ABIERTA)
		if como == Agarre.SUELTA:
			if _nombre in GARRAS:
				como = Agarre.GARRA
			elif not derecha and _huesos.has("bolso"):
				como = Agarre.ASA
		_cerrar(suya, DEDOS[como], CRUZADA if como == Agarre.LINTERNA else 0.0, delta)


## Dobla los dedos poco a poco. Cuando ya están como se pide, no hay nada que hacer.
func _cerrar(suya: Dictionary, como: Array, cruce: float, delta: float) -> void:
	var quiere := Vector4(como[0], como[1], como[2], como[3])
	var ahora: Vector4 = suya.ahora
	if ahora.is_equal_approx(quiere):
		return
	var cuanto := 1.0 if ahora.distance_to(quiere) < 0.5 else 1.0 - exp(-14.0 * delta)
	ahora = ahora.lerp(quiere, cuanto)
	suya.ahora = ahora
	suya.cruce = lerpf(suya.get("cruce", 0.0), cruce, cuanto)
	var base: Basis = suya.base
	var eje: Vector3 = base.x.rotated(base.z, -suya.s * suya.cruce)
	esqueleto.set_bone_pose_rotation(suya.dedos, Quaternion(eje, deg_to_rad(ahora.x)))
	esqueleto.set_bone_pose_rotation(suya.puntas, Quaternion(eje, deg_to_rad(ahora.y)))
	esqueleto.set_bone_pose_rotation(suya.pulgar, Quaternion(base.y, deg_to_rad(suya.s * ahora.z)) * Quaternion(base.z, deg_to_rad(-suya.s * ahora.w)))


# El sitio de la figura desde el que se mide lo que se lleva: acompaña a los hombros, pero no se tuerce con ellos.
func _erguido() -> Transform3D:
	var pecho: int = _huesos.torso
	var alza := Vector3.UP * 0.3
	return Transform3D(Basis.IDENTITY, esqueleto.get_bone_global_pose(pecho) * alza - esqueleto.get_bone_global_rest(pecho).origin - alza)


# Dónde queda la muñeca, y con qué giro, para agarrar cada cosa.
func _donde_agarra(suya: Dictionary, coge: int) -> Transform3D:
	var s: float = suya.s
	var tam: float = MANOS.get(_nombre, 1.0)
	if coge == Agarre.LINTERNA:
		var hombro := esqueleto.get_bone_global_rest(suya.brazo).origin
		var largo := esqueleto.get_bone_rest(suya.antebrazo).origin.length() + esqueleto.get_bone_rest(suya.mano).origin.length()
		var hacia := Vector3.BACK.rotated(Vector3.LEFT, mirada)
		var palma := Vector3(-s * 0.94, 0.34, 0)
		palma = (palma - hacia * palma.dot(hacia)).normalized()
		var traves := palma.cross(hacia) * -s
		var y := traves * cos(CRUZADA) + hacia * sin(CRUZADA)
		var mano := Basis(y.cross(palma), y, palma)
		var centro := hombro + Vector3(0, -0.05 - 0.4 * largo, 0) + Vector3(-s * 0.02, 0.1, 0.72 * largo).rotated(Vector3.LEFT, mirada * 0.7)
		return Transform3D(mano, centro - mano * (EN_LA_PALMA * tam))
	var caja := _sitio_caja()
	if coge == Agarre.BANDEJA:
		var plana := _palma_arriba(Vector3(0.45, 0, 1))
		return Transform3D(plana, caja.origin - plana * (Vector3(0, 0.07, 0.036) * tam))
	var debajo := _palma_arriba(Vector3(-s * 0.62, 0.06, 0.78))
	return Transform3D(debajo, caja * Vector3(s * 0.302, 0, -0.1) - debajo * (Vector3(0, 0.066, 0.037) * tam))


static func _palma_arriba(dedos: Vector3) -> Basis:
	var y := dedos.normalized()
	var x := y.cross(Vector3.UP).normalized()
	return Basis(x, y, x.cross(y))


func _sitio_caja() -> Transform3D:
	var sitios: Array = CAJAS.get(_nombre, CAJAS.beto)
	var cuanto := smoothstep(0.0, 1.0, _camarero)
	return Transform3D(Basis.IDENTITY, (sitios[0] as Vector3).lerp(sitios[1], cuanto) + Vector3.UP * sin(cuanto * PI) * 0.06)


## Dónde está la caja de la pizza mientras la lleva, en el mundo.
func sitio_pizza() -> Transform3D:
	if not esqueleto or not _huesos.has("torso"):
		return global_transform.translated_local(Vector3(0, 1, 0.5)).orthonormalized()
	return (esqueleto.global_transform * _erguido() * _sitio_caja()).orthonormalized()


# Dobla el brazo para que la muñeca llegue a su sitio, con el codo hacia abajo y hacia fuera.
func _alcanzar(suya: Dictionary, muneca: Transform3D, cuanto: float) -> void:
	var pecho := esqueleto.get_bone_global_pose(_huesos.torso)
	var hombro := pecho * esqueleto.get_bone_rest(suya.brazo).origin
	var uno := esqueleto.get_bone_rest(suya.antebrazo).origin
	var dos := esqueleto.get_bone_rest(suya.mano).origin
	var a := uno.length()
	var b := dos.length()
	var hasta := muneca.origin - hombro
	var lejos := clampf(hasta.length(), absf(a - b) + 0.03, a + b - 0.004)
	var hacia := hasta.normalized()
	var fuera := Vector3(suya.s * 0.55, -1, -0.25)
	fuera = (fuera - hacia * fuera.dot(hacia)).normalized()
	var parte := (a * a + lejos * lejos - b * b) / (2.0 * a * lejos)
	var codo := hombro + hacia * a * parte + fuera * a * sqrt(maxf(0.0, 1.0 - parte * parte))
	var fin := hombro + hacia * lejos
	var q_pecho := pecho.basis.get_rotation_quaternion()
	var q_brazo := Quaternion((q_pecho * uno).normalized(), (codo - hombro).normalized()) * q_pecho
	var eje := (fin - codo).normalized()
	var q_ante := Quaternion((q_brazo * dos).normalized(), eje) * q_brazo
	var q_mano := (muneca.basis * (suya.base as Basis).transposed()).get_rotation_quaternion()
	# El antebrazo acompaña medio giro de la mano: así la muñeca no se retuerce.
	var tuerce := (q_mano * q_ante.inverse()).normalized()
	var vuelta := 2.0 * atan2(Vector3(tuerce.x, tuerce.y, tuerce.z).dot(eje), tuerce.w)
	q_ante = Quaternion(eje, wrapf(vuelta, -PI, PI) * 0.6) * q_ante
	for tramo: Array in [[suya.brazo, q_pecho, q_brazo], [suya.antebrazo, q_brazo, q_ante], [suya.mano, q_ante, q_mano]]:
		var suyo: Quaternion = (tramo[1] as Quaternion).inverse() * (tramo[2] as Quaternion)
		esqueleto.set_bone_pose_rotation(tramo[0], esqueleto.get_bone_pose_rotation(tramo[0]).slerp(suyo.normalized(), cuanto))


# Encajada en el puño derecho: apunta adonde se mira porque lo hace la mano.
func _colocar_linterna() -> void:
	if not lleva_linterna or not _dedos.has("D"):
		if _linterna:
			_linterna.visible = false
		return
	if not _linterna:
		var mano := BoneAttachment3D.new()
		mano.bone_name = "manoD"
		esqueleto.add_child(mano)
		_linterna = Linterna.new()
		mano.add_child(_linterna)
		var base: Basis = _dedos.D.base
		var hacia := (base.x * cos(CRUZADA) + base.y * sin(CRUZADA)).normalized()
		_linterna.transform = Transform3D(Basis.looking_at(hacia, base.x * sin(CRUZADA) - base.y * cos(CRUZADA)), base * (EN_LA_PALMA * float(MANOS.get(_nombre, 1.0))))
	_linterna.visible = true


# El bolso de doña Pura cuelga del antebrazo, se balancea al andar y resbala hacia el lado que quede más bajo.
func _colgar_bolso(delta: float) -> void:
	var tiron := Vector2(velocidad.z, -velocidad.x) * 0.12
	_bolso_va += (-(_bolso - tiron) * 60.0 - _bolso_va * 6.0) * delta
	_bolso += _bolso_va * delta
	var brazo := esqueleto.get_bone_global_pose(_dedos.I.antebrazo).basis.get_rotation_quaternion()
	var largo := esqueleto.get_bone_rest(_dedos.I.mano).origin
	_resbala = lerpf(_resbala, remap((brazo * largo).normalized().y, -1.0, 1.0, 1.25, 0.1), 1.0 - exp(-7.0 * delta))
	esqueleto.set_bone_pose_position(_huesos.bolso, largo * _resbala)
	esqueleto.set_bone_pose_rotation(_huesos.bolso, brazo.inverse() * Quaternion.from_euler(Vector3(_bolso.x, 0, _bolso.y)))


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
	if pose == Pose.NINGUNA and absf(mirada) > 0.02:
		_sumar(meta, {"cabeza": Vector3(-rad_to_deg(mirada) * 0.55, 0, 0)})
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
		if hueso == "bolso":
			continue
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
	if _huesos.has("bolso"): # el codo doblado, para que no se le caiga
		meta["brazoI"] = Vector3(8 + 8 * v, 0, -20)
		meta["antebrazoI"] = Vector3(-92, 0, -24)
		meta["brazoD"].z = 6 # y el otro, por fuera de la rebeca
	meta["torso"] = Vector3(5 * fuerza, -6 * v, 0)


func _sumar(meta: Dictionary[String, Vector3], mas: Dictionary) -> void:
	for hueso: String in mas:
		meta[hueso] = meta.get(hueso, Vector3.ZERO) + mas[hueso]
