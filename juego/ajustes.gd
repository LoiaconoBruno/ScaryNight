extends Node
## Preferencias de cada jugador. Se guardan en su propio navegador.

signal cambiado(clave: String)

const ARCHIVO := "user://ajustes.cfg"
const INICIALES := {
	"nombre": "",
	"musica": 0.7,
	"efectos": 0.9,
	"voces": 0.9,
	"raton": 1.0,
	"brillo": 1.0,
	"invertir": false,
	"balanceo": true,
	"sacudidas": true,
	"microfono": false,
	"graficos": 0,
}
const GRAFICOS: Array[String] = ["automáticos", "bonitos", "rápidos"]

## El juego lo activa cuando ve que este ordenador va justo.
var va_justo := false

var _valores := INICIALES.duplicate()


func _ready() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(ARCHIVO) != OK:
		return
	for clave: String in INICIALES:
		var valor: Variant = archivo.get_value("juego", clave, INICIALES[clave])
		if typeof(valor) == typeof(INICIALES[clave]):
			_valores[clave] = valor


## Con los gráficos rápidos no hay sombras y la imagen es menos fina.
func rapidos() -> bool:
	return _valores.graficos == 2 or (_valores.graficos == 0 and va_justo)


func leer(clave: String) -> Variant:
	return _valores[clave]


func poner(clave: String, valor: Variant) -> void:
	if _valores[clave] == valor:
		return
	_valores[clave] = valor
	cambiado.emit(clave)
	var archivo := ConfigFile.new()
	for otra: String in _valores:
		archivo.set_value("juego", otra, _valores[otra])
	archivo.save(ARCHIVO)
