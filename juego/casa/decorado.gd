class_name Decorado
extends Node3D
## Lo que hace bonita una sala y no estorba: velas, ventanas, cuadros, telarañas y
## adornos. Lo que se repite se dibuja de una vez, y las velas alumbran paredes, suelo,
## techo y muebles desde los sombreadores, sin gastar luces de verdad.

## Velas que alumbran en cada sala. Los resplandores no tienen límite.
const TOPE := 16
const VERDE := Color("7dffc4")
const CALIDA := Color("ffb05a")
const LUNA := Color("8fa6ff")
## Modelos con llamas: se tiñen con el color de las velas de la sala.
const CON_LLAMA := ["candelabro", "lampara", "aplique", "velas", "arana_grande", "farol", "palmatoria"]
## Dónde arde cada llama del modelo, y cuánto alumbra el conjunto: [llamas, centro, fuerza, alcance].
const LLAMAS := {
	"candelabro": [[Vector3(-0.24, 1.38, 0), Vector3(0, 1.48, 0), Vector3(0.24, 1.38, 0)], Vector3(0, 1.45, 0), 0.9, 3.0],
	"aplique": [[Vector3(0, 0.3, 0.226)], Vector3(0, 0.32, 0.3), 0.8, 2.8],
	"velas": [[Vector3(0, 0.36, 0), Vector3(0.085, 0.26, 0.03), Vector3(-0.075, 0.29, 0.05)], Vector3(0, 0.36, 0), 0.75, 2.4],
	"palmatoria": [[Vector3(0, 0.22, 0)], Vector3(0, 0.24, 0), 0.6, 2.0],
	"farol": [[Vector3(0, -0.33, 0)], Vector3(0, -0.4, 0), 0.9, 3.4],
	"arana_grande": [[Vector3(0, -0.68, 0.84), Vector3(0.594, -0.68, 0.594), Vector3(0.84, -0.68, 0), Vector3(0.594, -0.68, -0.594), Vector3(0, -0.68, -0.84), Vector3(-0.594, -0.68, -0.594), Vector3(-0.84, -0.68, 0), Vector3(-0.594, -0.68, 0.594), Vector3(0, -0.24, 0.45), Vector3(0.428, -0.24, 0.139), Vector3(0.264, -0.24, -0.364), Vector3(-0.264, -0.24, -0.364), Vector3(-0.428, -0.24, 0.139)], Vector3(0, -0.6, 0), 1.3, 6.0],
	"lampara": [[Vector3(0, 0.34, 0.46), Vector3(0.398, 0.34, 0.23), Vector3(0.398, 0.34, -0.23), Vector3(0, 0.34, -0.46), Vector3(-0.398, 0.34, -0.23), Vector3(-0.398, 0.34, 0.23)], Vector3(0, 0.35, 0), 1.0, 4.5],
}

## Lo que flota: cuánto sube y baja, y cuánto aletea.
const FLOTAN := {"fantasmita": [0.05, 0.0], "libro_vuela": [0.16, 0.5], "arania": [0.05, 0.0], "murcielago": [0.012, 0.0], "movil": [0.012, 0.0], "globos": [0.02, 0.0]}

var medidas := Vector3(10, 4, 10)
var obra := Obra.new()
## Color de las velas de esta sala.
var tono := VERDE
## La de los muebles y la de los que llevan llamas.
var pintura := Modelo.nueva_pintura()
var pintura_llamas := Modelo.nueva_pintura()
var oro := Casa.madera(Color("b98a45"), 0.0, 0.38, 1.0)

var _pinturas: Array[ShaderMaterial] = []
var _velas := PackedVector4Array()
var _colores := PackedVector4Array()
var _halos := Halos.new()
var _fijos := Halos.new()
var _grupos: Dictionary[String, Array] = {}
var _redes: Array[Transform3D] = []
var _sombras: Array[Transform3D] = []
var _fuegos: Array[ShaderMaterial] = []
var _brasa := Vector3.ONE


## El decorado de la sala a la que pertenece un nodo.
static func de(nodo: Node) -> Decorado:
	while nodo:
		if nodo.has_meta("decorado"):
			return nodo.get_meta("decorado")
		nodo = nodo.get_parent()
	return null


## Apunta los materiales a los que tienen que llegar las velas.
func pintar(nuevas: Array) -> void:
	for material: Variant in nuevas:
		if material is ShaderMaterial and not material in _pinturas:
			_pinturas.append(material)


## Una llama: el resplandor que se ve y la luz que deja alrededor.
func vela(donde: Vector3, fuerza := 1.0, alcance := 3.0, halo := 0.55, color := tono, tiembla := 1.0) -> void:
	if halo > 0.0:
		(_halos if tiembla > 0.0 else _fijos).poner(donde, color * minf(0.55 * fuerza, 0.9), halo)
	if fuerza > 0.0 and _velas.size() < TOPE:
		var claro := color.srgb_to_linear() * fuerza * 1.7
		_velas.append(Vector4(donde.x, donde.y, donde.z, alcance))
		_colores.append(Vector4(claro.r, claro.g, claro.b, tiembla))


## Solo el resplandor, para llamas pequeñas o repetidas.
func halo(donde: Vector3, tam := 0.4, color := tono, fuerza := 0.5, tiembla := 1.0) -> void:
	(_halos if tiembla > 0.0 else _fijos).poner(donde, color * fuerza, tam)


## Un adorno que no choca. Los iguales se dibujan juntos.
func poner(nombre: String, donde: Vector3, giro := 0.0, tam: Variant = 1.0, tinte := Color.WHITE, sombra := false, ladeo := Vector3.ZERO) -> Transform3D:
	var escala: Vector3 = tam if tam is Vector3 else Vector3.ONE * float(tam)
	var base := Basis.from_euler(Vector3(deg_to_rad(ladeo.x), deg_to_rad(giro + ladeo.y), deg_to_rad(ladeo.z)))
	var sitio := Transform3D(base * Basis.from_scale(escala), donde)
	var clave := nombre + ("*" if sombra else "")
	if not _grupos.has(clave):
		_grupos[clave] = []
	_grupos[clave].append([sitio, tinte])
	encender(nombre, sitio)
	return sitio


## Un adorno apoyado en el suelo: con su sombra, y con choque para que nadie lo atraviese.
func apoyar(nombre: String, donde: Vector3, giro := 0.0, tam: Variant = 1.0, tinte := Color.WHITE, choca := true) -> Transform3D:
	var sitio := poner(nombre, donde, giro, tam, tinte, true)
	var malla := Modelo.malla_de(nombre)
	if not malla:
		return sitio
	var medida := malla.get_aabb()
	var ancho := medida.size * sitio.basis.get_scale()
	var centro := sitio * medida.get_center()
	sombra(Vector3(centro.x, donde.y, centro.z), ancho.x * 1.45 + 0.08, ancho.z * 1.45 + 0.08, deg_to_rad(giro))
	if choca:
		Casa.choque(get_parent(), centro, ancho, deg_to_rad(giro))
	return sitio


## Algo que cuelga del techo con su cadena. largo: lo que mide la cadena.
func colgar(nombre: String, donde: Vector3, largo := 0.3, giro := 0.0, tam: Variant = 1.0, tinte := Color.WHITE) -> void:
	obra.caja(donde - Vector3(0, largo * 0.5, 0), Vector3(0.025, largo, 0.025), oro)
	poner(nombre, donde - Vector3(0, largo, 0), giro, tam, tinte)


## Un arco de pared a pared, apoyado en dos medias columnas.
func arco(z: float, arranque: float, piedra: Material, tinte := Color("8f86b4"), gordo := 0.8, flecha := -1.0) -> void:
	var ancho := medidas.x
	var sube := flecha if flecha > 0.0 else medidas.y - arranque - 0.12
	var camino := PackedVector2Array()
	for i in 25:
		var a := PI - PI * i / 24.0
		camino.append(Vector2(cos(a) * ancho * 0.5, sin(a) * sube))
	obra.barrido(camino, Obra.ARCO, Transform3D(Basis.IDENTITY, Vector3(0, arranque, z)), piedra, false, gordo)
	for lado: float in [-1.0, 1.0]:
		poner("columna", Vector3(lado * (ancho * 0.5 - 0.02), 0, z), -lado * 90.0, Vector3(gordo, arranque / 3.96, gordo * 0.8), tinte, true)


## Vigas a lo ancho, con sus postes y sus puntales, como en una casa de campo.
func entramado(cada: float, madera: Material, gordo := 0.26) -> void:
	Casa.vigas(get_parent(), medidas, Vector2(0, cada), madera, Vector2(gordo, gordo * 1.15))
	var bajo := medidas.y - gordo * 1.15
	var x := medidas.x * 0.5 - gordo * 0.3
	for i in ceili(medidas.z / cada) + 1:
		var z := -(i + 0.5) * cada
		if z < -medidas.z + 0.1:
			break
		for lado: float in [-1.0, 1.0]:
			obra.caja(Vector3(lado * x, bajo * 0.5, z), Vector3(gordo * 0.7, bajo, gordo * 0.85), madera, Basis.IDENTITY, 0.03)
			obra.caja(Vector3(lado * (x - 0.45), bajo - 0.4, z), Vector3(0.13, 1.25, 0.15), madera, Basis(Vector3.BACK, lado * PI * 0.25), 0.025)


## Una alacena: puertas abajo y baldas arriba. donde: el centro de la espalda, en el suelo.
## Devuelve el sitio de cada balda, para poner cosas encima con en().
func alacena(donde: Vector3, giro: float, tam: Vector3, madera: Material, fondo: Material, baldas := 3) -> Array[Transform3D]:
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), donde)
	var b := base.basis
	var bajo := 0.92
	var hondo := tam.z * 0.66
	pintar([madera, fondo])
	obra.caja(base * Vector3(0, bajo * 0.5, tam.z * 0.5), Vector3(tam.x, bajo, tam.z), madera, b, 0.02)
	obra.caja(base * Vector3(0, bajo + 0.02, tam.z * 0.5 + 0.02), Vector3(tam.x + 0.1, 0.06, tam.z + 0.08), madera, b, 0.02)
	var puertas := maxi(2, roundi(tam.x / 0.6))
	var ancho := tam.x / puertas
	for i in puertas:
		var x := (i + 0.5) * ancho - tam.x * 0.5
		obra.caja(base * Vector3(x, bajo * 0.5, tam.z), Vector3(ancho - 0.06, bajo - 0.2, 0.03), fondo, b, 0.01)
		obra.caja(base * Vector3(x, bajo * 0.5, tam.z + 0.018), Vector3(ancho - 0.2, bajo - 0.36, 0.03), madera, b, 0.012)
		obra.caja(base * Vector3(x + (ancho * 0.5 - 0.075) * (-1.0 if i % 2 else 1.0), bajo * 0.58, tam.z + 0.03), Vector3(0.035, 0.1, 0.045), oro, b, 0.014)
	obra.caja(base * Vector3(0, (bajo + tam.y) * 0.5, 0.02), Vector3(tam.x, tam.y - bajo, 0.04), fondo, b)
	for lado: float in [-1.0, 1.0]:
		obra.caja(base * Vector3(lado * (tam.x * 0.5 - 0.03), (bajo + tam.y) * 0.5, hondo * 0.5), Vector3(0.06, tam.y - bajo, hondo), madera, b, 0.012)
	var sitios: Array[Transform3D] = []
	var paso := (tam.y - bajo) / baldas
	for i in baldas:
		var y := bajo + 0.05 if i == 0 else bajo + paso * i
		if i > 0:
			obra.caja(base * Vector3(0, y - 0.025, hondo * 0.5), Vector3(tam.x - 0.08, 0.05, hondo), madera, b, 0.01)
		sitios.append(base.translated_local(Vector3(0, y, hondo * 0.5)))
	obra.caja(base * Vector3(0, tam.y + 0.03, hondo * 0.5 + 0.02), Vector3(tam.x + 0.14, 0.12, hondo + 0.1), madera, b, 0.035)
	sitios.append(base.translated_local(Vector3(0, tam.y + 0.09, hondo * 0.5)))
	Casa.choque(get_parent(), base * Vector3(0, tam.y * 0.5, tam.z * 0.5), tam, deg_to_rad(giro))
	sombra(base * Vector3(0, 0, tam.z * 0.5), tam.x * 1.25, tam.z * 1.9, deg_to_rad(giro))
	return sitios


## Pone algo sobre una balda, a tantos metros del centro.
func en(balda: Transform3D, nombre: String, x: float, giro := 0.0, tam := 1.0, tinte := Color.WHITE, z := 0.0) -> void:
	poner(nombre, balda * Vector3(x, 0, z), giro + rad_to_deg(balda.basis.get_euler().y), tam, tinte)


## Una frase pintada.
func rotulo(texto: String, donde: Vector3, giro := 0.0, alto := 0.25, color := Color("ffd25f"), torcido := 0.0, borde := Color.TRANSPARENT) -> Label3D:
	var letra := Label3D.new()
	letra.text = texto
	letra.font = Estilo.letra(1.2)
	letra.font_size = 72
	letra.pixel_size = alto / 72.0
	letra.modulate = color
	letra.outline_size = 0 if borde.a == 0.0 else 18
	letra.outline_modulate = borde
	letra.position = donde
	letra.rotation_degrees = Vector3(0, giro, torcido)
	letra.double_sided = false
	add_child(letra)
	return letra


## Una pizarra con marco: una frase por renglón.
func pizarra(donde: Vector3, giro: float, tam: Vector2, frases: Array, marco: Material, torcido := 0.0) -> void:
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)) * Basis(Vector3.BACK, deg_to_rad(torcido)), donde)
	var negra := Casa.madera(Color("2a3a3a"), 0.0, 0.9)
	pintar([negra, marco])
	obra.caja(base * Vector3(0, 0, 0.02), Vector3(tam.x, tam.y, 0.04), negra, base.basis, 0.004)
	obra.barrido(Obra.rectangulo(tam.x, tam.y), Obra.MARCO, base.translated_local(Vector3(0, -tam.y * 0.5, 0)), marco, true, 0.8)
	var alto := tam.y * 0.72 / frases.size()
	for i in frases.size():
		rotulo(frases[i], base * Vector3(0, tam.y * 0.38 - alto * (i + 0.5), 0.05), giro, alto * (0.78 if i else 0.95), Color("f3f0dc") if i else Color("ffd98a"), torcido)


## Un esqueleto sentado, con su sombrero.
func invitado(donde: Vector3, giro: float, gorro := "", tam := 1.0) -> void:
	var sitio := poner("esqueleto", donde, giro, tam)
	if gorro:
		poner(gorro, sitio * Vector3(0.0, 1.2, 0.03), giro, tam * 1.05, Color.WHITE, false, Vector3(-4, 20, 8))


## Los resplandores de un modelo con velas, y la luz que da.
func encender(nombre: String, sitio: Transform3D) -> void:
	if not LLAMAS.has(nombre):
		return
	var datos: Array = LLAMAS[nombre]
	var tam := sitio.basis.get_scale().x
	for llama: Vector3 in datos[0]:
		halo(sitio * llama, 0.42 * sqrt(tam))
	vela(sitio * (datos[1] as Vector3), datos[2] * sqrt(tam), datos[3] * sqrt(tam), 0.0)


## La mancha oscura que deja en el suelo algo que se apoya en él.
func sombra(donde: Vector3, ancho: float, fondo: float, giro := 0.0) -> void:
	_sombras.append(Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(Vector3(ancho, 1, fondo)), Vector3(donde.x, donde.y + 0.016 + 0.0004 * (_sombras.size() % 20), donde.z)))


## Telaraña entre dos direcciones que salen de un rincón.
func telarana(rincon: Vector3, una: Vector3, otra: Vector3, tam := 0.9) -> void:
	var x := una.normalized() * tam
	var y := otra.normalized() * tam
	_redes.append(Transform3D(Basis(x, y, x.cross(y).normalized()), rincon))


## Las cuatro esquinas del techo, cada una con su telaraña.
func rincones(tam := 1.0) -> void:
	var x := medidas.x * 0.5 - 0.02
	for i in 4:
		var lado := -1.0 if i % 2 else 1.0
		var fondo := -0.02 if i < 2 else -medidas.z + 0.02
		var hacia := -1.0 if i < 2 else 1.0
		var rincon := Vector3(lado * x, medidas.y - 0.36, fondo)
		var mio: float = tam * [1.0, 0.75, 0.85, 1.1][i]
		telarana(rincon, Vector3(-lado, 0.0, 0.0), Vector3(0, -1, 0), mio)
		telarana(rincon, Vector3(0, 0, hacia), Vector3(0, -1, 0), mio * 0.8)
		telarana(rincon + Vector3(0, 0.12, 0), Vector3(-lado, 0, 0), Vector3(0, 0, hacia), mio * 0.9)


## Cortinas a los dos lados de una ventana, con su barra y su guardamalleta.
func cortinas(donde: Vector3, giro: float, ancho: float, alto: float, tela: ShaderMaterial, barra: Material = null, nudo := 0.6) -> void:
	pintar([tela])
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), donde)
	var hierro := barra if barra else oro
	for lado: float in [-1.0, 1.0]:
		var suyo := base.translated_local(Vector3(lado * ancho * 0.27, -0.06, 0.02))
		obra.cortina(suyo, ancho * 0.5, alto - 0.08, tela, lado, nudo)
		var w := ancho * 0.5 * 0.2
		obra.caja(suyo * Vector3(lado * (ancho * 0.25 - w * 0.5), -(alto - 0.08) * nudo, 0.1), Vector3(w + 0.05, 0.055, 0.17), oro, base.basis, 0.025)
	obra.caja(base * Vector3(0, 0.0, 0.1), Vector3(ancho + 0.3, 0.07, 0.24), hierro, base.basis, 0.03)
	obra.guardamalleta(base.translated_local(Vector3(0, -0.02, 0.02)), ancho + 0.24, 0.42, tela, maxi(2, roundi(ancho * 1.4)))


## Ventana ojival con la noche detrás. giro: hacia dónde mira la habitación (0 es hacia +Z).
func ventana(donde: Vector3, giro := 0.0, tam := Vector2(1.3, 2.7), marco: Material = null, luna := Vector2(0.1, 0.3), rayo := 0.0) -> void:
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), donde)
	var fuera := -base.basis.z
	var noche := ShaderMaterial.new()
	noche.shader = preload("res://juego/casa/noche.gdshader")
	noche.set_shader_parameter("tam", tam)
	noche.set_shader_parameter("frente", atan2(fuera.x, -fuera.z))
	noche.set_shader_parameter("luna", luna)
	cristal(base.translated_local(Vector3(0, tam.y * 0.5, 0.012)), tam, noche)
	marco_ojival(base, tam, marco)
	if rayo > 0.0:
		rayo_de_luna(base, tam, rayo)


func cristal(base: Transform3D, tam: Vector2, material: Material) -> MeshInstance3D:
	var hoja := MeshInstance3D.new()
	var plano := QuadMesh.new()
	plano.size = tam
	hoja.mesh = plano
	hoja.material_override = material
	hoja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoja.transform = base
	add_child(hoja)
	return hoja


func marco_ojival(base: Transform3D, tam: Vector2, marco: Material) -> void:
	var tela := marco if marco else oro
	obra.barrido(Obra.ojiva(tam.x, tam.y), Obra.MARCO, base, tela)
	var hombro := tam.y - tam.x * 0.866
	var dentro := base.translated_local(Vector3(0, 0, 0.012))
	# Parteluz, travesaños y dos arquillos que nacen del parteluz.
	obra.caja(base * Vector3(0, hombro * 0.5 + 0.02, 0.035), Vector3(0.05, hombro + 0.1, 0.05), tela, base.basis)
	for y: float in [hombro * 0.36, hombro * 0.72]:
		obra.caja(base * Vector3(0, y, 0.03), Vector3(tam.x, 0.036, 0.04), tela, base.basis)
	for lado: float in [-1.0, 1.0]:
		var arquillo := PackedVector2Array()
		var entero := Obra.ojiva(tam.x * 0.5, hombro + tam.x * 0.433, 6)
		for p in entero.slice(1, entero.size() - 1):
			arquillo.append(p + Vector2(lado * tam.x * 0.25, 0))
		obra.barrido(arquillo, Obra.LISTONCILLO, dentro, tela)
	obra.barrido(Obra.ovalo(tam.x * 0.3, tam.x * 0.3, 16), Obra.LISTONCILLO, dentro.translated_local(Vector3(0, hombro + tam.x * 0.43, 0)), tela, true)
	# Alféizar.
	obra.caja(base * Vector3(0, -0.05, 0.09), Vector3(tam.x + 0.44, 0.09, 0.2), tela, base.basis)
	obra.caja(base * Vector3(0, -0.13, 0.05), Vector3(tam.x + 0.26, 0.08, 0.1), tela, base.basis)


## La luz de la luna que entra por una ventana y su dibujo en el suelo.
func rayo_de_luna(base: Transform3D, tam: Vector2, fuerza: float, color := LUNA) -> void:
	var baja := 1.15 # metros que baja por cada metro que avanza
	var centro := base * Vector3(0, tam.y * 0.52, 0.1)
	var dentro := base.basis.z
	var avanza := centro.y / baja
	var hacia := (dentro - Vector3.UP * baja).normalized()
	var largo := centro.y / absf(hacia.y)
	var lado := base.basis.x
	var arriba := lado.cross(hacia).normalized()
	var laminas := PackedVector3Array()
	var uves := PackedVector2Array()
	var normales := PackedVector3Array()
	for i in 5:
		var a := PI * i / 5.0 + 0.2
		var eje := lado * cos(a) + arriba * sin(a)
		var medio := (tam.x * 0.5 * absf(cos(a)) + tam.y * 0.33 * absf(sin(a)))
		var p := [centro - eje * medio, centro + eje * medio, centro + hacia * largo + eje * medio * 1.25, centro + hacia * largo - eje * medio * 1.25]
		var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for k: int in [0, 1, 2, 0, 2, 3]:
			laminas.append(p[k])
			uves.append(uv[k])
			normales.append(eje.cross(hacia).normalized())
	var datos: Array = []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = laminas
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_TEX_UV] = uves
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	var nodo := MeshInstance3D.new()
	nodo.mesh = malla
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var aire := ShaderMaterial.new()
	aire.shader = preload("res://juego/casa/rayo.gdshader")
	aire.set_shader_parameter("tono", color)
	aire.set_shader_parameter("fuerza", 0.2 * fuerza)
	nodo.material_override = aire
	add_child(nodo)
	var suelo := ShaderMaterial.new()
	suelo.shader = preload("res://juego/casa/mancha.gdshader")
	suelo.set_shader_parameter("tono", color)
	suelo.set_shader_parameter("fuerza", 0.3 * fuerza)
	var plano := MeshInstance3D.new()
	var hoja := PlaneMesh.new()
	hoja.size = Vector2(tam.x * 1.15, tam.y / baja * 1.1)
	plano.mesh = hoja
	plano.material_override = suelo
	plano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plano.transform = Transform3D(Basis(Vector3.UP, base.basis.get_euler().y + PI), Vector3(centro.x, 0.03, centro.z) + dentro * avanza)
	add_child(plano)
	vela(Vector3(centro.x, 0.5, centro.z) + dentro * avanza, 0.45 * fuerza, 3.4, 0.0, color, 0.0)


## Una alfombra. tam: ancho y largo.
func alfombra(donde: Vector3, tam: Vector2, uno: Color, dos: Color, tres: Color, redonda := false, giro := 0.0, celda := 0.95) -> MeshInstance3D:
	var tela := ShaderMaterial.new()
	tela.shader = preload("res://juego/casa/alfombra.gdshader")
	tela.set_shader_parameter("tam", tam * 0.5)
	tela.set_shader_parameter("redonda", redonda)
	tela.set_shader_parameter("uno", uno)
	tela.set_shader_parameter("dos", dos)
	tela.set_shader_parameter("tres", tres)
	tela.set_shader_parameter("celda", celda)
	pintar([tela])
	var nodo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = tam
	nodo.mesh = plano
	nodo.material_override = tela
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.position = donde + Vector3(0, 0.012, 0)
	nodo.rotation_degrees.y = giro
	add_child(nodo)
	return nodo


## Motas de polvo que flotan por toda la sala.
func polvo(cuantas := 70, color := Color("b8c4ff"), fuerza := 0.5) -> void:
	var varias := MultiMesh.new()
	varias.transform_format = MultiMesh.TRANSFORM_3D
	varias.use_custom_data = true
	var hoja := QuadMesh.new()
	hoja.size = Vector2.ONE
	varias.mesh = hoja
	varias.instance_count = cuantas
	for i in cuantas:
		varias.set_instance_transform(i, Transform3D.IDENTITY)
		varias.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = varias
	nodo.custom_aabb = AABB(Vector3(-medidas.x * 0.5, 0, -medidas.z), medidas)
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var aire := ShaderMaterial.new()
	aire.shader = preload("res://juego/casa/polvo.gdshader")
	aire.set_shader_parameter("caja", medidas)
	aire.set_shader_parameter("tono", color)
	aire.set_shader_parameter("fuerza", fuerza)
	nodo.material_override = aire
	add_child(nodo)


## Niebla baja en capas.
func niebla(centro: Vector3, tam: Vector2, color: Color, espesa := 0.3, capas := 2) -> void:
	var bruma := ShaderMaterial.new()
	bruma.shader = preload("res://juego/casa/niebla.gdshader")
	bruma.set_shader_parameter("tono", color)
	bruma.set_shader_parameter("espesa", espesa)
	for i in capas:
		var nodo := MeshInstance3D.new()
		var plano := PlaneMesh.new()
		plano.size = tam
		nodo.mesh = plano
		nodo.material_override = bruma
		nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nodo.position = centro + Vector3(0, 0.12 + 0.16 * i, 0)
		add_child(nodo)


## El fuego de una chimenea: tres lenguas cruzadas.
func fuego(donde: Vector3, giro := 0.0, tam := Vector2(0.9, 0.8), dentro := Color("ffdc73"), fuera := Color("ff5c1a"), fuerza := 0.85) -> void:
	for i in 3:
		var llamas := ShaderMaterial.new()
		llamas.shader = preload("res://juego/casa/fuego.gdshader")
		llamas.set_shader_parameter("dentro", dentro)
		llamas.set_shader_parameter("fuera", fuera)
		llamas.set_shader_parameter("fase", i * 0.37)
		llamas.set_shader_parameter("fuerza", fuerza)
		llamas.set_meta("fuerza", fuerza)
		_fuegos.append(llamas)
		var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro + [0.0, 24.0, -24.0][i])), donde)
		cristal(base.translated_local(Vector3([0.0, 0.12, -0.12][i], tam.y * 0.5, 0.05 * i)), tam * [1.0, 0.8, 0.85][i], llamas)


## Un cuadro con su marco. cual: el número de retrato en la lámina.
func cuadro(donde: Vector3, giro: float, tam: Vector2, cual: int, ovalado := false, torcido := 0.0) -> void:
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)) * Basis(Vector3.BACK, deg_to_rad(torcido)), donde)
	var lienzo := ShaderMaterial.new()
	lienzo.shader = preload("res://juego/casa/cuadro.gdshader")
	if ResourceLoader.exists("res://juego/casa/retratos.jpg"):
		lienzo.set_shader_parameter("lienzo", load("res://juego/casa/retratos.jpg"))
	lienzo.set_shader_parameter("trozo", Vector2(cual % 4, cual / 4))
	lienzo.set_shader_parameter("partes", Vector2(4, 4))
	lienzo.set_shader_parameter("ovalado", ovalado)
	pintar([lienzo])
	cristal(base.translated_local(Vector3(0, 0, 0.03)), tam, lienzo)
	var camino := Obra.ovalo(tam.x, tam.y) if ovalado else Obra.rectangulo(tam.x, tam.y)
	obra.barrido(camino, Obra.MARCO, base.translated_local(Vector3(0, -tam.y * 0.5, 0)), oro, true, minf(1.0, tam.x))


## Junta todo lo apuntado y reparte la luz de las velas.
func cerrar() -> void:
	obra.cerrar(self)
	for clave: String in _grupos:
		var nombre := clave.trim_suffix("*")
		var malla := Modelo.malla_de(nombre)
		if not malla:
			continue
		var varias := MultiMesh.new()
		varias.transform_format = MultiMesh.TRANSFORM_3D
		varias.use_colors = true
		varias.mesh = malla
		varias.instance_count = _grupos[clave].size()
		for i in _grupos[clave].size():
			varias.set_instance_transform(i, _grupos[clave][i][0])
			varias.set_instance_color(i, _grupos[clave][i][1])
		var nodo := MultiMeshInstance3D.new()
		nodo.multimesh = varias
		nodo.material_override = pintura_llamas if nombre in CON_LLAMA else pintura
		if FLOTAN.has(nombre):
			var viva := Modelo.nueva_pintura()
			viva.set_shader_parameter("baila", FLOTAN[nombre][0])
			viva.set_shader_parameter("aletea", FLOTAN[nombre][1])
			pintar([viva])
			nodo.material_override = viva
			nodo.extra_cull_margin = 0.5
		if not clave.ends_with("*"):
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(nodo)
	_planos(_redes, preload("res://juego/casa/telarana.gdshader"), false)
	_planos(_sombras, preload("res://juego/casa/sombra.gdshader"), true)
	for resplandor: Halos in [_halos, _fijos]:
		if resplandor.cuantos() > 0:
			resplandor.cerrar(1.0 if resplandor == _halos else 0.0)
			add_child(resplandor)
		else:
			resplandor.queue_free()
	pintar([pintura, pintura_llamas, oro])
	# Lo que sale verde del taller toma el color de las velas de la sala.
	var verde := Color("46e0a4").srgb_to_linear()
	var claro := tono.srgb_to_linear()
	_brasa = Vector3(claro.r / verde.r, claro.g / verde.g, claro.b / verde.b) * 1.15
	pintura_llamas.set_shader_parameter("llama", _brasa)
	var cuantas := _velas.size()
	_velas.resize(TOPE)
	_colores.resize(TOPE)
	for material in _pinturas:
		material.set_shader_parameter("origen", (get_parent() as Node3D).global_position)
		material.set_shader_parameter("medidas", medidas)
		material.set_shader_parameter("velas", _velas)
		material.set_shader_parameter("velas_tono", _colores)
		material.set_shader_parameter("velas_n", cuantas)


func _planos(sitios: Array[Transform3D], sombreador: Shader, tumbado: bool) -> void:
	if sitios.is_empty():
		return
	var varias := MultiMesh.new()
	varias.transform_format = MultiMesh.TRANSFORM_3D
	if tumbado:
		var plano := PlaneMesh.new()
		plano.size = Vector2.ONE
		varias.mesh = plano
	else:
		varias.mesh = _hoja_de_rincon()
	varias.instance_count = sitios.size()
	for i in sitios.size():
		varias.set_instance_transform(i, sitios[i])
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = varias
	nodo.material_override = ShaderMaterial.new()
	(nodo.material_override as ShaderMaterial).shader = sombreador
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


# Un triángulo rectángulo con la esquina en (0, 0) y las uves iguales que los puntos.
static func _hoja_de_rincon() -> ArrayMesh:
	var datos: Array = []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3.ZERO, Vector3(1, 1, 0), Vector3(0, 1, 0)])
	datos[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), Vector2.ZERO, Vector2(1, 1), Vector2(0, 1)])
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	return malla


## De 0 (todo apagado) a 1. Los sustos apagan también las velas de adorno.
func avivar(cuanto: float) -> void:
	for material in _pinturas:
		material.set_shader_parameter("velas_vivas", cuanto)
	pintura_llamas.set_shader_parameter("llama", _brasa * cuanto)
	for llamas in _fuegos:
		llamas.set_shader_parameter("fuerza", float(llamas.get_meta("fuerza")) * cuanto)
	if is_instance_valid(_halos) and _halos.is_inside_tree():
		_halos.avivar(cuanto)
