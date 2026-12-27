class_name Obra
## Junta molduras, vigas, marcos y tablones del mismo material en una sola malla.
## Así una sala con cien piezas de carpintería se dibuja de una vez.

## Siluetas de moldura: cuánto sale de la pared y a qué altura, de abajo arriba.
const CORNISA: PackedVector2Array = [Vector2(0, -0.36), Vector2(0.035, -0.34), Vector2(0.035, -0.29), Vector2(0.06, -0.27), Vector2(0.075, -0.22), Vector2(0.11, -0.16), Vector2(0.17, -0.12), Vector2(0.19, -0.1), Vector2(0.19, -0.05), Vector2(0.23, -0.035), Vector2(0.23, 0)]
const RODAPIE: PackedVector2Array = [Vector2(0.055, 0), Vector2(0.055, 0.13), Vector2(0.04, 0.16), Vector2(0.022, 0.175), Vector2(0.018, 0.2), Vector2(0, 0.2)]
const LISTON: PackedVector2Array = [Vector2(0, -0.055), Vector2(0.03, -0.045), Vector2(0.036, -0.015), Vector2(0.065, 0.0), Vector2(0.065, 0.028), Vector2(0.03, 0.045), Vector2(0, 0.05)]
## Para barridos: hacia fuera del hueco y hacia la habitación.
const MARCO: PackedVector2Array = [Vector2(-0.02, 0), Vector2(-0.02, 0.05), Vector2(0.0, 0.075), Vector2(0.03, 0.08), Vector2(0.05, 0.055), Vector2(0.08, 0.055), Vector2(0.1, 0.1), Vector2(0.13, 0.11), Vector2(0.155, 0.08), Vector2(0.16, 0)]
## Por debajo de un arco: hacia dentro y de lado a lado.
const ARCO: PackedVector2Array = [Vector2(0.02, -0.2), Vector2(-0.13, -0.2), Vector2(-0.16, -0.17), Vector2(-0.16, -0.12), Vector2(-0.24, -0.09), Vector2(-0.24, 0.09), Vector2(-0.16, 0.12), Vector2(-0.16, 0.17), Vector2(-0.13, 0.2), Vector2(0.02, 0.2)]
const LISTONCILLO: PackedVector2Array = [Vector2(-0.022, 0), Vector2(-0.014, 0.045), Vector2(0.014, 0.045), Vector2(0.022, 0)]

static var _lados: PackedVector3Array
static var _ejes: PackedInt32Array
static var _caras: PackedVector3Array

var _telas: Dictionary[Material, Array] = {}
var _panos: Dictionary[Material, Array] = {}


func _tela(material: Material) -> Array:
	if not _telas.has(material):
		_telas[material] = [PackedVector3Array(), PackedVector3Array()]
	return _telas[material]


# La plantilla de una caja con los cantos matados: 44 triángulos.
static func _plantilla() -> void:
	var ejes := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var pone := func(esquinas: Array, normal: Vector3) -> void:
		# esquinas: [signos, eje entero]. Se ordenan para que miren hacia fuera.
		for t in range(1, esquinas.size() - 1):
			var tres := [esquinas[0], esquinas[t], esquinas[t + 1]]
			var p: Array = tres.map(func(e: Array) -> Vector3:
				var v: Vector3 = e[0] * 0.8
				v[e[1]] = e[0][e[1]]
				return v)
			if (p[1] - p[0]).cross(p[2] - p[0]).dot(normal) > 0.0:
				tres = [tres[0], tres[2], tres[1]]
			for e: Array in tres:
				_lados.append(e[0])
				_ejes.append(e[1])
				_caras.append(normal)
	for k in 3:
		var a: Vector3 = ejes[(k + 1) % 3]
		var b: Vector3 = ejes[(k + 2) % 3]
		for s: float in [-1.0, 1.0]:
			var n: Vector3 = ejes[k] * s
			pone.call([[n - a - b, k], [n + a - b, k], [n + a + b, k], [n - a + b, k]], n)
			for t: float in [-1.0, 1.0]: # el canto entre esta cara y la siguiente
				var m: Vector3 = a * t
				pone.call([[n + m - b, k], [n + m + b, k], [n + m + b, (k + 1) % 3], [n + m - b, (k + 1) % 3]], (n + m).normalized())
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var q := Vector3(x, y, z)
				pone.call([[q, 0], [q, 1], [q, 2]], q.normalized())


func caja(centro: Vector3, tam: Vector3, material: Material, giro := Basis.IDENTITY, bisel := 0.014) -> void:
	if _lados.is_empty():
		_plantilla()
	var tela := _tela(material)
	var medio := tam * 0.5
	var corto := medio - Vector3.ONE * minf(bisel, minf(medio.x, minf(medio.y, medio.z)) * 0.6)
	var puntos := PackedVector3Array()
	var normales := PackedVector3Array()
	puntos.resize(_lados.size())
	normales.resize(_lados.size())
	for i in _lados.size():
		var p := _lados[i] * corto
		var eje := _ejes[i]
		p[eje] = _lados[i][eje] * medio[eje]
		puntos[i] = centro + giro * p
		normales[i] = giro * _caras[i]
	tela[0].append_array(puntos)
	tela[1].append_array(normales)


func _cara(tela: Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	if (b - a).cross(c - a).dot(normal) > 0.0:
		var cambia := b
		b = d
		d = cambia
	tela[0].append_array(PackedVector3Array([a, b, c, a, c, d]))
	tela[1].append_array(PackedVector3Array([normal, normal, normal, normal, normal, normal]))


## Una moldura recta pegada a la pared. fuera: hacia dónde sale.
func perfil(silueta: PackedVector2Array, desde: Vector3, hasta: Vector3, fuera: Vector3, material: Material) -> void:
	var tela := _tela(material)
	for i in silueta.size() - 1:
		var p := silueta[i]
		var q := silueta[i + 1]
		var a := fuera * p.x + Vector3.UP * p.y
		var b := fuera * q.x + Vector3.UP * q.y
		var normal := (fuera * (q.y - p.y) - Vector3.UP * (q.x - p.x)).normalized()
		_cara(tela, desde + a, hasta + a, hasta + b, desde + b, normal)


## Un marco: la silueta recorre un camino plano. base: dónde está el plano; su Z sale de la pared.
func barrido(camino: PackedVector2Array, silueta: PackedVector2Array, base: Transform3D, material: Material, cerrado := false, gordo := 1.0) -> void:
	var tela := _tela(material)
	var n := camino.size()
	var fuera: Array[Vector2] = []
	for i in n:
		var antes := (camino[i] - camino[(i - 1 + n) % n]).normalized() if cerrado or i > 0 else Vector2.ZERO
		var despues := (camino[(i + 1) % n] - camino[i]).normalized() if cerrado or i < n - 1 else Vector2.ZERO
		var lado := (antes + despues).normalized().orthogonal()
		var recto := (despues if despues != Vector2.ZERO else antes).orthogonal()
		fuera.append(lado / maxf(lado.dot(recto), 0.5))
	for i in (n if cerrado else n - 1):
		var k := (i + 1) % n
		for j in silueta.size() - 1:
			var s := silueta[j] * gordo
			var t := silueta[j + 1] * gordo
			var a := camino[i] + fuera[i] * s.x
			var b := camino[k] + fuera[k] * s.x
			var c := camino[k] + fuera[k] * t.x
			var d := camino[i] + fuera[i] * t.x
			var sale := (fuera[i] + fuera[k]).normalized()
			var normal := Vector3(sale.x * (s.y - t.y), sale.y * (s.y - t.y), t.x - s.x).normalized()
			_cara(tela, base * Vector3(a.x, a.y, s.y), base * Vector3(b.x, b.y, s.y), base * Vector3(c.x, c.y, t.y), base * Vector3(d.x, d.y, t.y), (base.basis * normal).normalized())


## El contorno de un arco apuntado, de la base izquierda a la derecha.
static func ojiva(ancho: float, alto: float, tramos := 9) -> PackedVector2Array:
	var camino := PackedVector2Array([Vector2(-ancho * 0.5, 0)])
	var hombro := alto - ancho * 0.866
	for i in tramos + 1:
		var a := PI / 3.0 * i / tramos
		camino.append(Vector2(ancho * 0.5 - cos(a) * ancho, hombro + sin(a) * ancho))
	for i in range(tramos - 1, -1, -1):
		var a := PI / 3.0 * i / tramos
		camino.append(Vector2(-ancho * 0.5 + cos(a) * ancho, hombro + sin(a) * ancho))
	camino.append(Vector2(ancho * 0.5, 0))
	return camino


## Un arco de medio punto, de la base izquierda a la derecha.
static func medio_punto(ancho: float, alto: float, tramos := 16) -> PackedVector2Array:
	var camino := PackedVector2Array([Vector2(-ancho * 0.5, 0)])
	for i in tramos + 1:
		var a := PI - PI * i / tramos
		camino.append(Vector2(cos(a) * ancho * 0.5, alto - ancho * 0.5 + sin(a) * ancho * 0.5))
	camino.append(Vector2(ancho * 0.5, 0))
	return camino


static func ovalo(ancho: float, alto: float, tramos := 28) -> PackedVector2Array:
	var camino := PackedVector2Array()
	for i in tramos:
		var a := -TAU * i / tramos
		camino.append(Vector2(cos(a) * ancho * 0.5, alto * 0.5 + sin(a) * alto * 0.5))
	return camino


static func rectangulo(ancho: float, alto: float) -> PackedVector2Array:
	return [Vector2(-ancho * 0.5, 0), Vector2(-ancho * 0.5, alto), Vector2(ancho * 0.5, alto), Vector2(ancho * 0.5, 0)]


## Una rejilla de puntos hecha tela. puntos: filas de arriba abajo; uves: iguales.
func pano(puntos: Array[PackedVector3Array], uves: Array[PackedVector2Array], material: Material) -> void:
	if not _panos.has(material):
		_panos[material] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedInt32Array()]
	var tela: Array = _panos[material]
	var de: int = tela[0].size()
	var filas := puntos.size()
	var ancho := puntos[0].size()
	for f in filas:
		for i in ancho:
			var lado := puntos[f][mini(i + 1, ancho - 1)] - puntos[f][maxi(i - 1, 0)]
			var baja := puntos[mini(f + 1, filas - 1)][i] - puntos[maxi(f - 1, 0)][i]
			tela[0].append(puntos[f][i])
			tela[1].append(baja.cross(lado).normalized())
			tela[2].append(uves[f][i])
			if f < filas - 1 and i < ancho - 1:
				var a := de + f * ancho + i
				tela[3].append_array(PackedInt32Array([a, a + 1, a + ancho, a + 1, a + ancho + 1, a + ancho]))


## Cortina con pliegues. base: el centro de la barra, con +Z hacia la sala. lado: hacia
## dónde se recoge (-1, 1) o 0 si cae recta. nudo: a qué altura, de 0 (arriba) a 1.
func cortina(base: Transform3D, ancho: float, alto: float, material: Material, lado := 0.0, nudo := 0.62, pliegues := 0, hondo := 0.04, arrastra := 0.0) -> void:
	var ondas := pliegues if pliegues > 0 else maxi(3, roundi(ancho * 6.0))
	var filas: Array[PackedVector3Array] = []
	var uves: Array[PackedVector2Array] = []
	var tramos := 14 if lado != 0.0 else 5
	for f in tramos + 1:
		var s := f / float(tramos)
		var w := 1.0
		if lado != 0.0:
			w = lerpf(1.0, 0.2, smoothstep(0.0, 1.0, s / nudo) * (0.35 + 0.65 * s / nudo)) if s < nudo else lerpf(0.2, 0.42, smoothstep(0.0, 1.0, (s - nudo) / (1.0 - nudo)))
		var fila := PackedVector3Array()
		var suyas := PackedVector2Array()
		for i in ondas * 6 + 1:
			var t := i / float(ondas * 6)
			var fase := t * TAU * ondas
			var x := lado * ancho * 0.5 * (1.0 - w) + (t - 0.5) * ancho * w
			var fuera := hondo * (0.8 + 0.5 * (1.0 - w)) * sin(fase) + hondo * 0.3 * sin(fase * 0.5 + s * 3.0) + 0.09 + arrastra * s * s
			fila.append(base * Vector3(x + hondo * 0.35 * sin(fase * 2.0) * w, -s * alto, fuera))
			suyas.append(Vector2(t * ancho, (1.0 - s) * alto))
		filas.append(fila)
		uves.append(suyas)
	pano(filas, uves, material)


## La tela corta de arriba, en ondas y con flecos. base: como en la cortina.
func guardamalleta(base: Transform3D, ancho: float, alto: float, material: Material, ondas := 3, fuera := 0.17) -> void:
	var filas: Array[PackedVector3Array] = []
	var uves: Array[PackedVector2Array] = []
	for f in 6:
		var s := f / 5.0
		var fila := PackedVector3Array()
		var suyas := PackedVector2Array()
		for i in ondas * 14 + 1:
			var t := i / float(ondas * 14)
			var panza := absf(sin(t * PI * ondas))
			var baja := alto * (0.5 + 0.5 * sqrt(panza))
			fila.append(base * Vector3((t - 0.5) * ancho, -s * baja, fuera + 0.05 * panza * sin(s * PI * 0.85) + 0.012 * sin(t * TAU * ondas * 4.0 + s * 4.0) * s))
			suyas.append(Vector2(t * ancho, (1.0 - s) * baja))
		filas.append(fila)
		uves.append(suyas)
	pano(filas, uves, material)
	# Los lados vuelven a la pared.
	for lado: float in [-1.0, 1.0]:
		var canto: Array[PackedVector3Array] = []
		var suyos: Array[PackedVector2Array] = []
		for f in 2:
			var fila := PackedVector3Array([base * Vector3(lado * ancho * 0.5, -f * alto * 0.5, 0.0), base * Vector3(lado * ancho * 0.5, -f * alto * 0.5, fuera)])
			if lado > 0.0:
				fila.reverse()
			canto.append(fila)
			suyos.append(PackedVector2Array([Vector2(0, (1.0 - f) * alto * 0.5), Vector2(fuera, (1.0 - f) * alto * 0.5)]))
		pano(canto, suyos, material)


func cerrar(padre: Node3D, sombra := true) -> void:
	for material: Material in _telas:
		var datos: Array = []
		datos.resize(Mesh.ARRAY_MAX)
		datos[Mesh.ARRAY_VERTEX] = _telas[material][0]
		datos[Mesh.ARRAY_NORMAL] = _telas[material][1]
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
		var nodo := MeshInstance3D.new()
		nodo.mesh = malla
		nodo.material_override = material
		if not sombra:
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		padre.add_child(nodo)
	_telas.clear()
	for material: Material in _panos:
		var datos: Array = []
		datos.resize(Mesh.ARRAY_MAX)
		datos[Mesh.ARRAY_VERTEX] = _panos[material][0]
		datos[Mesh.ARRAY_NORMAL] = _panos[material][1]
		datos[Mesh.ARRAY_TEX_UV] = _panos[material][2]
		datos[Mesh.ARRAY_INDEX] = _panos[material][3]
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
		var nodo := MeshInstance3D.new()
		nodo.mesh = malla
		nodo.material_override = material
		nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		padre.add_child(nodo)
	_panos.clear()
