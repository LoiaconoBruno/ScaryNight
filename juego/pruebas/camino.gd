extends RefCounted
## Por dónde cabe una persona, en cuadrícula. Los robots lo usan para no perderse en el
## ala prohibida, y sirve para comprobar que todo está al alcance de alguien.

const PASO := 0.2

var _mapa := AStarGrid2D.new()
var _vale: Dictionary[Vector2i, bool] = {}


func levantar(reto: Reto) -> void:
	var medidas := reto.medidas
	_mapa.region = Rect2i(0, 0, roundi(medidas.x / PASO) + 1, roundi((medidas.z + 1.4) / PASO) + 1)
	_mapa.cell_size = Vector2(PASO, PASO)
	_mapa.offset = Vector2(-medidas.x * 0.5, reto.position.z - medidas.z - 1.4)
	_mapa.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_mapa.update()
	var forma := PhysicsShapeQueryParameters3D.new()
	forma.shape = CapsuleShape3D.new()
	forma.shape.radius = 0.35
	forma.shape.height = 1.6
	forma.collision_mask = 1
	var espacio := reto.get_world_3d().direct_space_state
	for i in _mapa.region.size.x:
		for j in _mapa.region.size.y:
			var p := _mapa.get_point_position(Vector2i(i, j))
			forma.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, 0.9, p.y))
			_mapa.set_point_solid(Vector2i(i, j), not espacio.intersect_shape(forma, 1).is_empty())
	_vale = alcanzables(reto.position + Vector3(0, 0, -2.0))


func casilla(donde: Vector3) -> Vector2i:
	var p := ((Vector2(donde.x, donde.z) - _mapa.offset) / PASO).round()
	return Vector2i(p).clamp(Vector2i.ZERO, _mapa.region.size - Vector2i.ONE)


## La casilla más cercana a la que se puede llegar.
func libre(donde: Vector3) -> Vector2i:
	var centro := casilla(donde)
	for lejos in 12:
		for i in range(-lejos, lejos + 1):
			for j in range(-lejos, lejos + 1):
				var c := centro + Vector2i(i, j)
				if maxi(absi(i), absi(j)) == lejos and _mapa.is_in_boundsv(c) and not _mapa.is_point_solid(c) and (_vale.is_empty() or _vale.has(c)):
					return c
	return centro


func punto(c: Vector2i) -> Vector3:
	var p := _mapa.get_point_position(c)
	return Vector3(p.x, 0.0, p.y)


## Puntos por los que ir de un sitio a otro. Vacío: no se puede.
func ruta(desde: Vector3, hasta: Vector3) -> PackedVector2Array:
	return _mapa.get_point_path(libre(desde), libre(hasta))


## Cuánto hay que andar. -1: no se puede.
func distancia(desde: Vector3, hasta: Vector3) -> float:
	var puntos := ruta(desde, hasta)
	var suma := 0.0
	for i in range(1, puntos.size()):
		suma += puntos[i].distance_to(puntos[i - 1])
	return suma if puntos else -1.0


## Casillas a las que se llega andando desde un punto.
func alcanzables(desde: Vector3) -> Dictionary[Vector2i, bool]:
	var vistas: Dictionary[Vector2i, bool] = {libre(desde): true}
	var cola: Array[Vector2i] = [libre(desde)]
	while cola:
		var c: Vector2i = cola.pop_back()
		for paso: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var otra := c + paso
			if _mapa.is_in_boundsv(otra) and not vistas.has(otra) and not _mapa.is_point_solid(otra):
				vistas[otra] = true
				cola.append(otra)
	return vistas


## El mapa visto desde arriba: # pared o mueble, punto si se llega, x si es un hueco aislado.
func dibujo(desde: Vector3, marcas: Dictionary) -> String:
	var vistas := alcanzables(desde)
	var filas := PackedStringArray()
	for j in range(_mapa.region.size.y - 1, -1, -1):
		var fila := ""
		for i in _mapa.region.size.x:
			var c := Vector2i(i, j)
			fila += str(marcas[c]) if marcas.has(c) else ("#" if _mapa.is_point_solid(c) else ("·" if vistas.has(c) else "x"))
		filas.append(fila)
	return "\n".join(filas)
