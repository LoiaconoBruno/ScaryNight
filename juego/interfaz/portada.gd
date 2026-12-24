class_name Portada
extends Node3D
## El fondo del menú: el vestíbulo, con las cuatro visitas y el tío Abelardo.

var _camara: Camera3D
var _t := 0.0


func _ready() -> void:
	name = "Portada"
	var mundo := WorldEnvironment.new()
	mundo.environment = Environment.new()
	mundo.environment.background_mode = Environment.BG_COLOR
	mundo.environment.background_color = Color("150b20")
	mundo.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mundo.environment.ambient_light_color = Color("7d62a8")
	mundo.environment.ambient_light_energy = 0.7
	mundo.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	mundo.environment.tonemap_white = 1.8 # que la luz no queme las caras
	add_child(mundo)
	var sala: Reto = load("res://juego/retos/vestibulo.gd").new()
	add_child(sala)
	sala.construir(true)
	sala.entrada.poner(false)
	sala.cuadro.position = Vector3(2.25, 1.55, -10.9)
	sala.cuadro.escala = 1.1
	sala.media_luz()
	var gente := [["beto", Vector3(0.15, 0, -5.6), -8.0, Muneco.Pose.NINGUNA, true], ["vane", Vector3(1.25, 0, -5.9), -22.0, Muneco.Pose.DIVA, false], ["pura", Vector3(2.15, 0, -5.2), -30.0, Muneco.Pose.NINGUNA, false], ["ramirez", Vector3(3.0, 0, -5.8), -34.0, Muneco.Pose.TERROR, false]]
	for uno: Array in gente:
		var figura := Muneco.new()
		add_child(figura)
		figura.cargar(uno[0])
		figura.position = uno[1]
		figura.rotation_degrees.y = uno[2]
		figura.pose = uno[3]
		figura.lleva_pizza = uno[4]
		if uno[4]:
			var caja := Modelo.traer("pizza_cerrada")
			figura.add_child(caja)
			caja.position = Vector3(0, 1.02, 0.5)
	# Sin sombra: la del suelo ya la hace la lámpara, y así las caras quedan suaves.
	Casa.foco(self, Vector3(-1.4, 2.6, -1.0), Vector3(1.7, 0.9, -5.8), Color("ffe2c4"), 3.4, 11.0, 38.0)
	Casa.luz(self, Vector3(4.4, 2.4, -8.0), Color("9a7dff"), 2.0, 6.0)
	_camara = Camera3D.new()
	_camara.fov = 46.0
	add_child(_camara)
	_camara.make_current()


func _process(delta: float) -> void:
	_t += delta
	Casa.apuntar(_camara, Vector3(-0.3 + sin(_t * 0.23) * 0.16, 1.62 + sin(_t * 0.31) * 0.05, -0.75), Vector3(0.35, 1.28, -5.8))
