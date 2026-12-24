extends Node
## Crear una partida, unirse a otra o jugar en solitario.

signal entrado
## La partida se acabó o no se pudo entrar. El texto ya se puede enseñar.
signal salido(texto: String)

## Vacío: el servidor está en la misma dirección que la página del juego.
const SERVIDOR := ""
const SERVIDOR_LOCAL := "ws://127.0.0.1:8140"
const LARGO_CODIGO := 4

const MOTIVOS := {
	"no-existe": "No hay ninguna partida con ese código.",
	"llena": "Esa partida ya está completa: caben cuatro.",
	"se-fue-quien-la-creo": "Quien creó la partida se ha ido, y la casa se ha ido detrás.",
	"repleto": "La mansión está a reventar. Prueba dentro de un rato.",
	"despacio": "Has llamado muchas veces seguidas. Espera un minuto.",
	"obras": "La mansión está de obras. Vuelve a entrar en un minuto.",
}
## En internet, el servidor se duerme si nadie juega y tarda un minuto en despertar.
const PACIENCIA := 100.0
const CADA_INTENTO := 3.0

var codigo := ""
## Código de la partida de la que me sacó un corte, para poder volver.
var perdida := ""
var en_solitario := false
var _par: ParSala
var _ruta := ""
var _hasta := 0


func _ready() -> void:
	multiplayer.connection_failed.connect(_al_fallar)
	multiplayer.server_disconnected.connect(_al_cortarse)


func crear() -> void:
	_llamar("/partida")


func unirse(cual: String) -> void:
	_llamar("/partida/" + cual.strip_edges().to_upper().uri_encode())


## Sin conexión: el jugador 1 está solo y también lleva las reglas.
func solo() -> void:
	_par = null
	_ruta = ""
	codigo = ""
	perdida = ""
	en_solitario = true
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	entrado.emit()


func salir() -> void:
	if _par:
		_par.close()
	_soltar()


func jugando() -> bool:
	return en_solitario or (_par != null and codigo != "")


## Puesto de cada jugador, del 0 al 3. También decide su personaje.
func puesto(id: int) -> int:
	return _par.puestos.get(id, 0) if _par else 0


## Dirección para entrar directamente en esta partida, o vacío fuera del navegador.
func enlace() -> String:
	if codigo == "" or not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("location.origin + location.pathname", true)) + "?sala=" + codigo


## Código que venía en el enlace con el que se abrió la página.
func codigo_del_enlace() -> String:
	if not OS.has_feature("web"):
		return ""
	var valor = JavaScriptBridge.eval("new URLSearchParams(location.search).get('sala') || ''", true)
	return str(valor).to_upper().left(LARGO_CODIGO) if valor else ""


func _llamar(ruta: String) -> void:
	salir()
	perdida = ""
	_ruta = ruta
	_hasta = Time.get_ticks_msec() + (int(PACIENCIA * 1000.0) if _alojado() else 0)
	_conectar()


func _conectar() -> void:
	_par = ParSala.new()
	_par.dentro.connect(_al_entrar)
	if _par.conectar(_servidor() + _ruta) == OK:
		multiplayer.multiplayer_peer = _par
	else:
		_soltar()
		salido.emit("No se pudo abrir la conexión.")


func _servidor() -> String:
	if SERVIDOR != "":
		return SERVIDOR
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("(location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host", true))
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--servidor="):
			return argumento.trim_prefix("--servidor=")
	return SERVIDOR_LOCAL


## El juego está en internet, y no en este ordenador.
func _alojado() -> bool:
	return OS.has_feature("web") and str(JavaScriptBridge.eval("location.protocol", true)) == "https:"


func _al_entrar() -> void:
	codigo = _par.codigo
	_seguir_tapado(true)
	entrado.emit()


func _al_fallar() -> void:
	var motivo := _par.motivo if _par else ""
	var ruta := _ruta
	_soltar()
	if motivo == "" and Time.get_ticks_msec() < _hasta:
		_ruta = ruta
		await get_tree().create_timer(CADA_INTENTO, true, false, true).timeout
		if _ruta == ruta and not _par: # nadie ha cancelado mientras tanto
			_conectar()
		return
	salido.emit(MOTIVOS.get(motivo, "La mansión no contesta. Comprueba tu conexión y prueba otra vez." if _alojado() else "No encuentro el servidor del juego. ¿Está abierto?"))


func _al_cortarse() -> void:
	var motivo := _par.motivo if _par else ""
	var volver := codigo if motivo == "" and multiplayer.get_unique_id() != 1 else ""
	_soltar()
	perdida = volver
	salido.emit(MOTIVOS.get(motivo, "Se ha cortado la conexión con la partida."))


# Con amigos dentro, la página sigue en marcha aunque la tape otra ventana.
func _seguir_tapado(si: bool) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.SIGUE = %s" % si)


func _soltar() -> void:
	_par = null
	_ruta = ""
	_seguir_tapado(false)
	codigo = ""
	en_solitario = false
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
