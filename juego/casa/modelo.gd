class_name Modelo
## Trae las figuras y los muebles que se modelan en arte/taller.

const CARPETA := "res://juego/modelos/"

static var _escenas: Dictionary[String, PackedScene] = {}


static func hay(nombre: String) -> bool:
	return ResourceLoader.exists(CARPETA + nombre + ".glb")


static func traer(nombre: String) -> Node3D:
	if not hay(nombre):
		push_warning("Falta el modelo " + nombre)
		return Node3D.new()
	if _escenas.has(nombre):
		return _escenas[nombre].instantiate()
	_escenas[nombre] = load(CARPETA + nombre + ".glb")
	var nodo: Node3D = _escenas[nombre].instantiate()
	# Los colores van pintados en cada punto de la malla, sin texturas.
	for malla in mallas(nodo):
		for i in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(i) as BaseMaterial3D
			material.vertex_color_use_as_albedo = true
			material.vertex_color_is_srgb = true
	return nodo


static func mallas(nodo: Node) -> Array[MeshInstance3D]:
	var lista: Array[MeshInstance3D] = []
	lista.assign(nodo.find_children("*", "MeshInstance3D", true, false))
	return lista


## Caja que ocupa el modelo, en sus propias medidas.
static func medida(nodo: Node3D) -> AABB:
	var caja := AABB()
	for malla in mallas(nodo):
		caja = malla.get_aabb() if caja.size == Vector3.ZERO else caja.merge(malla.get_aabb())
	return caja
