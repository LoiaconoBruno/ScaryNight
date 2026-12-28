class_name ParSala
extends MultiplayerPeerExtension
## Une a los jugadores de una partida a través de servidor/servidor.mjs.
##
## Quien crea la partida es el jugador 1 y lleva las reglas. Los demás reciben
## números que no se repiten. Los avisos del servidor llegan como texto y los
## mensajes del juego, como datos: 4 bytes con el destinatario y el contenido.

## Ya estamos en la partida. Se emite antes que ningún peer_connected.
signal dentro

const MAX_BUFER := 1 << 21

var codigo := ""
## La versión del juego que entrega ahora el servidor.
var version := ""
## Por qué se cerró: "no-existe", "llena", "se-fue-quien-la-creo" o vacío.
var motivo := ""
## Número de jugador → puesto (0 a 3), que decide el personaje.
var puestos: Dictionary[int, int] = {}

var _socket := WebSocketPeer.new()
var _estado := MultiplayerPeer.CONNECTION_DISCONNECTED
var _id := 0
var _destino := 0
var _canal := 0
var _modo := MultiplayerPeer.TRANSFER_MODE_RELIABLE
var _rechaza := false
var _paquetes: Array[PackedByteArray] = []
var _remitentes: Array[int] = []


func conectar(url: String) -> Error:
	_socket.inbound_buffer_size = MAX_BUFER
	_socket.outbound_buffer_size = MAX_BUFER
	_socket.max_queued_packets = 16384
	var error := _socket.connect_to_url(url)
	if error == OK:
		_estado = MultiplayerPeer.CONNECTION_CONNECTING
	return error


func _poll() -> void:
	if _estado == MultiplayerPeer.CONNECTION_DISCONNECTED:
		return
	_socket.poll()
	while _socket.get_available_packet_count() > 0:
		var datos := _socket.get_packet()
		if _socket.was_string_packet():
			_aviso(datos.get_string_from_utf8())
		elif datos.size() > 4:
			_remitentes.append(datos.decode_s32(0))
			_paquetes.append(datos.slice(4))
	if _socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		_estado = MultiplayerPeer.CONNECTION_DISCONNECTED


func _aviso(texto: String) -> void:
	var aviso: Variant = JSON.parse_string(texto)
	if not aviso is Dictionary:
		return
	match aviso.get("t"):
		"dentro":
			codigo = str(aviso.codigo)
			version = str(aviso.get("version", ""))
			_id = int(aviso.id)
			puestos[_id] = int(aviso.puesto)
			for otro in aviso.otros:
				puestos[int(otro.id)] = int(otro.puesto)
			_estado = MultiplayerPeer.CONNECTION_CONNECTED
			dentro.emit()
			for otro in aviso.otros:
				peer_connected.emit(int(otro.id))
		"entra":
			puestos[int(aviso.id)] = int(aviso.puesto)
			peer_connected.emit(int(aviso.id))
		"sale":
			_olvidar(int(aviso.id))
		"error", "fin":
			motivo = str(aviso.get("motivo", ""))


# Los mensajes de quien ya se fue se descartan: el juego no sabría a quién atribuirlos.
func _olvidar(quien: int) -> void:
	for i in range(_paquetes.size() - 1, -1, -1):
		if _remitentes[i] == quien:
			_remitentes.remove_at(i)
			_paquetes.remove_at(i)
	peer_disconnected.emit(quien)
	puestos.erase(quien)


func _get_packet_script() -> PackedByteArray:
	_remitentes.pop_front()
	return _paquetes.pop_front()


func _put_packet_script(datos: PackedByteArray) -> Error:
	var mensaje := PackedByteArray()
	mensaje.resize(4)
	mensaje.encode_s32(0, _destino)
	mensaje.append_array(datos)
	return _socket.send(mensaje)


func _close() -> void:
	_socket.close()
	_estado = MultiplayerPeer.CONNECTION_DISCONNECTED


func _get_available_packet_count() -> int: return _paquetes.size()
func _get_packet_peer() -> int: return _remitentes[0] if _remitentes else 0
func _get_packet_channel() -> int: return 0
func _get_packet_mode() -> MultiplayerPeer.TransferMode: return MultiplayerPeer.TRANSFER_MODE_RELIABLE
func _get_max_packet_size() -> int: return 60000
func _get_connection_status() -> MultiplayerPeer.ConnectionStatus: return _estado
func _get_unique_id() -> int: return _id
func _is_server() -> bool: return _id == 1
func _is_server_relay_supported() -> bool: return false
func _set_target_peer(destino: int) -> void: _destino = destino
func _set_transfer_channel(canal: int) -> void: _canal = canal
func _get_transfer_channel() -> int: return _canal
func _set_transfer_mode(modo: MultiplayerPeer.TransferMode) -> void: _modo = modo
func _get_transfer_mode() -> MultiplayerPeer.TransferMode: return _modo
func _set_refuse_new_connections(rechaza: bool) -> void: _rechaza = rechaza
func _is_refusing_new_connections() -> bool: return _rechaza
func _disconnect_peer(_quien: int, _a_la_fuerza: bool) -> void: pass
