class_name Caza
extends Reto
## «Uno es el malo». Uno de los amigos elige monstruo y persigue a los demás por el
## ala prohibida. Las visitas juntan las porciones de la pizza y salen corriendo; a
## quien atrapan se queda de perchero hasta que alguien lo descuelga.
##
## El jugador 1 lleva las cuentas. El malo juzga en su pantalla a quién alcanza.

const MONSTRUOS: Array[Dictionary] = [
	{"id": "trasto", "nombre": "Trasto", "poder": "Apagón", "que": "Deja la casa a oscuras. Solo ves tú.", "espera": 27.0, "dura": 7.0, "luz": Color("8fb8ff"), "manga": Color("5a55b8"), "piel": Color("7f86e0"), "sale": "Ahí va Trasto. No rompáis nada: ya se encarga él."},
	{"id": "remedios", "nombre": "Remedios", "poder": "Sapo", "que": "Convierte en sapo a quien tengas delante.", "espera": 20.0, "dura": 5.0, "luz": Color("b0ff6a"), "manga": Color("5b3d8c"), "piel": Color("a9d667"), "sale": "Remedios ha salido. Viene con hambre y con cazo."},
	{"id": "evaristo", "nombre": "Don Evaristo", "poder": "Temazo", "que": "Quien esté cerca y te vea se pone a bailar.", "espera": 25.0, "dura": 3.2, "luz": Color("9fd4ff"), "manga": Color("6f8fc4"), "piel": Color("bcd8f5"), "sale": "Don Evaristo viene bailando. Es peor que si viniera corriendo."},
	{"id": "colmillo", "nombre": "Conde Colmillo", "poder": "Murciélago", "que": "Vuelas muy deprisa, pero sin manos.", "espera": 18.0, "dura": 3.6, "luz": Color("ff7a8f"), "manga": Color("2b2140"), "piel": Color("cfc6ea"), "sale": "El conde tiene sed. Agua ha dicho que no quiere."},
	{"id": "paquito", "nombre": "Paquito", "poder": "Escondite", "que": "Desapareces. Menos las zapatillas.", "espera": 24.0, "dura": 6.5, "luz": Color("c79bff"), "manga": Color("7a5fc0"), "piel": Color("cdb8f5"), "sale": "Paquito quiere jugar al escondite. Ya ha contado hasta tres mil."},
	{"id": "condesa", "nombre": "La Condesa", "poder": "Gallo", "que": "Un grito, y ves a todos a través de las paredes.", "espera": 22.0, "dura": 4.5, "luz": Color("ffd0f0"), "manga": Color("c8b4e8"), "piel": Color("f0e4ff"), "sale": "La Condesa ha calentado la voz. Tapaos algo."},
]
const PARA_ESCONDERSE := 22.0
## Según cuántas visitas haya: lo que tarda en helarse la pizza y sus porciones.
const SEGUNDOS := [0.0, 170.0, 210.0, 240.0]
const PORCIONES := [0, 5, 7, 8]
const PROPINA := 40.0
const ALCANCE := 1.95
const TIRONES := 3
const CADUCA := 3.0
const RESPIRO := 4.0
const CELEBRA := 2.2
## Con una sola visita nadie puede descolgarla: se cae sola estas veces.
const SUELTAS := 2
const VER_LINTERNA := 8.0
const GAFAS := 10.0
const RITMO_MALO := 1.09

## Dónde puede aparecer cada porción.
const SITIOS := [
	Vector3(-10.2, 0.95, -0.9), Vector3(10.1, 0.95, -4.75), Vector3(3.9, 0.95, -0.7), Vector3(-9.9, 0.95, -8.2),
	Vector3(-9.3, 0.95, -16.4), Vector3(-1.2, 0.95, -14.9), Vector3(-5.6, 1.95, -11.6), Vector3(1.0, 1.7, -6.9),
	Vector3(9.8, 0.95, -8.9), Vector3(10.1, 0.95, -16.5), Vector3(1.5, 0.95, -16.6), Vector3(6.9, 0.95, -11.7),
	Vector3(-10.2, 0.95, -22.4), Vector3(10.2, 0.95, -18.7), Vector3(-2.4, 0.95, -20.6), Vector3(4.1, 0.95, -20.4),
]

const CUELGA := ["Un perchero nuevo. Siempre quise uno con forma de %s.", "%s queda de maravilla en ese rincón.", "Otra pieza para la colección: %s, siglo veintiuno.", "Que nadie cuelgue nada mojado en %s."]
const DESCUELGA := ["¡Eh! Ese perchero era mío.", "%s vuelve a andar. Con lo bien que sujetaba los abrigos.", "Descolgar sin permiso. En esta casa. A %s."]
const DESLUMBRA := ["¡Mis ojos!", "¡Apaga eso!", "¡La luz no, que tengo una edad!"]

## Quién hace de malo y con qué monstruo.
var malo := 0
var cual := -1

var _zonas: Array[Node3D] = []
var _colgados: Dictionary[int, bool] = {}
var _salvados: Dictionary[int, bool] = {}
var _intocables: Dictionary[int, float] = {}
var _tirones: Dictionary[int, Array] = {}
## Las que quedan por encontrar, por su número.
var _porciones: Dictionary[int, Node3D] = {}
var _donde: Array = []
var _total := 0
var _abierta := false
var _corre := false
var _acabado := false
var _quedan := 0.0
var _tope := 1.0
var _sueltas := 0
var _t := 0.0
var _otro_reloj := 0.0
var _cuantos := 0

# Lo que solo me pasa a mí.
var _elegido := 0
var _ojo_x := 0.0
var _golpe := 0.0
var _recarga := 0.0
var _gafas := 0.0
var _alumbrado := 0.0
var _me_miro := false
var _latido := 0.0
var _chisto := 0.0
var _he_salido := false
var _encantados: Dictionary[int, Tween] = {}
var _baila: Dictionary[int, bool] = {}
var _a_oscuras := false

var _pasarela: Node3D
var _foco: SpotLight3D
var _cortina: Node3D
var _brillo: OmniLight3D
var _rotulos: Array[Label3D] = []
var _cerrado := false # el camerino, cuando el monstruo ya ha salido
var _resultado := "" # lo que se escribe al pie de la foto, mientras se pueda hacer
var _pista: HBoxContainer
var _panel: VBoxContainer
var _rueda: Rueda
var _cuantas: Label
var _amigos: VBoxContainer
var _carta: VBoxContainer
var _ficha: HBoxContainer
var _barra: ProgressBar


func _init() -> void:
	medidas = Vector3(22, 4.4, 23.2)
	titulo = "El ala prohibida"
	ambiente = [Color("7f7cc0"), 0.52, Color("0f0c22"), 0.014]
	musica_previa = "silencio"
	lleva_reloj = true
	premios_abajo = true


# ---------- El ala prohibida: cuatro salas en círculo, para que siempre haya por dónde huir ----------

func amueblar() -> void:
	_galeria_de_retratos()
	_invernadero()
	_trastero()
	_galeria_de_relojes()
	_camerino()
	_porche()
	# Cada marco se pinta con las velas de la sala a la que da: retratos, invernadero o relojes.
	for paso: Array in [[-5.6, -5.6, 0.0, 0], [5.6, -5.6, 0.0, 0], [-5.6, -17.6, 0.0, 3], [5.6, -17.6, 0.0, 3], [0.0, -11.6, 90.0, 1]]:
		Modelo.pintura = _pintura(paso[3])
		var marco := Modelo.traer("marco")
		marco.position = Vector3(paso[0], 0, paso[1])
		marco.rotation_degrees.y = paso[2]
		add_child(marco)
	Modelo.pintura = _pintura(0)
	colgar_cuadro(Vector3(0, 0.95, -5.3), 0, 1.35)


func construir(con_entrada: bool) -> void:
	super(con_entrada)
	for malla in Modelo.mallas(puerta):
		if malla.mesh.surface_get_material(0).resource_name == "todo":
			malla.set_surface_override_material(0, _pintura(3))
	Modelo.pintura = adornos.pintura


func _pintura(zona: int) -> ShaderMaterial:
	return (_zonas[zona].get_meta("decorado") as Decorado).pintura


func _exit_tree() -> void:
	if is_instance_valid(_brillo):
		_brillo.queue_free()


# Cuatro paredes con sus pasos, suelo y techo. Los pasos se dan por su sitio en la pared.
func _zona(nombre: String, donde: Vector3, tam: Vector3, pared: ShaderMaterial, piso: ShaderMaterial, arriba: ShaderMaterial, madera: ShaderMaterial, pasos: Dictionary, tono := Decorado.VERDE) -> Decorado:
	var zona := Node3D.new()
	zona.name = nombre
	zona.position = donde
	add_child(zona)
	var deco := Decorado.new()
	deco.medidas = tam
	deco.tono = tono
	zona.set_meta("decorado", deco)
	zona.set_meta("medidas", tam)
	zona.add_child(deco)
	_zonas.append(zona)
	Modelo.pintura = deco.pintura
	deco.pintar([pared, piso, arriba, madera])
	var ancho := tam.x * 0.5
	Casa.caja(zona, Vector3(0, -0.1, -tam.z * 0.5), Vector3(tam.x + Casa.ENTRE, 0.2, tam.z + Casa.ENTRE), piso)
	Casa.caja(zona, Vector3(0, tam.y + 0.1, -tam.z * 0.5), Vector3(tam.x + Casa.ENTRE, 0.2, tam.z + Casa.ENTRE), arriba, false)
	_pared(zona, deco, Vector3(-ancho, 0, 0), Vector3(ancho, 0, 0), Vector3.FORWARD, pasos.get("delante", []), tam.y, pared, madera)
	_pared(zona, deco, Vector3(-ancho, 0, -tam.z), Vector3(ancho, 0, -tam.z), Vector3.BACK, pasos.get("detras", []), tam.y, pared, madera)
	_pared(zona, deco, Vector3(-ancho, 0, 0), Vector3(-ancho, 0, -tam.z), Vector3.RIGHT, pasos.get("izquierda", []), tam.y, pared, madera)
	_pared(zona, deco, Vector3(ancho, 0, 0), Vector3(ancho, 0, -tam.z), Vector3.LEFT, pasos.get("derecha", []), tam.y, pared, madera)
	return deco


func _pared(zona: Node3D, deco: Decorado, desde: Vector3, hasta: Vector3, dentro: Vector3, pasos: Array, alto: float, pared: Material, madera: Material) -> void:
	var rumbo := (hasta - desde).normalized()
	var largo := desde.distance_to(hasta)
	var gordo := -dentro * Casa.PARED * 0.5
	var va := 0.0
	var cortes := pasos.duplicate()
	cortes.append(largo + Casa.PUERTA.x)
	for paso: float in cortes:
		var fin := minf(paso - Casa.PUERTA.x * 0.5, largo)
		var tam := rumbo.abs() * (fin - va) + dentro.abs() * Casa.PARED + Vector3.UP * alto
		Casa.caja(zona, desde + rumbo * (va + fin) * 0.5 + gordo + Vector3.UP * alto * 0.5, tam, pared)
		Casa._molduras(deco, desde + rumbo * va, desde + rumbo * fin, dentro, alto, pared, madera, false)
		if fin < largo:
			var dintel := rumbo.abs() * Casa.PUERTA.x + dentro.abs() * Casa.PARED + Vector3.UP * (alto - Casa.PUERTA.y)
			Casa.caja(zona, desde + rumbo * paso + gordo + Vector3.UP * (alto + Casa.PUERTA.y) * 0.5, dintel, pared, false)
		va = fin + Casa.PUERTA.x
	deco.obra.perfil(Obra.CORNISA, desde + Vector3.UP * alto, hasta + Vector3.UP * alto, dentro, madera)


# Los antepasados miran pasar a la gente. Alguno, con hambre.
func _galeria_de_retratos() -> void:
	var tam := Vector3(22, 4.4, 5.4)
	var madera := Casa.madera(Color("6b3a52"))
	var deco := _zona("Retratos", Vector3.ZERO, tam, Casa.papel(Color("4a1d42"), Color("7c3466"), Color("6b3a52"), 1.0, 0.72, 0, Color("c98d4a")), Casa.suelo(4, Color("8a5a5c"), Color("46293a")), Casa.techo(0, Color("331638"), Color("6c3568"), Vector2(2.2, 1.8)), madera, {"delante": [11.0], "detras": [5.4, 16.6]}, Decorado.CALIDA)
	var zona := _zonas[-1]
	var terciopelo := Casa.tela(Color("8c1f4c"))
	Casa.vigas(zona, tam, Vector2(2.2, 1.8), madera, Vector2(0.22, 0.22))
	deco.alfombra(Vector3(0, 0, -2.7), Vector2(2.1, 20.6), Color("6d1f4a"), Color("d6a04e"), Color("2f1a4c"), false, 90.0, 1.05)
	for lado: float in [-1.0, 1.0]:
		deco.colgar("arana_grande", Vector3(lado * 5.6, 4.32, -2.7), 0.1, 20.0, 1.0, Color("ffb48c"))
		Casa.llama(zona, Vector3(lado * 5.6, 2.9, -2.7), Color("ffd0a0"), 2.1, 7.6)
		for z: float in [-0.75, -4.65]:
			deco.apoyar("columna", Vector3(lado * 2.75, 0, z), 0, Vector3(1.0, 1.11, 1.0), Color("b89ac0"))
		deco.apoyar("armadura", Vector3(lado * 1.55, 0, -4.95), -lado * 8.0)
		deco.apoyar("pedestal", Vector3(lado * 8.4, 0, -2.7), 0, 1.0, Color("9d7aa8"))
		deco.poner("busto" if lado < 0 else "busto_pato", Vector3(lado * 8.4, 0.97, -2.7), lado * 60.0, 1.15)
		deco.poner("aplique", Vector3(lado * 8.95, 2.1, -5.38), 0, 1.1)
		deco.poner("aplique", Vector3(lado * 1.7, 2.1, -0.02), 180, 1.1)
		deco.poner("trofeo", Vector3(lado * 6.35, 3.0, -0.02), 180, 1.1)
		deco.apoyar("sillon", Vector3(lado * 7.3, 0, -0.62), 180 + lado * 10.0)
	for datos: Array in [[-10.0, 0, 3.0], [-7.9, 2, -3.0], [-3.55, 4, 2.0], [3.55, 5, -2.0], [7.9, 3, 4.0], [10.0, 1, -3.0]]:
		deco.cuadro(Vector3(datos[0], 2.25, -5.39), 0, Vector2(1.0, 1.25), datos[1], datos[1] % 2 == 0, datos[2])
	for datos: Array in [[-9.2, 9, -4.0], [-4.9, 12, 3.0], [-3.1, 14, 0.0], [3.1, 7, -3.0], [4.9, 10, 2.0], [9.2, 13, 4.0]]:
		deco.cuadro(Vector3(datos[0], 2.2, -0.01), 180, Vector2(0.9, 1.1), datos[1], datos[1] % 2 == 1, datos[2])
	deco.ventana(Vector3(-11.0, 1.15, -2.7), 90, Vector2(1.5, 2.8), madera, Vector2(0.12, 0.3), 1.0)
	deco.cortinas(Vector3(-11.0, 4.05, -2.7), 90, 2.7, 3.9, terciopelo)
	Casa.mueble(zona, "chimenea", Vector3(11.0, 0, -2.7), -90)
	deco.fuego(Vector3(10.72, 0.14, -2.7), -90, Vector2(1.0, 0.85))
	deco.vela(Vector3(10.1, 0.6, -2.7), 1.2, 4.6, 1.2)
	deco.cuadro(Vector3(10.99, 2.75, -2.7), -90, Vector2(1.1, 1.35), 15, false, 2.0)
	deco.poner("velas", Vector3(10.6, 1.58, -1.75), 0, 0.85)
	deco.poner("calavera", Vector3(10.58, 1.57, -3.5), -80, 0.9)
	deco.apoyar("planta", Vector3(-10.4, 0, -4.8), 40, 1.1)
	deco.poner("gato", Vector3(7.3, 0.52, -0.62), 170, 0.95)
	deco.rotulo("No tocar. Muerden.", Vector3(-9.0, 1.28, -5.37), 0, 0.12, Color("ffd9a0"), -2.0)
	deco.rincones(1.1)
	deco.polvo(80, Color("ffd9c0"), 0.5)
	_rotulos.append(deco.rotulo("Salida de artistas", Vector3(0, 3.3, -0.06), 180, 0.34, Color("8a4a68"), 0.0))
	deco.cerrar()


# El invernadero de la tía bisabuela. Lo riega san Pato.
func _invernadero() -> void:
	var tam := Vector3(10.8, 4.4, 11.6)
	var hierro := Casa.madera(Color("3f6a60"), 0.0, 0.45, 0.25)
	var deco := _zona("Invernadero", Vector3(-5.6, 0, -5.8), tam, Casa.papel(Color("173f42"), Color("2f7a66"), Color("3f6a60"), 0.9, 0.95, 4, Color("c9b45a")), Casa.suelo(5, Color("a6c4b2"), Color("35584f"), 1.0), Casa.techo(1, Color("081a2c"), Color("1d4a63")), hierro, {"delante": [5.4], "detras": [5.4], "derecha": [5.8]}, Color("b8ff9a"))
	var zona := _zonas[-1]
	Casa.vigas(zona, tam, Vector2(2.7, 2.9), hierro, Vector2(0.1, 0.18))
	deco.poner("fuente", Vector3(0, 0, -5.8), 0, 1.0, Color.WHITE, true)
	deco.sombra(Vector3(0, 0, -5.8), 3.5, 3.5)
	var vaso := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = CylinderShape3D.new()
	forma.shape.radius = 1.28
	forma.shape.height = 1.1
	vaso.add_child(forma)
	vaso.position = Vector3(0, 0.55, -5.8)
	zona.add_child(vaso)
	deco.poner("busto_pato", Vector3(0, 1.28, -5.8), 205, 1.0, Color("a9c4c0"))
	for datos: Array in [[1.02, 0.8, 30.0], [2.6, 0.95, 120.0], [4.4, 0.75, 250.0]]:
		deco.poner("sapo", Vector3(sin(datos[0]) * 1.22, 0.53, -5.8 + cos(datos[0]) * 1.22), rad_to_deg(datos[0]), datos[1])
	# Setos en ele alrededor de la fuente, y dos sueltos junto a los cristales.
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			deco.apoyar("seto", Vector3(x * 2.75, 0, -5.8 + z * 3.15), 0 if x > 0 else 180)
			deco.apoyar("seto", Vector3(x * 3.72, 0, -5.8 + z * 2.72), 90)
			deco.poner("arbol", Vector3(x * 4.55, 0, -5.8 + z * 4.95), x * 60.0 + z * 25.0, 0.7, Color.WHITE, true)
			Casa.choque(zona, Vector3(x * 4.55, 1.0, -5.8 + z * 4.95), Vector3(0.4, 2.0, 0.4))
			deco.sombra(Vector3(x * 4.55, 0, -5.8 + z * 4.95), 1.7, 1.7)
			deco.colgar("farol", Vector3(x * 2.7, 4.3, -5.8 + z * 2.9), 0.75)
			deco.poner("setas", Vector3(x * 4.95, 0, -5.8 + z * 3.6), z * 80.0, 1.1)
			deco.colgar("hierbas", Vector3(x * 1.5, 4.3, -5.8 + z * 4.9), 0.35, x * 40.0, 1.2)
	deco.apoyar("seto", Vector3(-3.5, 0, -5.8), 90)
	for z: float in [-2.3, -5.8, -9.3]:
		deco.ventana(Vector3(-5.4, 0.95, z), 90, Vector2(1.7, 3.1), hierro, Vector2(0.1, 0.32), 0.9 if z != -5.8 else 0.0)
	for datos: Array in [[-1.75, -0.6, 1.15], [1.75, -0.6, 1.25], [-1.75, -11.0, 1.2], [1.75, -11.0, 1.1], [4.9, -4.2, 1.2], [4.9, -7.4, 1.3]]:
		deco.apoyar("planta", Vector3(datos[0], 0, datos[1]), datos[0] * 70.0, datos[2])
	for datos: Array in [["flores", -4.9, -4.0, 1.3], ["flores", -4.85, -7.6, 1.4], ["calabaza", -4.8, -7.1, 1.1], ["calabaza", 3.0, -10.9, 0.9], ["flores", 3.4, -0.7, 1.3], ["setas", -3.0, -0.5, 1.2]]:
		deco.poner(datos[0], Vector3(datos[1], 0, datos[2]), datos[1] * 50.0, datos[3])
	deco.colgar("jaula", Vector3(3.6, 4.3, -5.8), 1.0, 20, 1.3)
	deco.poner("fantasmita", Vector3(-4.3, 2.3, -10.4), 60, 1.1)
	deco.poner("aplique", Vector3(5.38, 2.0, -8.4), -90, 1.15)
	deco.poner("aplique", Vector3(5.38, 2.0, -3.2), -90, 1.15)
	deco.rotulo("Las plantas tienen hambre.\nNo os paréis.", Vector3(5.37, 2.9, -8.4), -90, 0.15, Color("d8ffb0"), 2.0)
	deco.niebla(Vector3(0, 0, -5.8), Vector2(10.4, 11.2), Color("7fd8b0"), 0.22, 1)
	Casa.llama(zona, Vector3(0, 3.2, -5.8), Color("b8ffc8"), 2.3, 8.0)
	Casa.luz(zona, Vector3(-4.2, 2.2, -5.8), Color("8fb4ff"), 1.5, 6.0)
	deco.rincones(1.0)
	deco.polvo(110, Color("c8ffb0"), 0.8)
	deco.cerrar()


# Aquí acaba lo que nadie quiere tirar. Buen sitio para hacerse pasar por perchero.
func _trastero() -> void:
	var tam := Vector3(10.8, 4.4, 11.6)
	var madera := Casa.madera(Color("7a4f3c"))
	var deco := _zona("Trastero", Vector3(5.6, 0, -5.8), tam, Casa.papel(Color("4a3036"), Color("76484a"), Color("7a4f3c"), 1.0, 0.6, 1, Color("c98d4a")), Casa.suelo(0, Color("92634c"), Color("4c3230")), Casa.techo(3, Color("5a3c30"), Color("33211f")), madera, {"delante": [5.4], "detras": [5.4], "izquierda": [5.8]}, Color("ffb866"))
	var zona := _zonas[-1]
	Casa.vigas(zona, tam, Vector2(0, 2.3), madera, Vector2(0.24, 0.26))
	for z: float in [-2.75, -8.85]:
		Casa.mueble(zona, "libreria", Vector3(0, 0, z), 0 if z > -5.0 else 180, 1.1)
		Casa.mueble(zona, "libreria", Vector3(0, 0, z + (-0.5 if z > -5.0 else 0.5)), 180 if z > -5.0 else 0, 1.1)
	Casa.mueble(zona, "armario", Vector3(-3.1, 0, -3.3), 90)
	Casa.mueble(zona, "armario", Vector3(3.2, 0, -8.2), -90)
	Casa.mueble(zona, "armario", Vector3(4.95, 0, -5.4), -90)
	Casa.mueble(zona, "espejo", Vector3(-4.9, 0, -8.6), 70, 1.1)
	Casa.mueble(zona, "piano", Vector3(1.9, 0, -5.75), 100)
	Casa.mueble(zona, "biombo", Vector3(3.25, 0, -3.0), 65, 1.05)
	Casa.mueble(zona, "biombo", Vector3(-3.0, 0, -8.7), 115, 1.05)
	Casa.mueble(zona, "baul", Vector3(-4.75, 0, -4.1), 80, 1.15)
	Casa.mueble(zona, "baul", Vector3(4.6, 0, -10.7), -150, 1.1)
	for datos: Array in [["barril", 4.7, -1.0, 0.0, 1.0], ["barril", 3.95, -0.7, 40.0, 0.95], ["globo", -4.6, -1.1, 30.0, 1.1], ["caballito", -1.9, -5.0, 215.0, 1.2], ["caja_sorpresa", -4.75, -10.7, 45.0, 1.1], ["contrabajo", -2.7, -11.1, 10.0, 1.0], ["regalos", 2.7, -11.0, 0.0, 1.1], ["castillo_carton", -4.95, -6.4, 90.0, 0.85], ["saco", 2.6, -0.6, 0.0, 1.2]]:
		deco.apoyar(datos[0], Vector3(datos[1], 0, datos[2]), datos[3], datos[4])
	# Percheros de verdad, con sus sombreros. O eso dicen.
	var gorros := ["chistera", "gorro_fiesta", "", "chistera", "", "gorro_fiesta"]
	var sitios := [Vector3(-2.2, 0, -0.75), Vector3(4.85, 0, -3.9), Vector3(-1.75, 0, -7.2), Vector3(-4.95, 0, -7.4), Vector3(-3.8, 0, -11.2), Vector3(-4.85, 0, -9.7)]
	for i in sitios.size():
		deco.apoyar("perchero", sitios[i], i * 77.0)
		if gorros[i]:
			deco.poner(gorros[i], sitios[i] + Vector3(0, 1.84, 0), i * 40.0, 1.35)
	deco.poner("barril", Vector3(4.4, 0.88, -0.85), 20, 0.85)
	deco.poner("gramofono", Vector3(-4.75, 0.82, -4.1), 100, 0.95)
	deco.poner("oso", Vector3(4.6, 0.8, -10.7), 200, 1.1)
	deco.poner("libros", Vector3(1.9, 1.48, -5.6), 30, 1.0)
	deco.poner("palmatoria", Vector3(1.85, 1.48, -6.2), 60, 1.2)
	deco.poner("busto", Vector3(0.0, 2.94, -3.0), 0, 0.95)
	deco.poner("gato", Vector3(0.1, 3.35, -8.6), 180, 1.0)
	deco.poner("escoba", Vector3(-5.2, 0, -2.6), 0, 1.0, Color.WHITE, true, Vector3(0, 0, -9))
	deco.poner("arania", Vector3(-3.6, 3.3, -6.4), 60, 1.3)
	deco.obra.caja(Vector3(-3.6, 3.85, -6.4), Vector3(0.012, 1.1, 0.012), deco.oro)
	for datos: Array in [[-2.9, -1.6], [2.9, -5.2], [-2.6, -9.9], [2.7, -10.0]]:
		deco.colgar("farol", Vector3(datos[0], 4.2, datos[1]), 0.6)
	deco.poner("aplique", Vector3(-5.38, 2.1, -8.0), 90, 1.1)
	deco.poner("aplique", Vector3(5.38, 2.1, -7.9), -90, 1.1)
	deco.rotulo("Objetos perdidos.\nY personas.", Vector3(5.37, 2.7, -2.2), -90, 0.19, Color("ffd48a"), -3.0)
	Casa.llama(zona, Vector3(-2.4, 2.9, -4.6), Color("ffc080"), 2.2, 7.5)
	Casa.llama(zona, Vector3(2.4, 2.9, -8.4), Color("ffb070"), 2.2, 7.5)
	deco.rincones(1.3)
	deco.polvo(120, Color("ffd9a0"), 0.7)
	deco.cerrar()


# Ningún reloj da la misma hora. Ninguno quiere que salgáis.
func _galeria_de_relojes() -> void:
	var tam := Vector3(22, 4.4, 5.4)
	var madera := Casa.madera(Color("4f5a88"))
	var deco := _zona("Relojes", Vector3(0, 0, -17.8), tam, Casa.papel(Color("183a58"), Color("2a6488"), Color("4f5a88"), 1.0, 0.5, 1, Color("c9a45a")), Casa.suelo(1, Color("9aa6c8"), Color("29365c"), 0.9), Casa.techo(2, Color("16294a"), Color("33557a"), Vector2(2.2, 2.7)), madera, {"delante": [5.4, 16.6], "detras": [11.0]}, Color("a8e0ff"))
	var zona := _zonas[-1]
	var seda := Casa.tela(Color("2f5f9a"))
	deco.pintar([seda])
	for lado: float in [-1.0, 1.0]:
		for datos: Array in [[2.7, -5.12, 0.0, 1.0], [3.6, -5.12, 0.0, 1.12], [4.55, -5.12, 0.0, 0.94], [7.7, -5.12, 0.0, 1.06], [8.65, -5.12, 0.0, 1.16], [1.0, -0.3, 180.0, 1.0], [2.0, -0.3, 180.0, 1.12]]:
			deco.apoyar("reloj", Vector3(lado * datos[0], 0, datos[1]), datos[2], datos[3])
		deco.colgar("lampara", Vector3(lado * 5.6, 4.3, -2.7), 1.35, 10.0, 1.1)
		Casa.llama(zona, Vector3(lado * 5.6, 2.8, -2.7), Color("a8dcff"), 2.1, 7.6)
		deco.apoyar("mesa_larga", Vector3(lado * 3.35, 0, -2.6), 90, 1.0)
		deco.poner("candelabro", Vector3(lado * 3.35, 0.93, -2.6), 90, 0.5)
		deco.poner("jarron", Vector3(lado * 3.35, 0.93, -3.35), 0, 1.0)
		deco.poner("libros", Vector3(lado * 3.35, 0.93, -1.9), lado * 40.0, 1.1)
		deco.apoyar("armadura", Vector3(lado * 1.6, 0, -4.95), -lado * 10.0)
		deco.ventana(Vector3(lado * 11.0, 1.05, -2.7), -lado * 90.0, Vector2(1.6, 2.9), madera, Vector2(0.1, 0.3), 0.9)
		deco.cortinas(Vector3(lado * 11.0, 4.05, -2.7), -lado * 90.0, 2.8, 3.9, seda)
		deco.apoyar("butaca", Vector3(lado * 8.5, 0, -2.3), lado * 80.0, 1.15)
		deco.apoyar("butaca", Vector3(lado * 8.5, 0, -3.2), lado * 100.0, 1.15)
		deco.poner("aplique", Vector3(lado * 7.7, 2.7, -0.02), 180, 1.1)
		deco.cuadro(Vector3(lado * 9.2, 2.2, -0.01), 180, Vector2(1.0, 1.25), 8 if lado < 0 else 11, lado > 0, lado * 3.0)
		deco.poner("angelote", Vector3(lado * 1.35, 3.05, -5.2), lado * -20.0, 0.8, Color("c4d0ea"))
	deco.apoyar("telescopio", Vector3(-10.0, 0, -2.7), 90)
	deco.apoyar("globo", Vector3(10.1, 0, -4.7), 30, 1.1)
	deco.alfombra(Vector3(0, 0, -2.7), Vector2(3.6, 3.6), Color("1f3f78"), Color("d2b05c"), Color("16224c"), true, 0.0, 0.9)
	deco.cuadro(Vector3(0, 2.35, -0.01), 180, Vector2(1.1, 1.35), 6, true, 0.0)
	_rotulos.append(deco.rotulo("Salida", Vector3(0, 3.35, -5.36), 0, 0.42, Color("5f6f9a"), 0.0))
	deco.poner("murcielago", Vector3(-7.0, 4.36, -3.6), 20, 1.1)
	deco.poner("murcielago", Vector3(-6.7, 4.36, -3.5), -30, 0.9)
	deco.poner("fantasmita", Vector3(9.9, 2.5, -4.5), -40, 1.2)
	deco.rincones(1.1)
	deco.polvo(80, Color("b8d8ff"), 0.5)
	deco.cerrar()


# Donde el malo elige a quién va a ser. Nadie más lo ve.
func _camerino() -> void:
	var tam := Vector3(9.6, 3.6, 5.6)
	var madera := Casa.madera(Color("7a3a3c"))
	var deco := _zona("Camerino", Vector3(0, 0, 6.0), tam, Casa.papel(Color("4c1730"), Color("7c2a44"), Color("7a3a3c"), 1.0, 0.8, 0, Color("d69a4c")), Casa.suelo(0, Color("9a604a"), Color("5a3030")), Casa.techo(3, Color("4a2c30"), Color("2c181f")), madera, {"detras": [4.8]}, Decorado.CALIDA)
	var rojo := Casa.tela(Color("a81f3a"))
	deco.pintar([rojo])
	deco.apoyar("baul", Vector3(-4.2, 0, -1.4), 60)
	deco.apoyar("perchero", Vector3(4.2, 0, -1.2), 20)
	deco.poner("mascaras", Vector3(0, 3.05, -5.52), 0, 0.9)
	deco.cerrar()
	_cortina = Node3D.new()
	_zonas[-1].add_child(_cortina)
	var telas := Obra.new()
	for i in 6:
		telas.cortina(Transform3D(Basis.IDENTITY, Vector3(-4.0 + i * 1.6, 0.02, -5.3)), 1.6, 3.4, rojo)
	telas.cerrar(_cortina, false)


# Lo poco que se ve al abrirse la salida: el jardín, y la libertad.
func _porche() -> void:
	var z := -medidas.z - Casa.ENTRE
	Casa.caja(self, Vector3(0, -0.1, z - 2.0), Vector3(5, 0.2, 4.0), Casa.color(Color("8a7a70")))
	var cielo := Casa.color(Color("ffb27a"))
	cielo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cielo.disable_fog = true
	Casa.caja(self, Vector3(0, 2.0, z - 3.6), Vector3(7, 5, 0.1), cielo)
	for lado: float in [-1.0, 1.0]:
		Casa.caja(self, Vector3(lado * 2.4, 1.5, z - 1.9), Vector3(0.1, 3.4, 3.6), cielo)
		Casa.mueble(self, "farola", Vector3(lado * 1.2, 0, z - 2.4), 0, 0.8, false)


# ---------- Quién es quién ----------

func soy_malo() -> bool:
	return malo != 0 and malo == partida.yo().id


func _libre(id: int) -> bool:
	return id != malo and not _colgados.has(id) and not _salvados.has(id)


func _visitas() -> Array[Jugador]:
	return partida.jugadores().filter(func(j: Jugador) -> bool: return j.id != malo)


func letrero() -> String:
	return ""


func sitio(puesto: int) -> Vector3:
	return position + Vector3(-1.35 + 0.9 * puesto, 0.02, -2.9)


func premios() -> Array:
	return [["Guardarropa del año", "colgadas", 2], ["Descuelga como nadie", "rescates", 1], ["Faro de la costa", "deslumbres", 2], ["Coleccionista de percheros", "capturas", 3], ["Servicio a domicilio", "porciones", 3]]


func quien_habla(de: String) -> Node3D:
	var actor := partida.jugador(malo)
	return actor.figura if de != "abelardo" and actor else cuadro


## Hay camino recto entre dos puntos, sin paredes ni muebles altos.
func _a_la_vista(desde: Vector3, hasta: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1)).is_empty()


# ---------- Jugador 1: la partida ----------

func presentar() -> void:
	malo = partida.malo_de_turno()
	var visitas := clampi(partida.jugadores().size() - 1, 1, 3)
	var sitios := range(SITIOS.size())
	sitios.shuffle()
	todos("reparto", [malo, sitios.slice(0, PORCIONES[visitas]), PARA_ESCONDERSE])
	await esperar(1.6)
	await decir("abelardo", "Hoy el monstruo es de los vuestros: se está vistiendo ahí detrás. Yo que vosotros me escondía.")
	await decir("abelardo", "Cuando salga, aparecerá la pizza en %d porciones, por toda el ala. Juntadlas y se abrirán las dos salidas." % PORCIONES[visitas])
	while _quedan > 0.0 and partida.jugador(malo):
		await esperar(0.1)
	if cual < 0:
		todos("elige", randi() % MONSTRUOS.size())


func dirigir() -> void:
	var visitas := clampi(partida.jugadores().size() - 1, 1, 3)
	todos("suelta", SEGUNDOS[visitas])
	soltar("abelardo", MONSTRUOS[cual].sale)
	var avisado := false
	while not _acabado:
		await esperar(0.2)
		_otro_reloj += 0.2
		if _otro_reloj > 4.0:
			_otro_reloj = 0.0
			todos("reloj", _quedan)
		var cazador := partida.jugador(malo)
		if not _cerrado and not _abierta and cazador and cazador.global_position.z < position.z - 1.6:
			_cerrado = true
			todos("cierra", 0)
		if _quedan < 60.0 and not avisado and not _abierta:
			avisado = true
			soltar("abelardo", "Queda un minuto. La pizza ya está tibia, como mis sentimientos.")
		if _quedan <= 0.0:
			_acabar(not _salvados.is_empty(), "La pizza se ha helado")
		else:
			_mirar_si_acaba()


func _mirar_si_acaba() -> void:
	if _acabado:
		return
	if not partida.jugador(malo):
		_acabar(true, "El monstruo se ha ido a su casa")
		return
	var visitas := _visitas()
	if visitas.any(func(j: Jugador) -> bool: return _libre(j.id)):
		return
	if not _salvados.is_empty():
		_acabar(true, "Han escapado")
	elif visitas.size() != 1 or _sueltas >= SUELTAS:
		_acabar(false, "No queda nadie que cuelgue abrigos")


func _acabar(ganan: bool, motivo: String) -> void:
	_acabado = true
	var lista: Array = []
	for alguien in _visitas():
		lista.append([alguien.id, _salvados.has(alguien.id), partida.cuenta("porciones", alguien.id), partida.cuenta("rescates", alguien.id)])
	todos("fin", [ganan, motivo, lista])


func celebrar() -> void:
	await esperar(1.5)
	if not partida.jugador(malo):
		await decir("abelardo", "Se ha ido sin despedirse. Y luego dicen que el maleducado soy yo.")
	elif _salvados.size() == _visitas().size():
		await decir("abelardo", "Se van. Todos. Nadie se queda nunca a la sobremesa.")
	elif not _salvados.is_empty():
		await decir("abelardo", "Unos se van y otros me sujetan el sombrero. Así es la amistad.")
	elif _colgados.size() < _visitas().size():
		await decir("abelardo", "Helada. Pues os quedáis a desayunar. Hay pizza.")
	else:
		await decir("abelardo", "Trescientos años esperando, y por fin tengo guardarropa.")
	await esperar(3.5)


func al_avisar(id: int, clave: String, datos: Variant) -> void:
	if _acabado: # llega tarde: ya están posando para la foto
		return
	match clave:
		"elige":
			if id == malo and cual < 0 and datos is int and datos >= 0 and datos < MONSTRUOS.size():
				todos("elige", datos)
		"coge":
			if _corre and not _acabado and _libre(id) and _porciones.has(datos):
				partida.apuntar(id, "porciones")
				todos("porcion", [datos, id])
				if _porciones.is_empty():
					todos("salida", maxf(_quedan, PROPINA))
					soltar("abelardo", "La última. Se abren la salida del fondo y la de artistas. Corred, desagradecidos.")
		"atrapa":
			var presa := partida.jugador(datos)
			var cazador := partida.jugador(malo)
			if id == malo and _corre and not _acabado and presa and _atrapable(datos) and presa.global_position.distance_to(cazador.global_position) < 6.0:
				partida.apuntar(datos, "colgadas")
				partida.apuntar(malo, "capturas")
				todos("cuelga", datos)
				soltar("abelardo", _con_nombre(CUELGA.pick_random(), presa.nombre()))
				if _visitas().size() == 1 and _sueltas < SUELTAS:
					_descolgar_solo(datos)
				_mirar_si_acaba()
		"tiron":
			if _libre(id) and _colgados.has(datos):
				var lleva: Array = _tirones.get(datos, [0, 0.0])
				var van: int = (lleva[0] if _t - float(lleva[1]) < CADUCA else 0) + 1
				_tirones[datos] = [van, _t]
				if van >= TIRONES:
					partida.apuntar(id, "rescates")
					todos("descuelga", datos)
					soltar("abelardo", _con_nombre(DESCUELGA.pick_random(), partida.nombre_de(datos)))
				else:
					todos("tiron", [datos, van])
		"poder":
			if id == malo and _corre and datos is Array:
				todos("poder", datos.filter(func(uno: Variant) -> bool: return uno is int and _libre(uno)))
		"deslumbra":
			if id == malo and _corre and partida.jugador(datos):
				partida.apuntar(datos, "deslumbres")
				todos("deslumbra", datos)
				soltar(MONSTRUOS[cual].id, DESLUMBRA.pick_random())
		"psst":
			if _colgados.has(id):
				todos("psst", id)
		"fuera":
			if _abierta and _libre(id):
				_salvados[id] = true
				todos("fuera", id)
				_mirar_si_acaba()


func _con_nombre(frase: String, nombre: String) -> String:
	return frase % nombre if "%s" in frase else frase


func _descolgar_solo(id: int) -> void:
	await esperar(7.0)
	if _colgados.has(id) and not _acabado:
		_sueltas += 1
		todos("descuelga", id)
		soltar("abelardo", "Vaya. Se ha roto el gancho.")


func al_irse(id: int) -> void:
	_colgados.erase(id)
	_salvados.erase(id)
	if not _corre or _acabado:
		return
	_mirar_si_acaba()
	# Si solo queda alguien colgado y ya no hay quien tire de él, el gancho cede solo.
	var visitas := _visitas()
	if not _acabado and visitas.size() == 1 and _colgados.has(visitas[0].id):
		_descolgar_solo(visitas[0].id)


# ---------- Todos: lo que va pasando ----------

func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"reparto": _repartir(datos[0], datos[1], datos[2])
		"elige": _vestir_malo(datos)
		"suelta": _soltar_malo(datos)
		"reloj": _quedan = datos
		"porcion": _coger_porcion(datos[0], datos[1])
		"cuelga": _colgar(datos)
		"tiron": _dar_tiron(datos[0], datos[1])
		"descuelga": _descolgar(datos)
		"poder": _hacer_poder(datos)
		"deslumbra": _deslumbrar()
		"psst": _chistar(datos)
		"cierra": _cerrar_camerino()
		"salida": _abrir_salida(datos)
		"fuera": _escapar(datos)
		"fin": _terminar(datos[0], datos[1], datos[2])


func _repartir(quien_malo: int, sitios: Array, segundos: float) -> void:
	malo = quien_malo
	_donde = sitios
	_total = sitios.size()
	_quedan = segundos
	_tope = segundos
	_hacer_panel()
	var mio := partida.yo()
	if soy_malo():
		mio.es_malo = true
		mio.linterna = false
		mio.control = Jugador.Mando.NADA
		mio.colocar(position + Vector3(4.3, 0.02, 5.66)) # detrás de la cámara
		_abrir_pasarela()
	else:
		mio.linterna = true
		mio.control = Jugador.Mando.LIBRE
		partida.marcador.gritar("¡A esconderse!", Estilo.PIZZA, 1.2)
	_poner_nombres()


# El malo no ve los nombres: descubrirían a quien se agacha detrás de un seto.
func _poner_nombres() -> void:
	for alguien in partida.jugadores():
		if not alguien.es_mio:
			alguien.ver_nombre(not soy_malo() and alguien.id != malo, _colgados.has(alguien.id) and not soy_malo())


func _poner_porcion(i: int) -> void:
	var nodo := usable(SITIOS[_donde[i]], _que_porcion, func(_quien: Jugador) -> void: avisar("coge", i), 0.2)
	var figura := Modelo.traer("porcion")
	figura.name = "Figura"
	figura.position.y = -0.32
	nodo.add_child(figura)
	var brillo := Halos.uno(Color(1.0, 0.72, 0.25) * 0.5, 1.5, 0.0)
	nodo.add_child(brillo)
	_porciones[i] = nodo


func _que_porcion(jugador: Jugador) -> String:
	return "Agarrar la porción" if _libre(jugador.id) and not jugador.a_saltos and not _baila.has(jugador.id) else ""


func _coger_porcion(i: int, id: int) -> void:
	if not _porciones.has(i):
		return
	_porciones[i].queue_free()
	_porciones.erase(i)
	var quien := partida.jugador(id)
	if quien:
		Sonido.en(quien, "coger", 0.0)
		quien.mostrar("¡Ñam!", Estilo.PIZZA)
	Sonido.efecto("risa_sube", -7.0, 0.9 + 0.06 * (_total - _porciones.size()))
	_pintar_panel()


# El camerino es la otra salida, pero solo al final: dentro no vale esconderse.
func _cerrar_camerino() -> void:
	_cerrado = true
	entrada.cerrar(false)
	var mio := partida.yo()
	if mio.global_position.z > position.z - 0.5 and not soy_malo():
		mio.colocar(position + Vector3(0, 0.02, -1.4))


# Dos salidas, una en cada punta: el monstruo no puede taparlas a la vez.
func _abrir_salida(segundos: float) -> void:
	_abierta = true
	_quedan = segundos
	_tope = maxf(_tope, segundos)
	puerta.abrir()
	entrada.abrir()
	Casa.luz(self, Vector3(0, 2.0, -medidas.z - 1.4), Color("ffc890"), 4.0, 9.0)
	Casa.luz(self, Vector3(0, 2.0, 1.5), Color("ffc890"), 3.0, 7.0)
	for letras in _rotulos:
		letras.modulate = Color("ffe28a")
		letras.outline_modulate = Color("a8461f")
	Sonido.efecto("campanada", -4.0)
	partida.marcador.gritar("¡Salida abierta!" if not soy_malo() else "¡Que se escapan!", Estilo.ECTO if not soy_malo() else Estilo.ROJO, 1.4)
	_pintar_panel()


# ---------- El malo se viste ----------

# Los seis en fila, como en un desfile. Solo existe en la pantalla de quien elige.
func _abrir_pasarela() -> void:
	for zona in _zonas:
		zona.visible = zona.name == "Camerino"
	_pasarela = Node3D.new()
	_pasarela.position = Vector3(0, 0, 1.35)
	add_child(_pasarela)
	for i in MONSTRUOS.size():
		var figura := Muneco.new()
		_pasarela.add_child(figura)
		figura.cargar(MONSTRUOS[i].id)
		figura.position.x = (i - 2.5) * 1.45
		figura.set_meta("pie", figura.position)
	Casa.luz(_pasarela, Vector3(0, 2.9, 2.2), Color("ffb890"), 1.1, 7.0)
	_foco = Casa.foco(_pasarela, Vector3(0, 3.3, 3.2), Vector3(0, 1.0, 0.6), Color("fff0d0"), 5.0, 8.0, 21.0)
	_carta = VBoxContainer.new()
	_carta.add_theme_constant_override("separation", 4)
	Marcador.colocar(partida.marcador.capa, _carta, 0.5, 1.0, 0, -150) # por encima de los subtítulos
	_elegido = randi() % MONSTRUOS.size()
	_probar(0)


func _probar(paso: int) -> void:
	_elegido = wrapi(_elegido + paso, 0, MONSTRUOS.size())
	var datos := MONSTRUOS[_elegido]
	for viejo in _carta.get_children():
		viejo.queue_free()
	var frases := [
		Estilo.texto("‹  %s  ›" % datos.nombre, 44, Estilo.PIZZA, 1.2, 14),
		Estilo.texto("%s. %s" % [datos.poder, datos.que], 23, Estilo.HUESO, 0.5, 8),
		Estilo.texto("A y D cambian de monstruo. Espacio lo elige.", 18, Estilo.SUAVE, 0.3, 6),
	]
	for letra: Label in frases:
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_carta.add_child(letra)
	Sonido.efecto("clic" if paso else "orden", -8.0, 0.9 + _elegido * 0.05)


func _mover_pasarela(delta: float) -> void:
	for i in MONSTRUOS.size():
		var figura := _pasarela.get_child(i) as Muneco
		var pie: Vector3 = figura.get_meta("pie")
		var quiere := pie + (Vector3(0, 0, 0.95) if i == _elegido else Vector3.ZERO)
		figura.position = figura.position.lerp(quiere, 1.0 - exp(-9.0 * delta))
		figura.flota = 0.05 if i == _elegido else 0.0
	var diana := (_pasarela.get_child(_elegido) as Node3D).position
	Casa.apuntar(_foco, Vector3(diana.x * 0.6, 3.3, 3.4), diana + Vector3.UP * 1.1)
	_ojo_x = lerpf(_ojo_x, diana.x * 0.42, 1.0 - exp(-5.0 * delta))
	partida.yo().mirar_desde(Transform3D(Basis.from_euler(Vector3(-0.09, -_ojo_x * 0.05, 0)), Vector3(_ojo_x, 1.75, 5.75)), 64.0)


func _vestir_malo(elegido: int) -> void:
	cual = elegido
	var datos := MONSTRUOS[cual]
	var quien := partida.jugador(malo)
	if not quien:
		return
	quien.convertir(datos.id)
	_brillo = Casa.luz(quien, Vector3(0, 1.3, -0.5), datos.luz, 1.5, 4.5)
	_brillo.visible = not soy_malo()
	_poner_nombres()
	if soy_malo():
		quien.manos.vestir(datos)
		_carta.queue_free()
		_carta = null
		partida.marcador.gritar(datos.nombre, Estilo.PIZZA, 1.0)
		(_pasarela.get_child(cual) as Muneco).botar(0.35)
		Sonido.efecto("risa_" + str(datos.id), -4.0)


func _soltar_malo(segundos: float) -> void:
	_corre = true
	_quedan = segundos
	_tope = segundos
	_cortina.visible = false
	entrada.abrir()
	for i in _total:
		_poner_porcion(i)
	_pintar_panel()
	Sonido.musica("caza", 0.6)
	var datos := MONSTRUOS[cual]
	if soy_malo():
		for zona in _zonas:
			zona.visible = true
		if _pasarela:
			_pasarela.queue_free()
			_pasarela = null
		var mio := partida.yo()
		mio.mirar_desde()
		mio.colocar(position + Vector3(0, 0.02, 2.6))
		mio.control = Jugador.Mando.LIBRE
		mio.ritmo = RITMO_MALO
		_hacer_ficha(datos)
		partida.marcador.gritar("¡A por ellos!", Estilo.ROJO, 0.9)
	else:
		partida.marcador.gritar("¡Que viene!", Estilo.ROJO, 0.9)
		partida.yo().sacudir(0.8)
		partida.marcador.poner_nota("Alúmbrale la cara con la linterna: lo deja sin ver un momento", 6.0)


# ---------- Atrapar, colgar y descolgar ----------

func _unhandled_input(evento: InputEvent) -> void:
	if _acabado and partida and not partida.pausa and evento is InputEventKey and evento.pressed and evento.physical_keycode == KEY_G:
		_guardar_foto()
	if partida == null or partida.pausa or _acabado:
		return
	var mio := partida.yo()
	if _colgados.has(mio.id):
		if evento.is_action_pressed("usar") and _chisto <= 0.0:
			_chisto = 3.0
			avisar("psst")
		return
	if not soy_malo():
		return
	if cual < 0:
		if _carta == null:
			return
		if evento.is_action_pressed("izquierda") or evento.is_action_pressed("flecha_izquierda"):
			_probar(-1)
		elif evento.is_action_pressed("derecha") or evento.is_action_pressed("flecha_derecha"):
			_probar(1)
		elif evento.is_action_pressed("saltar") or evento.is_action_pressed("usar"):
			avisar("elige", _elegido)
	elif _corre and mio.control == Jugador.Mando.LIBRE:
		if evento.is_action_pressed("lanzar") and not Jugador.clic_para_mirar(evento) or evento.is_action_pressed("usar"):
			_atrapar()
		elif evento.is_action_pressed("linterna"):
			_usar_poder()


func _atrapable(id: int) -> bool:
	return _libre(id) and _intocables.get(id, 0.0) < _t


# A quién alcanzo: cerca, delante y sin una pared en medio.
func _presa() -> Jugador:
	var mio := partida.yo()
	var frente := Vector3.FORWARD.rotated(Vector3.UP, mio.giro)
	var mejor: Jugador = null
	var cerca := ALCANCE
	for alguien in _visitas():
		if not _atrapable(alguien.id):
			continue
		var hasta := alguien.global_position - mio.global_position
		hasta.y = 0.0
		var d := hasta.length()
		if d < cerca and (d < 0.8 or frente.dot(hasta / d) > 0.55) and _a_la_vista(mio.global_position + Vector3.UP * 1.5, alguien.global_position + Vector3.UP * (0.5 if alguien.agachado or alguien.a_saltos else 1.3)):
			cerca = d
			mejor = alguien
	return mejor


func _atrapar() -> void:
	if _golpe > 0.0 or (_encantados.has(malo) and MONSTRUOS[cual].id == "colmillo"):
		return
	_golpe = 0.7
	partida.yo().manos.gesto()
	var presa := _presa()
	if presa:
		avisar("atrapa", presa.id)
	else:
		Sonido.efecto("lanzar", -14.0, 0.75)


func _colgar(id: int) -> void:
	_desencantar(id)
	_desencantar(malo)
	_colgados[id] = true
	_tirones.erase(id)
	var quien := partida.jugador(id)
	if not quien:
		return
	quien.linterna = false
	quien.convertir("perchero")
	quien.figura.botar(0.45)
	Sonido.en(quien, "colgado", 2.0)
	var cazador := partida.jugador(malo)
	if cazador:
		cazador.figura.reir(CELEBRA)
		Sonido.en(cazador, "risa_" + str(MONSTRUOS[cual].id), 0.0)
	if quien.es_mio:
		quien.control = Jugador.Mando.QUIETO
		_me_miro = true
		_he_salido = false # creía haber cruzado la puerta, pero me atraparon antes
		partida.marcador.gritar("¡De perchero!", Estilo.ROJO, 1.2)
		partida.marcador.poner_nota("Pulsa E para chistar y que vengan a descolgarte" if _visitas().size() > 1 else "No hay nadie más... pero ese gancho cruje. Aguanta.", 5.0)
	elif soy_malo():
		partida.marcador.gritar("¡%s, al perchero!" % quien.nombre(), Estilo.ECTO, 0.9)
		_parar(CELEBRA)
	else:
		partida.marcador.poner_nota("Tira %d veces de %s para descolgar el perchero" % [TIRONES, quien.nombre()], 5.0)
	_poner_nombres()
	_pintar_panel()


# Después de atrapar a alguien, el malo se ríe a gusto y deja huir a los demás.
func _parar(segundos: float) -> void:
	var mio := partida.yo()
	mio.control = Jugador.Mando.QUIETO
	create_tween().tween_callback(func() -> void:
		if not _acabado:
			mio.control = Jugador.Mando.LIBRE).set_delay(segundos)


func _dar_tiron(id: int, van: int) -> void:
	_tirones[id] = [van, _t]
	var quien := partida.jugador(id)
	if quien:
		quien.figura.temblar(1.4)
		quien.figura.botar(0.12)
		Sonido.en(quien, "registrar", 0.0, 1.0 + van * 0.08)


func _descolgar(id: int) -> void:
	_colgados.erase(id)
	_tirones.erase(id)
	_intocables[id] = _t + RESPIRO
	var quien := partida.jugador(id)
	if not quien:
		return
	quien.convertir()
	quien.figura.botar(0.35)
	Sonido.en(quien, "pop", 2.0)
	if quien.es_mio:
		_me_miro = false
		quien.mirar_desde()
		quien.control = Jugador.Mando.LIBRE
		quien.linterna = true
		quien.ritmo = 1.3
		create_tween().tween_callback(func() -> void: quien.ritmo = 1.0).set_delay(RESPIRO)
		partida.marcador.gritar("¡Libre! ¡Corre!", Estilo.ECTO, 0.9)
	_poner_nombres()
	_pintar_panel()


func _chistar(id: int) -> void:
	var quien := partida.jugador(id)
	if quien:
		Sonido.en(quien, "voz_se", 2.0, 1.7, "Voces")
		quien.figura.temblar(0.7)
		if not soy_malo() and not quien.es_mio:
			quien.mostrar("¡Psst!", quien.personaje().color)


## Lo que se puede hacer con otra persona: tirar de ella si es un perchero.
func que_hacer_con(otro: Jugador) -> String:
	var mio := partida.yo()
	if not _colgados.has(otro.id) or not _libre(mio.id) or mio.a_saltos or _baila.has(mio.id):
		return ""
	var lleva: Array = _tirones.get(otro.id, [0, 0.0])
	return "Tirar de %s (%d de %d)" % [otro.nombre(), lleva[0] if _t - float(lleva[1]) < CADUCA else 0, TIRONES]


func hacer_con(otro: Jugador) -> void:
	avisar("tiron", otro.id)


func _escapar(id: int) -> void:
	_desencantar(id) # si no, al acabarse el hechizo volvería a andar por la casa
	_salvados[id] = true
	var quien := partida.jugador(id)
	Sonido.efecto("premio", -6.0)
	if quien:
		quien.visible = false
		if quien.es_mio:
			quien.control = Jugador.Mando.QUIETO
			quien.linterna = false
			quien.clavado = true
			partida.marcador.gritar("¡A salvo!", Estilo.ECTO, 1.6)
			partida.marcador.poner_nota("Ahora mira cómo les va a los demás. Y cómete tu parte.", 6.0)
		else:
			partida.marcador.poner_nota("%s ha escapado" % quien.nombre(), 3.0)
	_pintar_panel()


# ---------- Los poderes ----------

func _usar_poder() -> void:
	if _recarga > 0.0:
		partida.marcador.poner_nota("Todavía no: te falta aire", 1.2)
		return
	var datos := MONSTRUOS[cual]
	var mio := partida.yo()
	var victimas: Array = []
	for alguien in _visitas():
		var hasta := alguien.global_position + Vector3.UP - mio.ojos()
		var d := hasta.length()
		var delante := mio.frente().dot(hasta / maxf(d, 0.01))
		if _libre(alguien.id) and d < 9.0 and (delante > 0.45 or datos.id == "evaristo") and _a_la_vista(mio.ojos(), alguien.global_position + Vector3.UP):
			victimas.append(alguien.id)
	if victimas.is_empty() and datos.id in ["remedios", "evaristo"]:
		partida.marcador.poner_nota("Aquí no te ve nadie: guárdalo", 1.6)
		return
	_recarga = datos.espera
	mio.manos.gesto()
	avisar("poder", victimas)


func _hacer_poder(victimas: Array) -> void:
	var quien := partida.jugador(malo)
	var datos := MONSTRUOS[cual]
	if not quien or _acabado:
		return
	match datos.id:
		"trasto":
			_apagon(datos.dura)
		"remedios":
			quien.figura.gesto_lanzar(0.5)
			for id: int in victimas:
				_hacer_sapo(id, datos.dura)
		"evaristo":
			Sonido.en(quien, "temazo", 5.0)
			for id: int in victimas:
				_hacer_bailar(id, datos.dura)
		"colmillo":
			_volar(quien, datos.dura)
		"paquito":
			_desaparecer(quien, datos.dura)
		"condesa":
			Sonido.en(quien, "gallo", 7.0)
			quien.figura.temblar(1.5)
			if soy_malo():
				for alguien in _visitas():
					if _libre(alguien.id):
						alguien.ver_nombre(true, true)
				create_tween().tween_callback(_poner_nombres).set_delay(datos.dura)
			elif quien.global_position.distance_to(partida.yo().global_position) < 9.0:
				partida.yo().sacudir(1.4)


# Mientras dura un hechizo se sabe a quién le toca deshacerse de él.
func _encantar(id: int, segundos: float) -> void:
	if _encantados.has(id):
		_encantados[id].kill()
	var paso := create_tween()
	paso.tween_callback(_desencantar.bind(id)).set_delay(segundos)
	_encantados[id] = paso


func _desencantar(id: int) -> void:
	if not _encantados.has(id):
		return
	_encantados[id].kill()
	_encantados.erase(id)
	_baila.erase(id)
	var quien := partida.jugador(id)
	if not quien:
		return
	quien.a_saltos = false
	quien.vista = Jugador.OJOS
	quien.figura.pose = Muneco.Pose.NINGUNA
	var suya: String = MONSTRUOS[cual].id if id == malo else ""
	if quien.convertido != suya:
		quien.convertir(suya)
	if id == malo:
		_brillo.visible = not soy_malo()
	if quien.es_mio:
		_me_miro = false
		quien.mirar_desde()
		quien.ritmo = RITMO_MALO if id == malo else 1.0
		if quien.control != Jugador.Mando.NADA:
			quien.control = Jugador.Mando.LIBRE
		Sonido.efecto("pop", -6.0)


func _hacer_sapo(id: int, segundos: float) -> void:
	var quien := partida.jugador(id)
	if not quien:
		return
	_encantar(id, segundos)
	quien.convertir("sapo", 1.5)
	quien.a_saltos = true
	quien.vista = 0.55
	Sonido.en(quien, "hechizo", 2.0)
	if quien.es_mio:
		quien.ritmo = 0.62
		quien.manos.visible = false
		partida.marcador.gritar("¡Croac!", Color("b8f06a"), 0.8)
	else:
		quien.mostrar("¡Croac!", Color("b8f06a"))


func _hacer_bailar(id: int, segundos: float) -> void:
	var quien := partida.jugador(id)
	if not quien:
		return
	_encantar(id, segundos)
	_baila[id] = true
	if quien.es_mio:
		quien.control = Jugador.Mando.QUIETO
		_me_miro = true
		partida.marcador.gritar("¡Temazo!", Color("9fd4ff"), 0.8)


func _volar(quien: Jugador, segundos: float) -> void:
	_encantar(malo, segundos)
	quien.convertir("murcielago_vuela", 1.75)
	quien.figura.position.y = 1.35
	var alas := Modelo.nueva_pintura()
	alas.set_shader_parameter("baila", 0.02)
	alas.set_shader_parameter("aletea", 0.6)
	alas.set_shader_parameter("prisa", 3.4)
	alas.set_shader_parameter("perfil", 0.5)
	Modelo.vestir(quien.figura, alas)
	Sonido.en(quien, "aleteo", 2.0)
	if quien.es_mio:
		quien.ritmo = 1.9
		quien.manos.visible = false
		quien.camara.fov = 92.0


func _desaparecer(quien: Jugador, segundos: float) -> void:
	_encantar(malo, segundos)
	quien.convertir("zapatillas", 1.2)
	_brillo.visible = false
	Sonido.en(quien, "bu", 2.0)
	if quien.es_mio:
		quien.manos.visible = false
		partida.marcador.poner_nota("No te ve nadie. Las zapatillas, sí.", 3.0)
	else:
		partida.marcador.poner_nota("¿Dónde se ha metido Paquito? Mirad al suelo.", 4.0)


func _apagon(segundos: float) -> void:
	_a_oscuras = true
	_velas(0.0)
	partida.penumbra(0.85 if soy_malo() else 0.13, 0.15)
	Sonido.efecto("apagon", -3.0)
	var paso := create_tween()
	paso.tween_interval(segundos)
	paso.tween_callback(func() -> void:
		_a_oscuras = false
		partida.penumbra(1.0, 0.8))
	paso.tween_method(_velas, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_BOUNCE)


func _velas(cuanto: float) -> void:
	for zona in _zonas:
		(zona.get_meta("decorado") as Decorado).avivar(cuanto)
		for luz: Node in zona.find_children("*", "OmniLight3D", false, false):
			if luz.get("viva") != null:
				luz.set("viva", cuanto)


# Una linterna en plena cara. Luego el malo se pone las gafas de sol.
func _mirar_si_deslumbran(delta: float) -> void:
	if _gafas > 0.0:
		return
	var mio := partida.yo()
	var ojos := mio.ojos()
	for alguien in _visitas():
		var hacia := ojos - alguien.ojos()
		var d := hacia.length()
		if not alguien.linterna or not _libre(alguien.id) or d > VER_LINTERNA or d < 0.3:
			continue
		hacia /= d
		if alguien.frente().dot(hacia) > 0.965 and mio.frente().dot(-hacia) > 0.35 and _a_la_vista(alguien.ojos(), ojos):
			_alumbrado += delta
			if _alumbrado > 0.3:
				_alumbrado = 0.0
				_gafas = GAFAS
				avisar("deslumbra", alguien.id)
			return
	_alumbrado = maxf(0.0, _alumbrado - delta)


func _deslumbrar() -> void:
	var quien := partida.jugador(malo)
	if not quien:
		return
	quien.figura.temblar(1.0)
	if soy_malo():
		partida.marcador.fundir(Color(1.0, 0.98, 0.88, 0.95), 2.2)
		_golpe = 2.0
		if not _encantados.has(malo):
			quien.ritmo = 0.45
			create_tween().tween_callback(func() -> void:
				if not _encantados.has(malo):
					quien.ritmo = RITMO_MALO
				partida.marcador.poner_nota("Te pones las gafas de sol", 2.0)).set_delay(2.2)


# ---------- Lo que se ve en pantalla ----------

func _hacer_panel() -> void:
	partida.marcador.limpiar_capa()
	_panel = VBoxContainer.new()
	_panel.add_theme_constant_override("separation", 2)
	_rueda = Rueda.new()
	_rueda.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel.add_child(_rueda)
	_cuantas = Estilo.texto("", 20, Estilo.HUESO, 0.5, 7)
	_cuantas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panel.add_child(_cuantas)
	Marcador.colocar(partida.marcador.capa, _panel, 0.5, 0.0, 0, 12)
	_amigos = VBoxContainer.new()
	_amigos.add_theme_constant_override("separation", 0)
	Marcador.colocar(partida.marcador.capa, _amigos, 1.0, 0.0, -24, 66)
	_pintar_panel()


func _pintar_panel() -> void:
	if not _panel:
		return
	_panel.visible = _corre
	_rueda.total = _total
	_rueda.llevan = _total - _porciones.size() if _corre else 0
	_rueda.queue_redraw()
	_cuantas.text = ("¡Que no salgan! Ni por el fondo ni por la de artistas" if soy_malo() else "¡Salid! Por el fondo o por la de artistas") if _abierta else "%d de %d porciones" % [_rueda.llevan, _total]
	for viejo in _amigos.get_children():
		viejo.queue_free()
	for alguien in _visitas():
		var como := "a salvo" if _salvados.has(alguien.id) else ("de perchero" if _colgados.has(alguien.id) else "")
		var letra := Estilo.texto(alguien.nombre() + (", " + como if como else ""), 19, Color(alguien.personaje().color, 0.55 if como else 1.0), 0.5, 6)
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_amigos.add_child(letra)


# Las teclas del malo, y lo que le falta para repetir su poder.
func _hacer_ficha(datos: Dictionary) -> void:
	_ficha = HBoxContainer.new()
	_ficha.add_theme_constant_override("separation", 10)
	_ficha.add_child(Estilo.tecla("Clic", 17))
	_ficha.add_child(Estilo.texto("Atrapar", 20, Estilo.HUESO, 0.5, 7))
	var hueco := Control.new()
	hueco.custom_minimum_size.x = 18
	_ficha.add_child(hueco)
	_ficha.add_child(Estilo.tecla("F", 17))
	_ficha.add_child(Estilo.texto(datos.poder, 20, Estilo.PIZZA, 0.6, 7))
	_barra = ProgressBar.new()
	_barra.custom_minimum_size = Vector2(130, 14)
	_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_barra.show_percentage = false
	_barra.step = 0.01
	_barra.max_value = 1.0
	_barra.add_theme_stylebox_override("background", Estilo.fondo(Color(Estilo.NOCHE, 0.85), 7, 0, Estilo.HUESO))
	_barra.add_theme_stylebox_override("fill", Estilo.fondo(Estilo.PIZZA, 6, 0))
	_ficha.add_child(_barra)
	Marcador.colocar(partida.marcador.capa, _ficha, 0.0, 1.0, 26, -140)


func _process(delta: float) -> void:
	_t += delta
	if malo == 0 or partida == null:
		return
	_quedan = maxf(0.0, _quedan - delta)
	_golpe -= delta
	_recarga = maxf(0.0, _recarga - delta)
	_gafas -= delta
	_chisto -= delta
	var mio := partida.yo()
	if not _acabado:
		if _corre:
			partida.marcador.poner_pizza(lerpf(5.0, 71.0, _quedan / _tope), "Se hiela en %d:%02d" % [int(_quedan) / 60, int(_quedan) % 60])
		else:
			partida.marcador.poner_cuenta("" if _quedan <= 0.0 else ("Te toca salir en %d" if soy_malo() else "Sale a por vosotros en %d") % ceili(_quedan))
	if _corre and partida.marcador and _quedan > 0.0:
		partida.marcador.poner_cuenta("")
	if _pasarela and _foco:
		_mover_pasarela(delta)
	for i: int in _porciones:
		var figura := _porciones[i].get_node("Figura") as Node3D
		figura.rotation.y = _t * 1.7 + i
		figura.position.y = -0.32 + sin(_t * 2.1 + i * 1.3) * 0.06
	for id: int in _baila:
		var quien := partida.jugador(id)
		if quien:
			quien.figura.pose = [Muneco.Pose.ARRIBA, Muneco.Pose.IZQUIERDA, Muneco.Pose.POLLO, Muneco.Pose.DERECHA][int(_t * 2.1) % 4]
	if _me_miro:
		_rondar(mio, mio, 2.7)
	elif _he_salido and not _acabado and partida.jugador(malo):
		_rondar(mio, partida.jugador(malo), 3.4)
	if _corre and not _acabado:
		if soy_malo():
			_mirar_si_deslumbran(delta)
			_barra.value = 1.0 - _recarga / float(MONSTRUOS[cual].espera)
			mio.aviso = ""
		elif _libre(mio.id):
			_sentir_al_malo(delta, mio)
			var por := mio.global_position.z - position.z
			if _abierta and not _he_salido and (por < -medidas.z - 0.75 or por > 0.9):
				_he_salido = true
				avisar("fuera")
	if partida.jugadores().size() != _cuantos and _panel:
		_cuantos = partida.jugadores().size()
		_poner_nombres()
		_pintar_panel()


# Una cámara que da vueltas con el ratón alrededor de alguien: yo mismo, colgado o bailando,
# o el malo, cuando ya estoy a salvo y solo miro.
func _rondar(mio: Jugador, quien: Jugador, lejos: float) -> void:
	var centro := quien.global_position + Vector3.UP * 1.35
	var rumbo := Basis.from_euler(Vector3(clampf(mio.mirada - 0.25, -1.0, 0.35), mio.giro, 0))
	var choque := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(centro, centro + rumbo.z * lejos, 1))
	if not choque.is_empty():
		lejos = maxf(0.5, centro.distance_to(choque.position) - 0.2)
	# Sin sitio detrás, se mira desde arriba para no meterse dentro de la figura.
	var sube := maxf(0.0, 1.7 - lejos) * 1.15
	var ojo := centro + rumbo.z * lejos + Vector3.UP * sube
	if sube > 0.0:
		rumbo = rumbo.rotated(rumbo.x, -atan2(sube, lejos + 0.5) * 0.85)
	mio.mirar_desde(Transform3D(rumbo, ojo), 70.0)


# El corazón va más deprisa cuanto más cerca lo tengo.
func _sentir_al_malo(delta: float, mio: Jugador) -> void:
	var quien := partida.jugador(malo)
	if not quien:
		return
	var d := mio.global_position.distance_to(quien.global_position)
	_latido -= delta
	if d < 10.0 and _latido <= 0.0:
		_latido = lerpf(0.42, 1.25, d / 10.0)
		Sonido.efecto("latido", lerpf(-3.0, -20.0, d / 10.0), lerpf(1.15, 0.9, d / 10.0))


func pintura_en(donde: Vector3) -> ShaderMaterial:
	var con: ShaderMaterial = null
	for zona in _zonas:
		var p := donde - zona.global_position
		var tam: Vector3 = zona.get_meta("medidas")
		if absf(p.x) <= tam.x * 0.5 + 0.2 and p.z <= 0.2 and p.z >= -tam.z - 0.2:
			con = (zona.get_meta("decorado") as Decorado).pintura
	return con


# ---------- El final ----------

# Mientras se esconden, solo se oye la casa.
func al_presentar() -> void:
	Sonido.musica(musica_previa, 1.5)


func al_reir() -> void:
	Sonido.musica("", 0.5)


# Quien entra cuando ya están posando lo ve desde detrás de la cámara, para no salir en medio.
func _llegar_a_la_foto() -> void:
	_acabado = true
	var mio := partida.yo()
	mio.control = Jugador.Mando.NADA
	mio.linterna = false
	mio.clavado = true
	mio.colocar(position + Vector3(0, 0.02, 4.0), PI)
	_encuadrar_la_foto(mio)
	partida.marcador.poner_cuenta("Llegas justo para la foto. La próxima es contigo.")


func _encuadrar_la_foto(mio: Jugador) -> void:
	mio.mirar_desde(Transform3D(Basis(Vector3.RIGHT, 0.05), position + Vector3(0, 1.7, -0.35)), 66.0)


# Foto de familia: quien ha ganado, delante; los percheros, de adorno.
func _terminar(ganan: bool, motivo: String, lista: Array) -> void:
	_acabado = true
	_corre = false
	_me_miro = false
	for id: int in _encantados.keys():
		_desencantar(id)
	if _a_oscuras:
		partida.penumbra(1.0, 0.3)
		_velas(1.0)
	var mio := partida.yo()
	partida.marcador.limpiar_capa()
	partida.marcador.callar()
	_panel = null
	partida.marcador.poner_cuenta("")
	partida.marcador.poner_pizza(-99.0, "")
	partida.marcador.fundir(Color.BLACK, 1.2)
	mio.control = Jugador.Mando.NADA
	mio.linterna = false
	mio.ritmo = 1.0
	mio.clavado = true
	entrada.poner(false)
	for zona in _zonas:
		zona.visible = true
	var puestos := 0
	var gente := partida.jugadores().duplicate()
	gente.sort_custom(func(a: Jugador, b: Jugador) -> bool: return a.puesto < b.puesto)
	var visitas := _visitas()
	for alguien: Jugador in gente:
		alguien.visible = true
		alguien.ver_nombre(true, false)
		var donde := Vector3(0, 0.02, -3.6) # el monstruo, en medio de sus percheros
		if alguien.id == malo:
			if ganan: # o apartado, viendo cómo se van
				donde = Vector3(visitas.size() * 0.6 + 0.75, 0.02, -4.1)
		else:
			donde = Vector3((puestos - (visitas.size() - 1) * 0.5) * 1.2 - 0.6, 0.02, -3.7) if ganan else Vector3([-1.35, 1.35, -2.5][puestos % 3], 0.02, -4.0)
			puestos += 1
		alguien.colocar(position + donde, PI)
		if alguien.id == malo:
			alguien.figura.pose = Muneco.Pose.PATOSO if ganan else Muneco.Pose.TERROR
			if not ganan:
				alguien.figura.reir(9.0)
		elif not _colgados.has(alguien.id):
			alguien.figura.pose = [Muneco.Pose.TERROR, Muneco.Pose.DIVA, Muneco.Pose.SALUDA][alguien.puesto % 3] if ganan else Muneco.Pose.TAPA
	_encuadrar_la_foto(mio)
	Sonido.efecto("premio" if ganan else "trombon", -3.0)
	if cual >= 0 and not ganan:
		Sonido.efecto("risa_" + str(MONSTRUOS[cual].id), -2.0)
	_hacer_resumen(ganan, motivo, lista)


func _hacer_resumen(ganan: bool, motivo: String, lista: Array) -> void:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 3)
	var nombre: String = MONSTRUOS[cual].nombre if cual >= 0 else "Nadie"
	var frases := [Estilo.texto("¡Ganan las visitas!" if ganan else "¡Gana %s!" % nombre, 54, Estilo.PIZZA, 1.3, 16), Estilo.texto(motivo, 22, Estilo.HUESO, 0.4, 7)]
	for fila: Array in lista:
		var quien := partida.jugador(fila[0])
		if quien:
			var datos := ["a salvo" if fila[1] else ("de perchero" if _colgados.has(fila[0]) else "se queda a dormir")]
			if fila[2]:
				datos.append("%d porci%s" % [fila[2], "ón" if fila[2] == 1 else "ones"])
			if fila[3]:
				datos.append("%d rescate%s" % [fila[3], "" if fila[3] == 1 else "s"])
			frases.append(Estilo.texto("%s: %s" % [quien.nombre(), ", ".join(datos)], 20, quien.personaje().color, 0.5, 7))
	for letra: Label in frases:
		letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caja.add_child(letra)
	Marcador.colocar(partida.marcador.capa, caja, 0.5, 0.0, 0, 24)
	_resultado = "¡Ganan las visitas!" if ganan else "¡Gana %s!" % nombre
	_pista = HBoxContainer.new()
	_pista.add_theme_constant_override("separation", 10)
	_pista.add_child(Estilo.tecla("G", 16))
	_pista.add_child(Estilo.texto("Guardar la foto", 18, Estilo.HUESO, 0.5, 6))
	Marcador.colocar(partida.marcador.capa, _pista, 1.0, 1.0, -24, -24)


# Ya están posando: solo falta el flash.
func _guardar_foto() -> void:
	if _resultado == "":
		return
	var pie := "%s Mansión Malasombra, sin devoluciones." % _resultado
	_resultado = ""
	var pato := Foto.intruso(self, get_viewport().get_camera_3d())
	await Foto.hacer(partida.marcador, pie, pato)
	if not is_inside_tree():
		return
	pato.queue_free()
	Foto.guardar()
	if is_instance_valid(_pista):
		_pista.get_child(0).hide()
		(_pista.get_child(1) as Label).text = "Foto guardada en tus descargas"


# ---------- Quien llega con la caza empezada ----------

func estado() -> Variant:
	return [malo, cual, _donde, _porciones.keys(), _colgados.keys(), _salvados.keys(), _quedan, _tope, _corre, _abierta, _cerrado, _acabado]


func poner_estado(datos: Variant) -> void:
	if not datos is Array or datos[0] == 0:
		return
	if datos[11]:
		_llegar_a_la_foto()
		return
	_repartir(datos[0], datos[2], datos[6])
	if datos[1] >= 0:
		_vestir_malo(datos[1])
	for id: int in datos[4]:
		_colgar(id)
	for id: int in datos[5]:
		_salvados[id] = true
		if partida.jugador(id):
			partida.jugador(id).visible = false
	if datos[8]:
		_soltar_malo(datos[6])
		for i in _total:
			if i not in datos[3]:
				_porciones[i].queue_free()
				_porciones.erase(i)
	_tope = datos[7]
	if datos[10] and not datos[9]:
		_cerrado = true
		entrada.poner(false)
	if datos[9]:
		_abrir_salida(datos[6])
	_pintar_panel()


## La pizza que se va completando.
class Rueda extends Control:
	var total := 8
	var llevan := 0

	func _init() -> void:
		custom_minimum_size = Vector2(84, 76)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var centro := Vector2(42, 40)
		draw_circle(centro, 37.0, Color(Estilo.NOCHE, 0.7))
		for i in total:
			var a := TAU * i / total - PI * 0.5 + 0.05
			var b := TAU * (i + 1) / total - PI * 0.5 - 0.05
			var hay := i < llevan
			var medio := Vector2.from_angle((a + b) * 0.5)
			var puntos := PackedVector2Array([centro + medio * 2.5])
			for k in 7:
				puntos.append(centro + Vector2.from_angle(lerpf(a, b, k / 6.0)) * 31.0)
			draw_colored_polygon(puntos, Estilo.PIZZA if hay else Color(Estilo.HUESO, 0.13))
			draw_arc(centro, 32.0, a, b, 8, Color("d98a3c") if hay else Color(Estilo.HUESO, 0.3), 5.0 if hay else 2.0, true)
			if hay:
				draw_circle(centro + medio * 21.0, 3.6, Color("e5402f"))
				draw_circle(centro + medio.rotated(0.22) * 12.0, 2.4, Color("e5402f"))
