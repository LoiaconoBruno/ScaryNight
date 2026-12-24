extends OmniLight3D
## Luz de vela: tiembla y a veces casi se apaga.

var fuerza := 1.0
## De 0 (apagada) a 1. Los sustos la bajan de golpe.
var viva := 1.0
var _t := randf() * 50.0


func _process(delta: float) -> void:
	_t += delta
	var tiembla := 0.86 + 0.1 * sin(_t * 9.0) * sin(_t * 5.3 + 1.0) + 0.07 * sin(_t * 23.0)
	light_energy = fuerza * tiembla * viva
