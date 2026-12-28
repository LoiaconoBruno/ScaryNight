class_name Jugador
extends CharacterBody3D
## Un jugador. En su propio ordenador se mueve con el teclado y se ve en primera
## persona; en los demás es un muñeco que sigue lo que llega por la red.

enum Mando { LIBRE, QUIETO, NADA }

const PERSONAJES: Array[Dictionary] = [
	{"id": "beto", "nombre": "Beto", "color": Color("ff7a5c"), "manga": Color("e5402f"), "piel": Color("eba97c")},
	{"id": "vane", "nombre": "Vane", "color": Color("ffc145"), "manga": Color("f2b21f"), "piel": Color("a5673f")},
	{"id": "pura", "nombre": "Doña Pura", "color": Color("ff93ab"), "manga": Color("ee7f98"), "piel": Color("eab391")},
	{"id": "ramirez", "nombre": "Ramírez", "color": Color("ff9d3c"), "manga": Color("f2ead8"), "piel": Color("dc9a6c")},
]

const VELOCIDAD := 4.2
const VELOCIDAD_AGACHADO := 1.9
const SALTO := 5.0
const GRAVEDAD := 14.0
const OJOS := 1.55
const OJOS_AGACHADO := 0.82
const ENVIOS := 0.05
const ALCANCE := 2.6
const ANGULO := 74.0
## Lo que se dejan de sitio unos a otros, en metros.
const CORTESIA := 0.86
const LARGO_NOMBRE := 16

## Los monstruos sin piernas no pisan: flotan.
const FLOTAN := {"trasto": 0.06, "paquito": 0.05, "condesa": 0.06, "murcielago_vuela": 0.08}

const AGACHADO := 1
const EN_AIRE := 2
const LINTERNA := 4

var id := 1
var puesto := 0
var es_mio := false
var partida: Partida
## Cómo ha elegido llamarse. Vacío: como su personaje.
var apodo := ""

var control := Mando.LIBRE
## Hacia dónde mira, en radianes. El cuerpo solo gira de lado a lado.
var giro := 0.0
var mirada := 0.0
var agachado := false
var linterna := false
## Solo en mi ordenador: lo que pasaría al pulsar E.
var aviso := ""

## Lo que le hacen en «Uno es el malo».
var es_malo := false
## Cuánto más deprisa o más despacio anda de lo normal.
var ritmo := 1.0
## A qué altura tiene los ojos de pie.
var vista := OJOS
## Es un sapo: no anda, salta.
var a_saltos := false
## Es un perchero: ni se mueve ni lo mueven.
var clavado := false
## El modelo que lleva puesto cuando no es el suyo.
var convertido := ""

var figura: Muneco
var camara: Camera3D
var manos: Manos

var _nombre: Label3D
## La luz de mi linterna, pegada a mis ojos. La de los demás la lleva su figura.
var _luz: SpotLight3D
## La pintura con las velas que le dan ahora.
var _velas_de: ShaderMaterial
var _choque: CollisionShape3D
var _capsula := CapsuleShape3D.new()
var _aturdido := 0.0
var _temblor := 0.0
var _altura := OJOS
var _andado := 0.0
var _en_suelo := true
var _desde_envio := 0.0
var _enviado := [Vector3.INF, 0.0, 0.0, 0]
var _destino := Vector3.ZERO
var _destino_giro := 0.0
var _destino_mirada := 0.0
var _bits := 0
var _velocidad_vista := Vector3.ZERO
var _quitar_sombrero := 0.0
## Segundos hasta que se quite el cartel que llevo encima: el siguiente espera.
var _cartel_dura := 0.0
var _objetivo: Node3D
var _camara_fija := false


func _ready() -> void:
	es_mio = id == multiplayer.get_unique_id()
	set_multiplayer_authority(id)
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 0.2

	_capsula.radius = 0.32
	_capsula.height = 1.7
	_choque = CollisionShape3D.new()
	_choque.shape = _capsula
	_choque.position.y = 0.85
	_choque.disabled = not es_mio
	add_child(_choque)

	figura = Muneco.new()
	figura.rotation.y = PI
	add_child(figura)
	figura.cargar(personaje().id)

	_nombre = Label3D.new()
	_nombre.text = nombre()
	_nombre.modulate = personaje().color
	_nombre.outline_modulate = Color("1e1029")
	_nombre.outline_size = 14
	_nombre.font = Estilo.letra(0.6)
	_nombre.font_size = 48
	_nombre.pixel_size = 0.0035
	_nombre.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_nombre.position.y = figura.alto + 0.22
	_nombre.visible = not es_mio
	_nombre.visibility_range_begin = 1.9 # de cerca taparía la cámara
	add_child(_nombre)
	if not es_mio:
		add_to_group("usables")

	if es_mio:
		figura.visible = false
		camara = Camera3D.new()
		camara.fov = ANGULO
		camara.near = 0.05
		camara.far = 90.0
		camara.position.y = OJOS
		add_child(camara)
		camara.make_current()
		manos = Manos.new()
		manos.preparar(personaje())
		camara.add_child(manos)
		_luz = Linterna.foco()
		_luz.visible = false
		camara.add_child(_luz)
	_destino = position


func personaje() -> Dictionary:
	return PERSONAJES[puesto]


func nombre() -> String:
	return apodo if apodo != "" else str(personaje().nombre)


func llamarse(como: String) -> void:
	apodo = como
	_nombre.text = nombre()


## Un nombre tal como lo pintará el juego: sin letras raras ni espacios de más.
static func nombre_limpio(texto: String) -> String:
	return " ".join(letras_validas(texto).split(" ", false)).left(LARGO_NOMBRE).strip_edges()


## Quita lo que nuestra letra no sabe dibujar y lo que no se ve. El «%» estropearía las frases.
static func letras_validas(texto: String) -> String:
	var quedan := ""
	for signo in texto:
		var numero := signo.unicode_at(0)
		var invisible := numero < 32 or (numero >= 127 and numero <= 160) or numero == 0xad or (numero >= 0x2000 and numero <= 0x200f) or (numero >= 0x2028 and numero <= 0x206f)
		if not invisible and signo != "%" and Estilo.letra().has_char(numero):
			quedan += signo
	return quedan


## Punto a la altura de los ojos.
func ojos() -> Vector3:
	return global_position + Vector3.UP * (_altura if es_mio else (minf(OJOS_AGACHADO, vista) if agachado else vista))


## Hacia dónde mira, contando arriba y abajo.
func frente() -> Vector3:
	return Basis.from_euler(Vector3(mirada, giro, 0)) * Vector3.FORWARD


func lleva_pizza() -> bool:
	return partida != null and partida.pizza != null and partida.pizza.lleva == id


# ---------- Mi jugador ----------

func _unhandled_input(evento: InputEvent) -> void:
	if not es_mio or control == Mando.NADA or partida.pausa:
		return
	if evento is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var paso: float = 0.0022 * float(Ajustes.leer("raton"))
		giro = wrapf(giro - evento.relative.x * paso, -PI, PI)
		var arriba: float = evento.relative.y * paso * (-1.0 if Ajustes.leer("invertir") else 1.0)
		mirada = clampf(mirada - arriba, -1.35, 1.35)
	elif evento.is_action_pressed("usar"):
		_usar()
	elif evento.is_action_pressed("linterna") and not es_malo and not clavado:
		linterna = not linterna
		Sonido.efecto("clic", -7.0, 1.1 if linterna else 0.85)
	elif evento.is_action_pressed("lanzar") and lleva_pizza() and control == Mando.LIBRE and not clic_para_mirar(evento):
		partida.pizza.lanzar(self)


## Con el ratón suelto, el clic solo sirve para volver a mirar con él.
static func clic_para_mirar(evento: InputEvent) -> bool:
	return evento is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not es_mio:
		return
	_aturdido = maxf(0.0, _aturdido - delta)
	var manda := control == Mando.LIBRE and not partida.pausa and _aturdido <= 0.0
	var quiere := Input.get_vector("izquierda", "derecha", "adelante", "atras") if manda else Vector2.ZERO
	agachado = Input.is_action_pressed("agacharse") if not partida.pausa and control != Mando.NADA and not clavado else false
	var rapidez := (VELOCIDAD_AGACHADO if agachado else VELOCIDAD) * ritmo
	var rumbo := Basis(Vector3.UP, giro) * Vector3(quiere.x, 0, quiere.y) * rapidez
	var agarre := 14.0 if is_on_floor() else 5.0
	if _aturdido > 0.0:
		agarre = 2.5
	velocity.x = lerpf(velocity.x, rumbo.x, 1.0 - exp(-agarre * delta))
	velocity.z = lerpf(velocity.z, rumbo.z, 1.0 - exp(-agarre * delta))
	velocity.y -= GRAVEDAD * delta
	if is_on_floor():
		velocity.y = maxf(velocity.y, -1.0)
		if manda and a_saltos and quiere != Vector2.ZERO:
			velocity.y = 2.5
			Sonido.efecto("salto", -16.0, randf_range(1.3, 1.6))
		elif manda and not agachado and Input.is_action_just_pressed("saltar"):
			velocity.y = SALTO
			partida.apuntar_mio("saltos")
			Sonido.efecto("salto", -10.0, randf_range(0.95, 1.1))
	_apartarse(delta)
	_capsula.height = 1.0 if agachado else 1.7
	_choque.position.y = _capsula.height * 0.5
	rotation.y = giro
	move_and_slide()
	_pisar(delta)
	_enviar(delta)


# Los jugadores se empujan, pero nadie puede bloquear una puerta.
func _apartarse(delta: float) -> void:
	if clavado:
		velocity = Vector3(0, minf(velocity.y, 0.0), 0)
		return
	for otro in partida.jugadores():
		if otro == self:
			continue
		var lejos := global_position - otro.global_position
		if absf(lejos.y) > 1.4:
			continue
		lejos.y = 0.0
		var d := lejos.length()
		if d < CORTESIA:
			var lado := lejos / d if d > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, float(id))
			velocity += lado * (CORTESIA - d) * 60.0 * delta


func _pisar(delta: float) -> void:
	var suelo := is_on_floor()
	if suelo and not _en_suelo:
		Sonido.efecto("caida", -12.0, randf_range(0.9, 1.1))
	_en_suelo = suelo
	if suelo:
		_andado += Vector2(velocity.x, velocity.z).length() * delta
		if _andado > (1.3 if agachado else 2.0):
			_andado = 0.0
			Sonido.efecto("paso", -20.0 if agachado else -15.0, randf_range(0.85, 1.15))


func _enviar(delta: float) -> void:
	_desde_envio += delta
	if _desde_envio < ENVIOS:
		return
	var bits := (AGACHADO if agachado else 0) | (0 if _en_suelo else EN_AIRE) | (LINTERNA if linterna else 0)
	if _enviado[0].distance_squared_to(position) < 0.00004 and absf(angle_difference(_enviado[1], giro)) < 0.01 and absf(_enviado[2] - mirada) < 0.02 and _enviado[3] == bits:
		return
	_desde_envio = 0.0
	_enviado = [position, giro, mirada, bits]
	_recibir.rpc(position, giro, mirada, bits)


## Le cuenta dónde estoy a quien acaba de llegar.
func presentarse(a_quien: int) -> void:
	if es_mio:
		_recibir.rpc_id(a_quien, position, giro, mirada, _enviado[3])


## Me coloca en otro sitio sin recorrer el camino.
func colocar(donde: Vector3, hacia := 0.0) -> void:
	if not es_mio:
		return
	position = donde
	velocity = Vector3.ZERO
	giro = hacia
	mirada = 0.0
	rotation.y = giro


## Un golpe: salgo despedido y tardo un momento en recuperarme.
func golpear(empuje: Vector3) -> void:
	if not es_mio:
		return
	velocity = empuje
	_aturdido = 0.45
	sacudir(1.0)


func sacudir(fuerza: float) -> void:
	if Ajustes.leer("sacudidas"):
		_temblor = maxf(_temblor, fuerza)


# ---------- La tecla E ----------

func _buscar_objetivo() -> void:
	_objetivo = null
	aviso = ""
	if partida.pausa or control == Mando.NADA:
		return
	var mejor := 0.86
	for nodo: Node3D in get_tree().get_nodes_in_group("usables"):
		if not nodo.is_visible_in_tree():
			continue
		var punto: Vector3 = nodo.punto_de_uso() if nodo.has_method("punto_de_uso") else nodo.global_position
		var hasta := punto - camara.global_position
		var d := hasta.length()
		if d > ALCANCE + (nodo.get_meta("alcance", 0.0) as float):
			continue
		var acierto := frente().dot(hasta / maxf(d, 0.01)) + (0.14 if d < 0.9 else 0.0)
		if acierto <= mejor:
			continue
		var texto: String = nodo.que_hace(self)
		if texto != "":
			mejor = acierto
			_objetivo = nodo
			aviso = texto


# Lo que otro jugador puede hacer conmigo.
func punto_de_uso() -> Vector3:
	return global_position + Vector3.UP * figura.alto * 0.62


func que_hace(quien: Jugador) -> String:
	var del_reto := partida.reto.que_hacer_con(self)
	if del_reto != "":
		return del_reto
	if quien.lleva_pizza():
		return "Pasar la pizza a " + nombre()
	return "Quitarle la pizza a " + nombre() if lleva_pizza() else ""


func usar(quien: Jugador) -> void:
	quien.manos.gesto()
	if partida.reto.que_hacer_con(self) != "":
		partida.reto.hacer_con(self)
	elif quien.lleva_pizza():
		partida.pizza.pasar(id)
	elif lleva_pizza():
		partida.pizza.quitar(id)


func _usar() -> void:
	_buscar_objetivo()
	if _objetivo:
		_objetivo.usar(self)
	elif lleva_pizza() and control != Mando.NADA:
		partida.pizza.dejar(self)


# ---------- Lo que ven los demás ----------

@rpc("authority", "call_remote", "unreliable_ordered")
func _recibir(donde: Vector3, hacia: float, arriba: float, bits: int) -> void:
	if not donde.is_finite() or not is_finite(hacia) or not is_finite(arriba):
		return
	_destino = donde
	_destino_giro = hacia
	_destino_mirada = clampf(arriba, -1.35, 1.35)
	_bits = bits
	agachado = bits & AGACHADO
	linterna = bits & LINTERNA
	if position.distance_to(donde) > 3.0:
		position = donde
		giro = hacia


## Cambia de postura en todos los ordenadores.
func posar(cual: Muneco.Pose) -> void:
	if es_mio and figura.pose != cual:
		_posar.rpc(cual)


@rpc("authority", "call_local", "reliable")
func _posar(cual: int) -> void:
	figura.pose = Muneco.Pose.NINGUNA if cual < 0 or cual > Muneco.Pose.DESPISTE else cual as Muneco.Pose


## Un cartel que salta sobre la cabeza. A mí me sale en medio de la pantalla.
func mostrar(frase: String, tono: Color) -> void:
	if es_mio and not _camara_fija:
		partida.marcador.gritar(frase, tono, 0.45)
		return
	var cartel := Label3D.new()
	cartel.text = frase
	cartel.modulate = tono
	cartel.outline_modulate = Estilo.NOCHE
	cartel.font = Estilo.letra(1.0)
	cartel.font_size = 72
	cartel.outline_size = 20
	cartel.pixel_size = 0.004
	cartel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cartel.no_depth_test = true
	cartel.position.y = figura.alto + 0.45
	add_child(cartel)
	var paso := create_tween()
	if _cartel_dura > 0.0:
		cartel.hide()
		paso.tween_interval(_cartel_dura)
		paso.tween_callback(cartel.show)
	_cartel_dura += 1.2
	paso.tween_property(cartel, "position:y", figura.alto + 0.85, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.tween_interval(0.7)
	paso.tween_property(cartel, "modulate:a", 0.0, 0.3)
	paso.tween_callback(cartel.queue_free)


## Se me queda algo en la cabeza y lo ve todo el mundo.
func ponerse(cosa: String, segundos: float) -> void:
	if es_mio:
		_ponerse.rpc(cosa, segundos)


@rpc("authority", "call_local", "reliable")
func _ponerse(cosa: String, segundos: float) -> void:
	var datos: Array = partida.SOMBREROS.get(cosa, [0.0, 1.0])
	figura.ponerse(cosa, datos[0], datos[1])
	figura.botar(0.4)
	_quitar_sombrero = segundos
	if es_mio:
		manos.tapar_vista(cosa, datos[1])


func _process(delta: float) -> void:
	_cartel_dura = maxf(0.0, _cartel_dura - delta)
	if _quitar_sombrero > 0.0:
		_quitar_sombrero -= delta
		if _quitar_sombrero <= 0.0:
			figura.ponerse("")
			if es_mio:
				manos.tapar_vista("", 1.0)
	if es_mio:
		_mirar(delta)
		_buscar_objetivo()
		figura.velocidad = (Basis(Vector3.UP, giro).inverse() * velocity) * Vector3(-1, 0, -1)
		figura.en_aire = not _en_suelo
	else:
		_seguir(delta)
	figura.agachado = agachado
	figura.lleva_pizza = lleva_pizza() and not partida.pizza.en_cabeza
	figura.lleva_linterna = linterna
	figura.mirada = mirada
	if es_mio:
		_luz.visible = linterna and not _camara_fija


func _seguir(delta: float) -> void:
	var antes := position
	var ritmo := 1.0 - exp(-14.0 * delta)
	position = position.lerp(_destino, ritmo)
	giro = lerp_angle(giro, _destino_giro, ritmo)
	mirada = lerpf(mirada, _destino_mirada, ritmo)
	rotation.y = giro
	if delta > 0.0:
		var ahora := (Basis(Vector3.UP, giro).inverse() * ((position - antes) / delta)) * Vector3(-1, 0, -1)
		_velocidad_vista = _velocidad_vista.lerp(ahora, 1.0 - exp(-10.0 * delta))
	figura.velocidad = _velocidad_vista if _velocidad_vista.length() > 0.15 else Vector3.ZERO
	# Si mi cámara se le mete en la cabeza, mejor no verla por dentro.
	var ojo := get_viewport().get_camera_3d()
	figura.visible = not ojo or ojo.global_position.distance_to(global_position + Vector3.UP * figura.alto * figura.escala * 0.75) > 0.55
	figura.en_aire = _bits & EN_AIRE


func _mirar(delta: float) -> void:
	if _camara_fija:
		return
	_altura = lerpf(_altura, minf(OJOS_AGACHADO, vista) if agachado else vista, 1.0 - exp(-13.0 * delta))
	_temblor = move_toward(_temblor, 0.0, delta * 2.0)
	var bote := 0.0
	if Ajustes.leer("balanceo") and _en_suelo:
		bote = sin(_andado * PI) * 0.03 * clampf(velocity.length() / VELOCIDAD, 0.0, 1.0)
	camara.position = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _temblor * 0.05 + Vector3(0, _altura + bote, 0)
	camara.rotation = Vector3(mirada, 0, randf_range(-1, 1) * _temblor * 0.02)
	manos.mover(delta, velocity, lleva_pizza(), linterna)


## Recibe la luz de las velas de la sala que pisa, y con él sus manos y lo que lleva puesto.
func alumbrar(con: ShaderMaterial) -> void:
	if not con or con == _velas_de:
		return
	_velas_de = con
	if convertido != "murcielago_vuela": # las alas tienen su propia pintura
		Modelo.vestir(figura, con)
	if manos:
		Modelo.vestir(manos, con)


## Cambia de figura: un monstruo, un sapo, un perchero. Sin nombre, vuelve a ser quien era.
func convertir(modelo := "", tam := 1.0) -> void:
	convertido = modelo
	clavado = modelo == "perchero"
	figura.cargar(modelo if modelo != "" else str(personaje().id))
	figura.escala = tam
	figura.flota = FLOTAN.get(modelo, 0.0)
	figura.position.y = 0.0
	figura.pose = Muneco.Pose.NINGUNA
	figura.visible = not es_mio or _camara_fija
	_nombre.position.y = figura.alto * tam + 0.22
	_velas_de = null


## Su nombre encima de la cabeza. A través de las paredes, se lee igual de lejos que de cerca.
func ver_nombre(se_ve: bool, a_traves := false) -> void:
	_nombre.visible = se_ve
	_nombre.no_depth_test = a_traves
	_nombre.fixed_size = a_traves
	_nombre.pixel_size = 0.0011 if a_traves else 0.0035
	_nombre.visibility_range_begin = 0.0 if a_traves else 1.9


## Deshace todo lo que le haya pasado.
func como_siempre() -> void:
	es_malo = false
	a_saltos = false
	clavado = false
	ritmo = 1.0
	vista = OJOS
	visible = true
	if convertido != "":
		convertir()
	_quitar_sombrero = 0.0
	figura.ponerse("")
	figura.pose = Muneco.Pose.NINGUNA
	ver_nombre(not es_mio)
	if es_mio:
		manos.vestir(personaje())
		manos.tapar_vista("", 1.0)


## Saca la cámara del cuerpo para verse bailar. Sin sitio: vuelve a primera persona.
func mirar_desde(sitio: Variant = null, angulo := ANGULO) -> void:
	if not es_mio:
		return
	_camara_fija = sitio is Transform3D
	figura.visible = _camara_fija
	_nombre.visible = _camara_fija
	manos.visible = not _camara_fija
	camara.top_level = _camara_fija
	camara.fov = angulo
	if _camara_fija:
		camara.global_transform = sitio
	else:
		camara.transform = Transform3D(Basis.IDENTITY, Vector3(0, _altura, 0))
