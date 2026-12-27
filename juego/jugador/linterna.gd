class_name Linterna
extends Node3D
## La linterna que lleva un personaje en la mano: el aparato, su luz y el haz que
## se ve desde fuera. Alumbra hacia su -Z.

const LARGO := 5.0
const ANGULO := 25.0
const TONO := Color("fff0c9")

static var _cono: ArrayMesh

var luz := SpotLight3D.new()
var _haz := MeshInstance3D.new()
var _alcanza := 1.0


func _ready() -> void:
	var aparato := Modelo.traer("linterna")
	aparato.scale = Vector3(1, 1, 1.15)
	add_child(aparato)
	luz.light_color = TONO
	luz.light_energy = 2.3
	luz.spot_range = 11.0
	luz.spot_angle = 27.0
	luz.spot_angle_attenuation = 0.7
	luz.position.z = -0.2
	add_child(luz)
	_haz.mesh = _hacer_cono()
	var aire := ShaderMaterial.new()
	aire.shader = preload("res://juego/casa/haz.gdshader")
	aire.set_shader_parameter("tono", TONO)
	aire.set_shader_parameter("fuerza", 0.2)
	_haz.material_override = aire
	_haz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_haz.position.z = -0.16
	add_child(_haz)
	var brillo := Halos.uno(TONO, 0.34)
	brillo.position.z = -0.23
	add_child(brillo)


## La luz de mi propia linterna, vista desde mis ojos. Con menos margen en las sombras,
## las paredes y las copas de los árboles salen a rayas.
static func foco() -> SpotLight3D:
	var luz_mia := SpotLight3D.new()
	luz_mia.light_color = TONO
	luz_mia.light_energy = 2.1
	luz_mia.spot_range = 13.0
	luz_mia.spot_angle = 27.0
	luz_mia.spot_attenuation = 0.4 # pareja: ni quema las caras de cerca ni se pierde de lejos
	luz_mia.spot_angle_attenuation = 0.7
	luz_mia.shadow_bias = 0.3
	luz_mia.shadow_normal_bias = 2.5
	luz_mia.shadow_blur = 1.2
	luz_mia.shadow_enabled = not Ajustes.rapidos()
	luz_mia.add_to_group("sombras")
	luz_mia.position = Vector3(0.22, -0.16, -0.1)
	return luz_mia


# El haz se queda corto al llegar a una pared, para no asomar por el otro lado.
func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var desde := global_position
	var hacia := desde - global_basis.z.normalized() * LARGO
	var choque := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hacia, 1))
	var cuanto := desde.distance_to(choque.position) / LARGO if choque else 1.0
	_alcanza = lerpf(_alcanza, clampf(cuanto * 1.15, 0.12, 1.0), 1.0 - exp(-12.0 * delta))
	_haz.scale = Vector3.ONE * _alcanza


static func _hacer_cono() -> ArrayMesh:
	if not _cono:
		_cono = Halos.cono(0.045, tan(deg_to_rad(ANGULO)) * LARGO * 0.8, LARGO)
	return _cono
