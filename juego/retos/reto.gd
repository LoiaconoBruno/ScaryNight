class_name Reto
extends Node3D
## Una sala con su monstruo y su prueba. Cada reto cambia lo que necesita.
##
## Lo que decide el jugador 1 llega a todos por al_pasar(); lo que hace cada
## jugador llega al jugador 1 por al_avisar().

## La risa ha llegado a cien.
signal lleno
signal _voto_nuevo

## Ancho, alto y largo de la sala.
var medidas := Vector3(10, 4, 10)
var titulo := ""
## Clave del monstruo en Marcador.QUIENES.
var quien := "abelardo"
## Color y fuerza de la luz general, color del fondo y espesor de la niebla.
var ambiente: Array = [Color("6b4a8c"), 0.5, Color("1e1029"), 0.02]
var musica_previa := "tema"
## La sala pinta ella misma lo de la pizza, en la esquina.
var lleva_reloj := false
## Los títulos salen abajo, uno al lado del otro, para no tapar la foto del final.
var premios_abajo := false
## Cuánto cunde cada ronda. Con 0,4 hacen falta diez rondas perfectas.
var factor := 0.4

var numero := 0
var partida: Partida
var monstruo: Muneco
var cuadro: Muneco
var puerta: Puerta
var entrada: Puerta
## Las velas, las ventanas y todo lo que adorna la sala.
var adornos: Decorado

var _huecos: Array[Vector3] = []
## El rato que se deja para leer la frase de ahora.
var _leyendo: Tween
var _ronda := 0
var _votos: Dictionary[int, bool] = {}


# ---------- Lo que cambia cada reto ----------

## Levanta la sala. Pasa en todos los ordenadores.
func amueblar() -> void: pass
## Jugador 1: el monstruo se presenta y explica el reto.
func presentar() -> void: pass
## Todos: empieza la presentación, el juego o la risa final.
func al_presentar() -> void: pass
func al_empezar() -> void: pass
func al_reir() -> void: pass
## Jugador 1: lleva el reto hasta que la risa llega a cien.
func dirigir() -> void: pass
## Jugador 1: el monstruo se ríe y se abre la puerta.
func celebrar() -> void: pass
## Jugador 1, solo en la última sala: después de los premios.
func terminar() -> void: pass
func al_pasar(_clave: String, _datos: Variant) -> void: pass
func al_avisar(_id: int, _clave: String, _datos: Variant) -> void: pass
func al_irse(_id: int) -> void: _voto_nuevo.emit()
## Lo que necesita saber quien llega con el reto empezado.
func estado() -> Variant: return null
func poner_estado(_datos: Variant) -> void: pass
## [título, cuenta que lo decide, mínimo para ganarlo]
func premios() -> Array: return []
## Lo que se puede hacer con otro jugador al apuntarle.
func que_hacer_con(_otro: Jugador) -> String: return ""
func hacer_con(_otro: Jugador) -> void: pass


## La pintura que sabe qué velas arden en ese sitio.
func pintura_en(_donde: Vector3) -> ShaderMaterial:
	return adornos.pintura


# ---------- Lo común ----------

func construir(con_entrada: bool) -> void:
	adornos = Decorado.new()
	adornos.name = "Decorado"
	adornos.medidas = medidas
	set_meta("decorado", adornos)
	add_child(adornos)
	Modelo.pintura = adornos.pintura
	amueblar()
	adornos.cerrar()
	puerta = Puerta.new()
	puerta.position.z = -medidas.z - Casa.PARED
	add_child(puerta)
	if con_entrada:
		entrada = Puerta.new()
		entrada.position.z = Casa.PARED
		add_child(entrada)


func letrero() -> String:
	return "Risa " + {"abelardo": "del tío Abelardo", "colmillo": "del conde Colmillo", "condesa": "de la Condesa", "evaristo": "de don Evaristo"}.get(quien, "de " + str(Marcador.QUIENES[quien][0]))


func espacio() -> AABB:
	return AABB(Vector3(-medidas.x * 0.5, 0, position.z - medidas.z), Vector3(medidas.x, medidas.y, medidas.z))


## Dónde aparece cada jugador al entrar.
func sitio(puesto: int) -> Vector3:
	return position + Vector3(-1.35 + 0.9 * puesto, 0.02, -1.7)


func poner_monstruo(figura: String, donde: Vector3, giro := 0.0) -> Muneco:
	var nuevo := Muneco.new()
	add_child(nuevo)
	nuevo.cargar(figura)
	nuevo.position = donde
	nuevo.rotation_degrees.y = giro
	return nuevo


## El tío Abelardo cuelga en todas las salas.
func colgar_cuadro(donde: Vector3, giro := 0.0, tam := 1.0) -> void:
	cuadro = poner_monstruo("abelardo", donde, giro)
	cuadro.escala = tam
	cuadro.respira = 0.0
	Casa.luz(self, donde + Vector3(sin(deg_to_rad(giro)), 1.1, cos(deg_to_rad(giro))) * 0.9, Color("ffd9a0"), 1.1, 3.2)


func quien_habla(cual: String) -> Node3D:
	return cuadro if cual == "abelardo" else (monstruo if monstruo else cuadro)


## Sitios del suelo donde cabe una persona, en cuadrícula. Se calcula una vez.
func huecos(paso := 1.2) -> Array[Vector3]:
	if _huecos.is_empty():
		var forma := PhysicsShapeQueryParameters3D.new()
		forma.shape = SphereShape3D.new()
		forma.shape.radius = 0.42
		forma.collision_mask = 1
		var espacio_fisico := get_world_3d().direct_space_state
		var columnas := floori((medidas.x - 1.2) / paso)
		for i in columnas + 1:
			var x := (i - columnas * 0.5) * paso
			for j in floori((medidas.z - 1.6) / paso) + 1:
				var punto := position + Vector3(x, 0.62, -0.9 - j * paso)
				forma.transform = Transform3D(Basis.IDENTITY, punto)
				if espacio_fisico.intersect_shape(forma, 1).is_empty():
					_huecos.append(Vector3(punto.x, 0.02, punto.z))
	return _huecos


## Pone algo que se puede usar con E. que(jugador) dice qué hace; hacer(jugador), lo hace.
func usable(punto: Vector3, que: Callable, hacer: Callable, alcance := 0.0) -> Usable:
	var nuevo := Usable.new()
	nuevo.que = que
	nuevo.hacer = hacer
	nuevo.position = punto
	nuevo.set_meta("alcance", alcance)
	add_child(nuevo)
	return nuevo


func manda() -> bool:
	return partida.manda()


func jugando() -> bool:
	return partida.fase == Partida.Fase.JUEGO and partida.reto == self


func todos(clave: String, datos: Variant = null) -> void:
	partida.contar(clave, datos)


func avisar(clave: String, datos: Variant = null) -> void:
	partida.avisar(clave, datos)


func esperar(segundos: float) -> void:
	await create_tween().tween_interval(maxf(segundos, 0.01)).finished


## Una frase entera: sigue cuando acaba.
func decir(cual: String, frase: String, segundos := 0.0) -> void:
	var dura := segundos if segundos > 0.0 else 1.3 + frase.length() * 0.052
	partida.decir(cual, frase, dura, true)
	_leyendo = create_tween()
	_leyendo.tween_interval(dura + 0.2)
	await _leyendo.finished


## Quien creó la partida ya ha leído la frase y quiere la siguiente.
func pasar_frase() -> void:
	if _leyendo and _leyendo.is_running():
		_leyendo.custom_step(60.0)


## Una frase al vuelo: no detiene nada.
func soltar(cual: String, frase: String) -> void:
	partida.decir(cual, frase, 1.4 + frase.length() * 0.05)


# ---------- Rondas: cada uno dice si acertó y se reparten los puntos ----------

func nueva_ronda() -> int:
	_ronda += 1
	_votos.clear()
	return _ronda


func votar(ronda: int, acierto: bool) -> void:
	avisar("_voto", [ronda, acierto])


## Mensaje de un jugador al jugador 1.
func recibir_aviso(id: int, clave: String, datos: Variant) -> void:
	if clave != "_voto":
		al_avisar(id, clave, datos)
	elif datos[0] == _ronda:
		_votos[id] = datos[1]
		_voto_nuevo.emit()


## Mensaje del jugador 1 a todos.
func recibir(clave: String, datos: Variant) -> void:
	if clave == "_notas":
		ensenar_notas(datos)
	else:
		al_pasar(clave, datos)


## Espera los votos de todos, con un límite. Quien no contesta, falla. A quien
## juega desde lejos le llega todo más tarde, y su respuesta también tarda más.
func esperar_votos(tope: float) -> Dictionary[int, bool]:
	var plazo := {"fin": false}
	var limite := create_tween()
	limite.tween_interval(tope + partida.retraso)
	limite.tween_callback(func() -> void:
		plazo.fin = true
		_voto_nuevo.emit())
	while not plazo.fin and not partida.jugadores().all(func(j: Jugador) -> bool: return _votos.has(j.id)):
		await _voto_nuevo
	limite.kill()
	var completos: Dictionary[int, bool] = {}
	for alguien in partida.jugadores():
		completos[alguien.id] = _votos.get(alguien.id, false)
	return completos


## Reparte la risa de una ronda. Devuelve 1 si todos aciertan, -1 si todos fallan.
## Se divide entre la raíz del número de jugadores: así cuatro no acaban cuatro
## veces antes, pero tampoco se eternizan cuando unos aciertan y otros no.
func puntuar(votos: Dictionary[int, bool]) -> int:
	if not jugando(): # se ha saltado la sala mientras se esperaban los votos
		return 0
	var bien := votos.values().count(true)
	var mal := votos.size() - bien
	var puntos := (10.0 * bien + 4.0 * mal) / sqrt(maxf(votos.size(), 1.0))
	puntos += 15.0 if mal == 0 else (12.0 if bien == 0 else 0.0)
	for id in votos:
		partida.apuntar(id, "aciertos" if votos[id] else "fallos")
	todos("_notas", votos.duplicate())
	partida.sumar(puntos * factor)
	return 1 if mal == 0 else (-1 if bien == 0 else 0)


## Un cartel sobre la cabeza de cada uno, para que se vean los fallos de todos.
func ensenar_notas(votos: Dictionary, bien := "¡Bien!", mal := "¡Uy!") -> void:
	for id: int in votos:
		var alguien := partida.jugador(id)
		if alguien:
			alguien.mostrar(bien if votos[id] else mal, Estilo.ECTO if votos[id] else Estilo.ROJO)
			if alguien.es_mio:
				Sonido.efecto("acierto" if votos[id] else "fallo", -8.0)
