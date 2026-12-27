class_name Modelo
## Trae las figuras y los muebles que se modelan en arte/taller.

const CARPETA := "res://juego/modelos/"

## La pintura de la sala que se está levantando: sabe dónde arden sus velas.
static var pintura: ShaderMaterial

static var _escenas: Dictionary[String, PackedScene] = {}
static var _lisa: ShaderMaterial


static func hay(nombre: String) -> bool:
	return ResourceLoader.exists(CARPETA + nombre + ".glb")


static func nueva_pintura() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/adorno.gdshader")
	return material


static func traer(nombre: String) -> Node3D:
	if not hay(nombre):
		push_warning("Falta el modelo " + nombre)
		return Node3D.new()
	if not _escenas.has(nombre):
		_escenas[nombre] = load(CARPETA + nombre + ".glb")
	var nodo: Node3D = _escenas[nombre].instantiate()
	if not _lisa:
		_lisa = nueva_pintura()
	vestir(nodo, pintura if pintura else _lisa)
	return nodo


## Casi todo va en una pieza con el color pintado en cada punto. Lo transparente y lo
## que se tiñe aparte conserva su material.
static func vestir(nodo: Node, con: ShaderMaterial) -> void:
	for malla in mallas(nodo):
		for i in malla.mesh.get_surface_count():
			var material := malla.mesh.surface_get_material(i) as BaseMaterial3D
			if not material:
				continue
			if material.resource_name == "todo":
				malla.set_surface_override_material(i, con)
			else:
				material.vertex_color_use_as_albedo = true
				material.vertex_color_is_srgb = true


## La malla suelta de un mueble, para repetirlo muchas veces.
static func malla_de(nombre: String) -> Mesh:
	var nodo := traer(nombre)
	var lista := mallas(nodo)
	var malla: Mesh = lista[0].mesh if lista else null
	nodo.free()
	return malla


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
