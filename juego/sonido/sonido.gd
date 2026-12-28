extends Node
## Música, efectos y voces. Todo el audio es original y sale de arte/taller/sonido.

const CARPETA := "res://juego/sonido/"
const SILABAS := {"a": ["ba", "la"], "e": ["de", "se"], "i": ["gi", "ti"], "o": ["mo", "ro"], "u": ["nu", "ku"]}
## Tono y velocidad de la voz de cada personaje.
const VOCES := {
	"abelardo": [0.78, 0.115], "trasto": [1.42, 0.085], "remedios": [1.12, 0.105], "evaristo": [0.92, 0.1],
	"colmillo": [0.7, 0.13], "paquito": [0.6, 0.12], "condesa": [0.98, 0.15], "telefono": [1.5, 0.09],
	"beto": [0.95, 0.1], "vane": [1.5, 0.08], "pura": [1.3, 0.1], "ramirez": [0.82, 0.105], "sapo": [0.55, 0.12],
}

var _musicas: Array[AudioStreamPlayer] = []
var _turno := 0
var _sonando := ""
var _cache: Dictionary[String, AudioStream] = {}
var _habla := 0
## Último punto de la música que se ha oído, y cuándo.
var _oido := 0.0
var _oido_en := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Musica", "Efectos", "Voces"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		_volumen(bus)
	for i in 2:
		var altavoz := AudioStreamPlayer.new()
		altavoz.bus = "Musica"
		add_child(altavoz)
		_musicas.append(altavoz)
	Ajustes.cambiado.connect(func(clave: String) -> void:
		if clave in ["musica", "efectos", "voces"]:
			_volumen(clave.capitalize()))


func _volumen(bus: String) -> void:
	var valor: float = Ajustes.leer(bus.to_lower())
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(i, valor <= 0.01)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(valor, 0.01)))


func _cargar(nombre: String) -> AudioStream:
	if not _cache.has(nombre):
		var ruta := CARPETA + nombre + ".wav"
		_cache[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _cache[nombre]


## Deja listos unos cuantos sonidos: el navegador los prepara enteros la primera vez
## que suenan, y con una canción larga eso es un tirón. Los reparte en «total» tandas.
func preparar(tanda: int, total: int) -> void:
	var nombres := Array(ResourceLoader.list_directory(CARPETA)).filter(func(cual: String) -> bool: return cual.ends_with(".wav"))
	for i in range(tanda, nombres.size(), total):
		var sonido := _cargar(nombres[i].get_basename())
		if sonido and sonido.can_be_sampled() and not AudioServer.is_stream_registered_as_sample(sonido):
			AudioServer.register_stream_as_sample(sonido)


## Cambia de música con un fundido. Vacío: silencio.
func musica(nombre: String, fundido := 1.2, volumen_db := 0.0, desde := 0.0) -> void:
	if nombre == _sonando and fundido > 0.0:
		return
	_sonando = nombre
	var sale := _musicas[_turno]
	_turno = 1 - _turno
	var entra := _musicas[_turno]
	if sale.playing:
		var apaga := Relevo.paso(self, sale)
		apaga.tween_property(sale, "volume_db", -50.0, fundido)
		apaga.tween_callback(sale.stop)
	# Puede que este altavoz aún se estuviera apagando: con el relevo, deja de hacerlo.
	var enciende := Relevo.paso(self, entra)
	entra.stop()
	entra.stream = _cargar(nombre) if nombre else null
	if entra.stream:
		entra.volume_db = volumen_db if fundido < 0.1 else -30.0
		entra.play(desde)
	enciende.tween_property(entra, "volume_db", volumen_db, fundido)


## Ajusta un reloj a la música que suena. Si no hay audio, el reloj va por su cuenta.
func al_compas(nombre: String, reloj: float) -> float:
	var altavoz := _musicas[_turno]
	if nombre != _sonando or not altavoz.playing or not is_equal_approx(Engine.time_scale, 1.0):
		return reloj
	var punto := altavoz.get_playback_position()
	var ahora := Time.get_ticks_msec()
	if punto != _oido:
		_oido = punto
		_oido_en = ahora
	elif ahora - _oido_en > 400:
		return reloj # la música se ha quedado clavada: que no arrastre al reto
	var oido := punto + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	var error := oido - reloj
	if oido < 0.3:
		return reloj
	return reloj + error * (1.0 if absf(error) > 0.15 else 0.06)


func efecto(nombre: String, volumen_db := 0.0, tono := 1.0, bus := "Efectos") -> void:
	var sonido := _cargar(nombre)
	if not sonido:
		return
	var altavoz := AudioStreamPlayer.new()
	altavoz.stream = sonido
	altavoz.volume_db = volumen_db
	altavoz.pitch_scale = tono
	altavoz.bus = bus
	altavoz.finished.connect(altavoz.queue_free)
	add_child(altavoz)
	altavoz.play()


## Efecto que se oye desde un punto de la casa.
func en(nodo: Node3D, nombre: String, volumen_db := 0.0, tono := 1.0, bus := "Efectos") -> void:
	var sonido := _cargar(nombre)
	if not sonido or not is_instance_valid(nodo) or not nodo.is_inside_tree():
		return
	var altavoz := AudioStreamPlayer3D.new()
	altavoz.stream = sonido
	altavoz.volume_db = volumen_db
	altavoz.pitch_scale = tono
	altavoz.bus = bus
	altavoz.unit_size = 7.0
	altavoz.max_distance = 45.0
	altavoz.finished.connect(altavoz.queue_free)
	nodo.add_child(altavoz)
	altavoz.play()


## Habla inventada: una sílaba por cada vocal del texto.
func hablar(quien: String, texto: String, nodo: Node3D) -> void:
	_habla += 1
	var turno := _habla
	var voz: Array = VOCES.get(quien, [1.0, 0.1])
	for letra in texto.to_lower():
		if turno != _habla or not is_instance_valid(nodo):
			return
		if letra in ".,;:!?…":
			await get_tree().create_timer(voz[1] * 1.6).timeout
			continue
		var vocal := "aeiou"["áéíóú".find(letra)] if letra in "áéíóú" else letra
		if SILABAS.has(vocal):
			en(nodo, "voz_" + SILABAS[vocal].pick_random(), -1.0, voz[0] * randf_range(0.93, 1.09), "Voces")
			await get_tree().create_timer(voz[1]).timeout


func callar() -> void:
	_habla += 1
