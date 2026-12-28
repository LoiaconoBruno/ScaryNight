class_name Partida
extends Node3D
## Una noche en la Mansión Malasombra. El jugador 1 decide lo que pasa y se lo
## cuenta a los demás; cada ordenador lo pinta por su cuenta.

enum Fase { ESPERA, LLEGADA, PRESENTACION, JUEGO, RISA }

const SALAS: Array[String] = ["vestibulo", "pasillo", "cocina", "baile", "biblioteca", "dormitorio", "teatro"]
## «Uno es el malo» se juega aparte, en una sala que no sale en la noche de siempre.
const CAZA := 7
## Lo que se puede quedar en la cabeza: cuánto sube y a qué tamaño.
const SOMBREROS := {
	"cojin": [0.0, 0.8], "pato": [0.0, 0.9], "piano": [-0.05, 0.36], "silla": [0.0, 0.5], "armario": [0.0, 0.26],
	"lampara": [-0.12, 0.6], "jarron": [-0.05, 0.9], "reloj": [0.0, 0.3], "sapo": [0.0, 0.75], "cubo": [-0.28, 1.0], "baul": [0.0, 0.6],
	"tomate": [-0.02, 1.0], "banera": [-0.1, 0.4], "sillon": [0.0, 0.5],
}
const SEGUNDOS_DE_CORTESIA := 18.0

var sala := 0
var fase := Fase.ESPERA
var risa := 0.0
## Mi menú está abierto: la partida sigue, pero mis teclas no hacen nada.
var pausa := false:
	set(valor):
		pausa = valor
		Notas.sordas = valor
		if marcador:
			marcador.apartar(valor)
## En la pantalla del final el ratón queda libre, para poder pulsar botones.
var raton_suelto := false
var titulos: Array = []
## A qué se va a jugar: a la noche de siempre o a «Uno es el malo».
var de_caza := false
## Quién hará de malo. 0: a suertes, entre quienes menos veces lo hayan sido.
var malo := 0
## Lo que tarda un mensaje en ir y volver a quien está más lejos, en segundos.
var retraso := 0.0

var reto: Reto
var pizza: Pizza
var marcador: Marcador

var _anterior: Reto
var _gente := Node3D.new()
var _lista: Array[Jugador] = []
var _cuentas: Dictionary[String, Dictionary] = {}
var _entorno := Environment.new()
var _tuve_raton := false
var _ecos: Dictionary[int, float] = {}
var _otro_eco := 0.0
var _veces_malo: Dictionary[int, int] = {}
## Cuántas noches se han empezado. Si se vuelve a la puerta a medias, la de antes deja de contar.
var _noches := 0
## Cómo ha pedido llamarse cada cual. Solo lo sabe el jugador 1.
var _pedidos: Dictionary[int, String] = {}
## Cómo se llama cada cual, ya sin repetidos.
var _nombres := {}


func _ready() -> void:
	name = "Partida"
	pausa = false
	var mundo := WorldEnvironment.new()
	_entorno.background_mode = Environment.BG_COLOR
	_entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_entorno.fog_enabled = true
	_entorno.tonemap_exposure = Ajustes.leer("brillo")
	Ajustes.cambiado.connect(func(clave: String) -> void:
		if clave == "brillo":
			_entorno.tonemap_exposure = Ajustes.leer("brillo")
		elif clave == "nombre":
			_decir_mi_nombre())
	mundo.environment = _entorno
	add_child(mundo)
	marcador = Marcador.new()
	add_child(marcador)
	_gente.name = "Jugadores"
	add_child(_gente)
	pizza = Pizza.new()
	pizza.name = "Pizza"
	pizza.partida = self
	pizza.visible = false
	add_child(pizza)
	multiplayer.peer_connected.connect(_entra)
	multiplayer.peer_disconnected.connect(_sale)
	reto = _construir(0, 0.0, true)
	_ambientar(reto, 0.0)
	_nuevo_jugador(multiplayer.get_unique_id())
	if manda():
		_decir_mi_nombre()
	marcador.poner_sala("", hora())
	Sonido.musica(reto.musica_previa)


# ---------- Jugadores ----------

func manda() -> bool:
	return multiplayer.is_server()


func jugadores() -> Array[Jugador]:
	return _lista


func jugador(id: int) -> Jugador:
	for alguien in _lista:
		if alguien.id == id:
			return alguien
	return null


func yo() -> Jugador:
	return jugador(multiplayer.get_unique_id())


func nombre_de(id: int) -> String:
	var alguien := jugador(id)
	return alguien.nombre() if alguien else "Nadie"


func _nuevo_jugador(id: int) -> Jugador:
	var nuevo := Jugador.new()
	nuevo.name = str(id)
	nuevo.id = id
	nuevo.puesto = Red.puesto(id)
	nuevo.partida = self
	nuevo.position = reto.sitio(nuevo.puesto)
	_gente.add_child(nuevo)
	_lista.append(nuevo)
	_nombrar(nuevo)
	return nuevo


# Cada uno dice cómo se llama y el jugador 1 los reparte.
func _decir_mi_nombre() -> void:
	_me_llamo.rpc_id(1, Jugador.nombre_limpio(Ajustes.leer("nombre")))


@rpc("any_peer", "call_local", "reliable")
func _me_llamo(como: String) -> void:
	if manda():
		_pedidos[multiplayer.get_remote_sender_id()] = Jugador.nombre_limpio(como)
		_poner_nombres.rpc(_sin_repetidos())


# Si dos quieren llamarse igual, quien llegó después lleva un número.
func _sin_repetidos() -> Dictionary:
	var cuales := {}
	var usados: Array[String] = []
	for alguien in _lista:
		var quiere: String = _pedidos.get(alguien.id, "")
		if quiere == "":
			quiere = alguien.personaje().nombre
		var queda := quiere
		var veces := 1
		while queda.to_lower() in usados:
			veces += 1
			queda = "%s %d" % [quiere, veces]
		usados.append(queda.to_lower())
		cuales[alguien.id] = queda
	return cuales


@rpc("authority", "call_local", "reliable")
func _poner_nombres(cuales: Dictionary) -> void:
	_nombres = cuales
	for alguien in _lista:
		_nombrar(alguien)


func _nombrar(alguien: Jugador) -> void:
	alguien.llamarse(str(_nombres.get(alguien.id, "")).left(Jugador.LARGO_NOMBRE + 2))
	marcador.llamar(alguien.personaje().id, alguien.nombre())


func _entra(id: int) -> void:
	_nuevo_jugador(id)
	yo().presentarse(id)
	if id == 1:
		_decir_mi_nombre()
	Sonido.efecto("entra", -8.0)
	if manda():
		_poner_al_dia.rpc_id(id, sala, reto.position.z, fase, risa, titulos, reto.estado())
		_elegir.rpc_id(id, de_caza, malo)
		if pizza.visible:
			pizza.contar_a(id)


func _sale(id: int) -> void:
	var quien := jugador(id)
	if not quien:
		return
	var donde := quien.global_position
	_ecos.erase(id)
	_pedidos.erase(id)
	_nombres.erase(id)
	_lista.erase(quien)
	quien.queue_free()
	Sonido.efecto("sale", -8.0)
	if manda():
		if pizza.lleva == id:
			pizza.dar(0, donde + Vector3.UP * 0.05)
		reto.al_irse(id)
		_poner_nombres.rpc(_sin_repetidos()) # si volvió tras un corte, ya no hay otro que se llame igual


@rpc("authority", "call_remote", "reliable")
func _poner_al_dia(cual: int, z: float, que_fase: Fase, cuanta: float, los_titulos: Array, datos: Variant) -> void:
	titulos = los_titulos
	if cual != sala or que_fase != Fase.ESPERA:
		marcador.limpiar_capa()
		_quitar(reto)
		sala = cual
		fase = que_fase
		reto = _construir(cual, z, true)
		reto.entrada.poner(false)
		_ambientar(reto, 0.0)
		yo().colocar(reto.sitio(yo().puesto))
		yo().linterna = true
		Sonido.musica(reto.musica_previa)
		marcador.poner_sala(reto.titulo, hora())
		_poner_fase(que_fase)
		_poner_risa(cuanta)
	reto.poner_estado(datos)


# ---------- Lo que tardan los mensajes ----------

# El jugador 1 pregunta cada dos segundos y mira cuánto tardan en contestarle.
func _medir_retraso(delta: float) -> void:
	_otro_eco -= delta / Engine.time_scale
	if _otro_eco > 0.0:
		return
	_otro_eco = 2.0
	retraso = 0.0
	for id: int in _ecos:
		retraso = maxf(retraso, _ecos[id])
	if _lista.size() > 1:
		_preguntar.rpc(Time.get_ticks_msec(), retraso)


@rpc("authority", "call_remote", "unreliable")
func _preguntar(cuando: int, cuanto: float) -> void:
	retraso = cuanto
	_contestar.rpc_id(1, cuando)


# Un tirón se nota enseguida y se olvida poco a poco.
@rpc("any_peer", "call_remote", "unreliable")
func _contestar(cuando: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	var tarda := clampf((Time.get_ticks_msec() - cuando) * 0.001 * Engine.time_scale, 0.0, 2.0)
	_ecos[id] = maxf(tarda, lerpf(_ecos.get(id, tarda), tarda, 0.2))


# ---------- La noche, contada por el jugador 1 ----------

## Desde la sala de espera, quien creó la partida da comienzo a la noche.
func empezar() -> void:
	if not manda() or fase != Fase.ESPERA:
		return
	if de_caza and _lista.size() < 2:
		marcador.poner_nota("Para que uno sea el malo hacen falta al menos dos", 3.0)
		return
	_cuentas.clear()
	if de_caza:
		_cazar()
	else:
		_noche()


## Quien creó la partida decide a qué se juega y quién hará de malo.
func elegir(caza: bool, quien: int) -> void:
	if manda() and fase == Fase.ESPERA:
		_elegir.rpc(caza, quien)


@rpc("authority", "call_local", "reliable")
func _elegir(caza: bool, quien: int) -> void:
	de_caza = caza
	malo = quien


## A quién le toca hacer de malo: al elegido o a uno de los que menos veces lo han sido.
func malo_de_turno() -> int:
	var elegido := malo if jugador(malo) else 0
	if elegido == 0:
		var veces := func(j: Jugador) -> int: return _veces_malo.get(j.id, 0)
		var menos: int = _lista.map(veces).min()
		elegido = (_lista.filter(func(j: Jugador) -> bool: return veces.call(j) == menos).pick_random() as Jugador).id
	_veces_malo[elegido] = _veces_malo.get(elegido, 0) + 1
	return elegido


# «Uno es el malo»: una sola sala, y al acabar, otra vez a la puerta.
func _cazar() -> void:
	_noches += 1
	var esta := _noches
	_ir_a.rpc(CAZA)
	_poner_fase.rpc(Fase.PRESENTACION)
	await reto.presentar()
	_poner_fase.rpc(Fase.JUEGO)
	await reto.dirigir()
	_poner_fase.rpc(Fase.RISA)
	await reto.celebrar()
	await _repartir_premios()
	await esperar(3.5)
	if esta == _noches:
		otra_vez()
		_elegir.rpc(true, 0)


## Empieza la noche en otra sala. Solo lo usan las pruebas.
func empezar_en(cual: int) -> void:
	if cual > 0:
		_ir_a.rpc(cual)
		pizza.dar(_lista[0].id)
	empezar()


@rpc("authority", "call_local", "reliable")
func _ir_a(cual: int) -> void:
	marcador.limpiar_capa()
	_quitar(reto)
	sala = cual
	reto = _construir(cual, 0.0, true)
	_ambientar(reto, 0.0)
	yo().colocar(reto.sitio(yo().puesto))
	marcador.poner_sala(reto.titulo, hora())


func _noche() -> void:
	_noches += 1
	var esta := _noches
	while true:
		_poner_fase.rpc(Fase.PRESENTACION)
		await reto.presentar()
		_poner_fase.rpc(Fase.JUEGO)
		reto.dirigir()
		if risa < 100.0:
			await reto.lleno
		_poner_fase.rpc(Fase.RISA)
		await reto.celebrar()
		await _repartir_premios()
		if esta != _noches:
			return
		if sala == SALAS.size() - 1:
			await reto.terminar()
			return
		_abrir_sala.rpc(sala + 1)
		await _esperar_a_todos(esta)
		if esta != _noches:
			return
		_cerrar_paso.rpc()
		await esperar(0.8)
		if esta != _noches:
			return
		if pizza.en_juego and pizza.lleva == 0 and pizza.global_position.z > reto.position.z:
			await _devolver_pizza()


## Quien creó la partida da por hecha la sala, por si se atasca o nadie puede más.
func saltar_sala() -> void:
	if sala != CAZA:
		sumar(100.0)


func esperar(segundos: float) -> void:
	await create_tween().tween_interval(maxf(segundos, 0.01)).finished


func _esperar_a_todos(esta: int) -> void:
	var resto := SEGUNDOS_DE_CORTESIA
	var dicho := -1
	while resto > 0.0 and esta == _noches:
		var dentro := 0
		for alguien in _lista:
			if alguien.global_position.z < reto.position.z - 1.0:
				dentro += 1
		if dentro == _lista.size():
			break
		if dentro > 0:
			resto -= 0.2
			if ceili(resto) != dicho:
				dicho = ceili(resto)
				_contar_atras.rpc("La puerta se cierra en %d" % dicho)
		await esperar(0.2)
	_contar_atras.rpc("")


func _devolver_pizza() -> void:
	var peor := _lista[randi() % _lista.size()]
	for alguien in _lista:
		if cuenta("abandonos", alguien.id) > cuenta("abandonos", peor.id):
			peor = alguien
	pizza.dar(peor.id)
	await reto.decir("abelardo", ["Os dejabais la pizza. Toma, %s, y que no se repita.", "Una pizza sola en el pasillo. En mi época la abandonada era la suegra. Tuya, %s.", "%s, la pizza. Es lo único que se os pidió."].pick_random() % peor.nombre())


@rpc("authority", "call_local", "reliable")
func _poner_fase(cual: Fase) -> void:
	fase = cual
	match fase:
		Fase.PRESENTACION:
			_poner_risa(0.0)
			reto.al_presentar()
		Fase.JUEGO:
			marcador.poner_risa(risa, reto.letrero())
			reto.al_empezar()
		Fase.RISA:
			reto.al_reir()


@rpc("authority", "call_local", "reliable")
func _abrir_sala(cual: int) -> void:
	marcador.poner_risa(0.0, "")
	marcador.limpiar_capa()
	_anterior = reto
	sala = cual
	reto = _construir(cual, _anterior.position.z - _anterior.medidas.z - Casa.ENTRE, false)
	fase = Fase.LLEGADA
	_anterior.puerta.abrir()
	Sonido.musica(reto.musica_previa, 3.0)


@rpc("authority", "call_local", "reliable")
func _cerrar_paso() -> void:
	if _anterior:
		var puerta := _anterior.puerta
		puerta.reparent(reto)
		puerta.cerrar()
		reto.entrada = puerta
		var vieja := _anterior
		_anterior = null
		create_tween().tween_callback(vieja.queue_free).set_delay(0.3)
	var mio := yo()
	if mio.global_position.z > reto.position.z - 0.7:
		mio.colocar(reto.sitio(mio.puesto))
		marcador.fundir(Color.BLACK, 0.8)
	mio.sacudir(0.7)
	_ambientar(reto, 1.5)
	marcador.poner_sala(reto.titulo, hora())
	Sonido.efecto("campanada", -6.0)


@rpc("authority", "call_local", "reliable")
func _contar_atras(frase: String) -> void:
	marcador.poner_cuenta(frase)


func hora() -> String:
	return "3:33" if sala == CAZA else "%d:00" % (12 if sala == 0 else sala)


func _construir(cual: int, z: float, con_entrada: bool) -> Reto:
	var nuevo: Reto = load("res://juego/retos/" + ("caza" if cual == CAZA else SALAS[cual]) + ".gd").new()
	nuevo.name = "Sala%d" % cual
	nuevo.numero = cual
	nuevo.partida = self
	nuevo.position.z = z
	add_child(nuevo)
	nuevo.construir(con_entrada)
	return nuevo


# Una sala tarda una imagen en borrarse. Que en esa imagen ya no mueva cámaras ni escriba nada.
func _quitar(vieja: Reto) -> void:
	vieja.process_mode = Node.PROCESS_MODE_DISABLED
	vieja.name = "SalaVieja%d" % vieja.get_instance_id()
	vieja.queue_free()


func _ambientar(cual: Reto, segundos: float) -> void:
	var a: Array = cual.ambiente
	_airear({"ambient_light_color": a[0], "background_color": a[2], "fog_light_color": a[2], "fog_density": a[3]}, segundos)
	penumbra(1.0, segundos)


func _airear(como: Dictionary[String, Variant], segundos: float) -> void:
	var paso := Relevo.paso(self, _entorno, &"aire").set_parallel()
	for cosa in como:
		if segundos <= 0.0:
			_entorno.set(cosa, como[cosa])
		paso.tween_property(_entorno, cosa, como[cosa], segundos)


## Oscurece o aclara la sala entera: 1 es lo normal.
func penumbra(cuanto: float, segundos := 0.3) -> void:
	var fuerza := float(reto.ambiente[1]) * cuanto
	if segundos <= 0.0:
		_entorno.ambient_light_energy = fuerza
	Relevo.paso(self, _entorno, &"luz").tween_property(_entorno, "ambient_light_energy", fuerza, segundos)


## El cielo y la luz cambian poco a poco, como al hacerse de día.
func amanecer(cielo: Color, segundos: float) -> void:
	_airear({"ambient_light_color": cielo.lerp(Color.WHITE, 0.4), "background_color": cielo, "fog_light_color": cielo, "fog_density": 0.004}, segundos)


## Espacio por el que puede volar la pizza.
func limites() -> AABB:
	var espacio := reto.espacio()
	return espacio.merge(_anterior.espacio()) if _anterior else espacio


# ---------- Risa, cuentas y premios ----------

func sumar(puntos: float) -> void:
	if not manda() or fase != Fase.JUEGO:
		return
	_poner_risa.rpc(clampf(risa + puntos, 0.0, 100.0))
	if risa >= 100.0:
		reto.lleno.emit()


func vaciar_risa() -> void:
	_poner_risa.rpc(0.0)


@rpc("authority", "call_local", "reliable")
func _poner_risa(valor: float) -> void:
	if valor > risa:
		Sonido.efecto("risa_sube", -12.0, 0.8 + valor * 0.007)
	risa = valor
	marcador.poner_risa(risa, reto.letrero() if fase == Fase.JUEGO else "")


func apuntar_mio(clave: String, cuanto := 1) -> void:
	_apuntar.rpc_id(1, clave, cuanto)


@rpc("any_peer", "call_local", "reliable")
func _apuntar(clave: String, cuanto: int) -> void:
	apuntar(multiplayer.get_remote_sender_id(), clave, cuanto)


## Lleva la cuenta de lo que hace cada uno, para los premios.
func apuntar(quien: int, clave: String, cuanto := 1) -> void:
	if manda() and quien != 0:
		var por_persona: Dictionary = _cuentas.get_or_add(clave, {})
		por_persona[quien] = por_persona.get(quien, 0) + cuanto


func cuenta(clave: String, quien: int) -> int:
	return _cuentas.get(clave, {}).get(quien, 0)


func _repartir_premios() -> void:
	var lista: Array = []
	var premiados: Array[int] = []
	var opciones := reto.premios() + [["Abandonó la pizza", "abandonos", 2], ["Dueño moral de la pizza ajena", "robos", 2], ["Pies de canguro", "saltos", 14]]
	for opcion: Array in opciones:
		if lista.size() == 2:
			break
		var mejor := 0
		for alguien in _lista:
			if alguien.id not in premiados and cuenta(opcion[1], alguien.id) >= maxi(opcion[2], cuenta(opcion[1], mejor) + 1):
				mejor = alguien.id
		if mejor and not titulos.any(func(t: Array) -> bool: return t[0] == opcion[0]):
			premiados.append(mejor)
			lista.append([opcion[0], nombre_de(mejor)])
	_cuentas.clear()
	if lista:
		_premiar.rpc(lista)
		await esperar(1.6)


@rpc("authority", "call_local", "reliable")
func _premiar(lista: Array) -> void:
	titulos.append_array(lista)
	marcador.premiar(lista, 5.0, reto.premios_abajo)
	Sonido.efecto("premio", -5.0)


# ---------- Mensajes entre la sala y los jugadores ----------

## Del jugador 1 a todos.
func contar(clave: String, datos: Variant) -> void:
	_contar.rpc(reto.numero, clave, datos)


@rpc("authority", "call_local", "reliable")
func _contar(cual: int, clave: String, datos: Variant) -> void:
	if reto.numero == cual:
		reto.recibir(clave, datos)


## De cualquiera al jugador 1.
func avisar(clave: String, datos: Variant) -> void:
	_avisar.rpc_id(1, reto.numero, clave, datos)


@rpc("any_peer", "call_local", "reliable")
func _avisar(cual: int, clave: String, datos: Variant) -> void:
	if manda() and reto.numero == cual:
		reto.recibir_aviso(multiplayer.get_remote_sender_id(), clave, datos)


## Con «se_pasa», quien creó la partida puede saltar a la frase siguiente.
func decir(quien: String, frase: String, segundos: float, se_pasa := false) -> void:
	_decir.rpc(quien, frase, segundos, se_pasa)


@rpc("authority", "call_local", "reliable")
func _decir(quien: String, frase: String, segundos: float, se_pasa: bool) -> void:
	marcador.decir(quien, frase, segundos + 0.3, se_pasa and manda())
	var nodo := reto.quien_habla(quien)
	if nodo is Muneco:
		nodo.hablar(segundos * 0.8)
	Sonido.hablar(quien, frase, nodo)


## Vuelve a la sala de espera con la misma gente.
func otra_vez() -> void:
	if manda():
		_noches += 1
		_otra_vez.rpc()


@rpc("authority", "call_local", "reliable")
func _otra_vez() -> void:
	get_tree().call_group("de_la_noche", "queue_free")
	Sonido.callar()
	marcador.despejar()
	if _anterior:
		_quitar(_anterior)
		_anterior = null
	_quitar(reto)
	sala = 0
	fase = Fase.ESPERA
	risa = 0.0
	titulos = []
	raton_suelto = false
	pizza.lleva = 0
	pizza.visible = false
	pizza.en_juego = false
	pizza.en_cabeza = false
	pizza.grados = 71.0
	reto = _construir(0, 0.0, true)
	_ambientar(reto, 0.0)
	for alguien in _lista:
		alguien.como_siempre()
	var mio := yo()
	# Un gesto enviado justo antes puede llegar ahora a los demás: esto llega detrás y lo borra.
	mio._posar.rpc(Muneco.Pose.NINGUNA)
	mio._ponerse.rpc("", 0.0)
	mio.control = Jugador.Mando.LIBRE
	mio.linterna = false
	mio.mirar_desde()
	mio.colocar(reto.sitio(mio.puesto))
	marcador.poner_sala("", hora())
	Sonido.musica(reto.musica_previa)


# ---------- Mi pantalla ----------

func _process(delta: float) -> void:
	if manda():
		_medir_retraso(delta)
	_alumbrar_gente()
	var mio := yo()
	if not mio:
		return
	marcador.poner_aviso("" if pausa else mio.aviso)
	marcador.poner_punto(not pausa and mio.control != Jugador.Mando.NADA)
	if pizza.visible and pizza.en_juego:
		var texto := "La tienes tú" if pizza.lleva == mio.id else ("La lleva " + nombre_de(pizza.lleva) if pizza.lleva else "¡Está en el suelo!")
		marcador.poner_pizza(pizza.grados, texto)
	elif not reto.lleva_reloj:
		marcador.poner_pizza(-99.0, "")
	_vigilar_raton()


# A cada cual le dan las velas de la sala que pisa, no las de la que viene.
func _alumbrar_gente() -> void:
	for alguien in _lista:
		alguien.alumbrar(_pintura_en(alguien.global_position))
	pizza.alumbrar(_pintura_en(pizza.global_position))


func _pintura_en(donde: Vector3) -> ShaderMaterial:
	var cual := _anterior if _anterior and donde.z > reto.position.z else reto
	return cual.pintura_en(donde)


# En el navegador, Esc suelta el ratón sin avisar al juego: hay que darse cuenta.
func _vigilar_raton() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if raton_suelto:
		_tuve_raton = false
		marcador.pedir_raton(false)
		return
	var atrapado := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	marcador.pedir_raton(not atrapado and not pausa)
	if _tuve_raton and not atrapado and not pausa:
		_tuve_raton = false
		pausa = true
	elif atrapado:
		_tuve_raton = true


func _unhandled_input(evento: InputEvent) -> void:
	if pausa:
		return
	if evento is InputEventMouseButton and evento.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not raton_suelto:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif evento.is_action_pressed("menu"):
		_tuve_raton = false
		pausa = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif evento.is_action_pressed("empezar"):
		if fase == Fase.ESPERA:
			empezar()
		elif manda():
			reto.pasar_frase()
