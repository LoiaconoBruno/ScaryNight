class_name Halos
extends MultiMeshInstance3D
## Los resplandores de una sala: todas sus llamas en un solo dibujo.

static var _mancha: QuadMesh

var _sitios: Array[Vector3] = []
var _tonos: Array[Color] = []
var _tamanos: Array[float] = []


static func _hoja() -> QuadMesh:
	if not _mancha:
		_mancha = QuadMesh.new()
		_mancha.size = Vector2.ONE
	return _mancha


static func pintura(tiembla: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/halo.gdshader")
	material.set_shader_parameter("tiembla", tiembla)
	return material


## Un resplandor suelto, para lo que se mueve.
static func uno(tono: Color, tam: float, tiembla := 0.0) -> MultiMeshInstance3D:
	var nuevo := Halos.new()
	nuevo.poner(Vector3.ZERO, tono, tam)
	nuevo.cerrar(tiembla)
	return nuevo


## Un cono abierto que avanza hacia -Z. UV.y dice cuánto se aleja de la boca.
static func cono(boca: float, final: float, largo: float, lados := 28, tramos := 5) -> ArrayMesh:
	var puntos := PackedVector3Array()
	var normales := PackedVector3Array()
	var uves := PackedVector2Array()
	var indices := PackedInt32Array()
	var cae := (final - boca) / largo
	for j in tramos + 1:
		var t := j / float(tramos)
		for i in lados + 1:
			var a := TAU * i / lados
			var r := lerpf(boca, final, t)
			puntos.append(Vector3(cos(a) * r, sin(a) * r, -t * largo))
			normales.append(Vector3(cos(a), sin(a), cae).normalized())
			uves.append(Vector2(i / float(lados), t))
	for j in tramos:
		for i in lados:
			var a := j * (lados + 1) + i
			var b := a + lados + 1
			indices.append_array([a, b, a + 1, a + 1, b, b + 1])
	var datos: Array = []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = puntos
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_TEX_UV] = uves
	datos[Mesh.ARRAY_INDEX] = indices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	return malla


func poner(donde: Vector3, tono: Color, tam: float) -> void:
	_sitios.append(donde)
	_tonos.append(tono)
	_tamanos.append(tam)


func cuantos() -> int:
	return _sitios.size()


func cerrar(tiembla := 1.0) -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var varias := MultiMesh.new()
	varias.transform_format = MultiMesh.TRANSFORM_3D
	varias.use_colors = true
	varias.mesh = _hoja()
	varias.instance_count = _sitios.size()
	for i in _sitios.size():
		varias.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * _tamanos[i]), _sitios[i]))
		varias.set_instance_color(i, _tonos[i])
	multimesh = varias
	material_override = pintura(tiembla)


## De 0 (apagados) a 1.
func avivar(cuanto: float) -> void:
	(material_override as ShaderMaterial).set_shader_parameter("viva", cuanto)
