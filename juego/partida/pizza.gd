class_name Pizza
extends Node3D
## La pizza. Solo hay una, siempre la lleva alguien y se enfría sin parar.

const GRAVEDAD := 11.0

var partida: Partida
## Número de quien la lleva. 0: nadie.
var lleva := 0
var grados := 71.0
## Hasta que alguien la agarra por primera vez, espera en su sitio.
var en_juego := false
## Mientras se baila hacen falta las manos: va en la cabeza.
var en_cabeza := false

var _vuela := false
var _velocidad := Vector3.ZERO
var _lanzo := 0
var _volando := 0.0
var _figura: Node3D
var _velas_de: ShaderMaterial


func _ready() -> void:
	_figura = Modelo.traer("pizza_cerrada")
	add_child(_figura)
	add_to_group("usables")
	process_priority = 10 # después de que cada cual mueva los brazos


func alumbrar(con: ShaderMaterial) -> void:
	if con and con != _velas_de:
		_velas_de = con
		Modelo.vestir(_figura, con)


func que_hace(_quien: Jugador) -> String:
	return "Agarrar la pizza" if visible and lleva == 0 and not _vuela else ""


func usar(quien: Jugador) -> void:
	quien.manos.gesto()
	_pedir.rpc_id(1, "coger", 0, Vector3.ZERO, Vector3.ZERO)


func dejar(quien: Jugador) -> void:
	_pedir.rpc_id(1, "volar", 0, _salida(quien), quien.frente() * 1.2)


func lanzar(quien: Jugador) -> void:
	quien.manos.gesto()
	partida.apuntar_mio("lanzamientos")
	_pedir.rpc_id(1, "volar", 0, _salida(quien), quien.frente() * 8.5 + Vector3.UP * 2.6)


func pasar(a_quien: int) -> void:
	_pedir.rpc_id(1, "pasar", a_quien, Vector3.ZERO, Vector3.ZERO)


func quitar(_a_quien: int) -> void:
	_pedir.rpc_id(1, "coger", 0, Vector3.ZERO, Vector3.ZERO)


func _salida(quien: Jugador) -> Vector3:
	return quien.ojos() + quien.frente() * 0.5 - Vector3.UP * 0.25


# ---------- Jugador 1: decide qué pasa con ella ----------

@rpc("any_peer", "call_local", "reliable")
func _pedir(accion: String, a_quien: int, donde: Vector3, empuje: Vector3) -> void:
	if not partida.manda() or not visible:
		return
	var quien := multiplayer.get_remote_sender_id()
	match accion:
		"coger":
			if lleva == quien or _vuela:
				return
			if lleva != 0:
				partida.apuntar(quien, "robos")
			dar(quien)
		"pasar":
			if lleva == quien and partida.jugador(a_quien):
				partida.apuntar(quien, "pases")
				dar(a_quien)
		"volar":
			if lleva == quien and donde.is_finite() and empuje.is_finite():
				partida.apuntar(quien, "abandonos")
				_volar.rpc(donde, empuje.limit_length(12.0), quien, grados - 1.0)


## La pone en manos de alguien, o en el suelo si es 0.
func dar(a_quien: int, donde := Vector3.ZERO) -> void:
	_poner.rpc(a_quien, donde, grados, true)


## Aparece por primera vez, en una mesa.
func aparecer(donde: Vector3) -> void:
	_poner.rpc(0, donde, grados, false)


func contar_a(quien: int) -> void:
	_poner.rpc_id(quien, lleva, global_position, grados, en_juego)


# ---------- Todos ----------

@rpc("authority", "call_local", "reliable")
func _poner(a_quien: int, donde: Vector3, calor: float, jugando: bool) -> void:
	if a_quien != 0 and a_quien != lleva:
		Sonido.en(partida.jugador(a_quien), "coger")
	visible = true
	lleva = a_quien
	grados = calor
	en_juego = jugando
	_vuela = false
	if a_quien == 0:
		global_position = donde
		rotation = Vector3(0, rotation.y, 0)


@rpc("authority", "call_local", "reliable")
func _volar(donde: Vector3, empuje: Vector3, quien: int, calor: float) -> void:
	lleva = 0
	grados = calor
	_vuela = true
	_volando = 0.0
	_lanzo = quien
	_velocidad = empuje
	global_position = donde
	Sonido.en(self, "lanzar")


func _physics_process(delta: float) -> void:
	if not visible or not en_juego:
		return
	# En las manos aguanta; en el suelo se hiela.
	grados = lerpf(grados, 3.0, delta * (0.0011 if lleva else 0.0035))
	if _vuela:
		_avanzar(delta)


func _process(_delta: float) -> void:
	if not visible or not en_juego or _vuela:
		return
	var dueno := partida.jugador(lleva) if lleva else null
	if dueno:
		global_transform = dueno.figura.coronilla().scaled_local(Vector3.ONE * 0.8) if en_cabeza else dueno.figura.sitio_pizza()
	_figura.visible = not dueno or not dueno.es_mio or dueno.figura.visible


func _avanzar(delta: float) -> void:
	_figura.visible = true
	_volando += delta
	_velocidad.y -= GRAVEDAD * delta
	global_position += _velocidad * delta
	rotation.y += delta * 9.0
	var limites := partida.limites()
	for eje: int in [0, 2]:
		if global_position[eje] < limites.position[eje] + 0.4 or global_position[eje] > limites.end[eje] - 0.4:
			global_position[eje] = clampf(global_position[eje], limites.position[eje] + 0.4, limites.end[eje] - 0.4)
			_velocidad[eje] *= -0.45
	if global_position.y < 0.05:
		global_position.y = 0.05
		_velocidad = Vector3(_velocidad.x * 0.4, -_velocidad.y * 0.3, _velocidad.z * 0.4)
		if _velocidad.length() < 1.2:
			_vuela = false
			Sonido.en(self, "cae_pizza")
			if partida.manda():
				dar(0, global_position)
			return
	if partida.manda() and _volando > 0.2:
		for alguien in partida.jugadores():
			var hasta := alguien.global_position + Vector3.UP - global_position
			if (alguien.id != _lanzo or _volando > 0.9) and Vector2(hasta.x, hasta.z).length() < 0.85 and absf(hasta.y) < 1.1:
				partida.apuntar(alguien.id, "atrapadas")
				dar(alguien.id)
				return
