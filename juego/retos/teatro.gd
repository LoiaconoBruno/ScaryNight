extends Reto
## Sala 6. Concurso de talentos ante la Condesa: se canta, se baila y se esquiva
## a la vez, cambiando de papel. Nada le hace gracia… hasta que llega la pizza.

const PULSO := 60.0 / 128.0
const ENTRADA := 8
## Golpes de cada número: 4 de preparación, 8 de un papel, 2 de cambio, 8 del otro y 2 de respiro.
const NUMERO := 24
const PARTES := [4, 14]
const NUMEROS_POR_ACTO := [2, 2, 1]
const ESCENARIO := 0.6
const FILA := -12.4
const SITIO_CONDESA := Vector3(-1.75, 0.0, -7.9)
const PAPELES := {
	"canta": ["¡CANTA!", Color("ff7a5c")], "baila": ["¡BAILA!", Color("ffc145")], "esquiva": ["¡ESQUIVA!", Color("b8f06a")],
}
const POSTURA := {
	"arriba": Muneco.Pose.ARRIBA, "abajo": Muneco.Pose.ABAJO, "izquierda": Muneco.Pose.DERECHA, "derecha": Muneco.Pose.IZQUIERDA,
	"vuelta": Muneco.Pose.VUELTA, "sapo": Muneco.Pose.CROAC, "salta": Muneco.Pose.ARRIBA, "agacha": Muneco.Pose.ABAJO,
}
const DESASTRE := [Muneco.Pose.ARMARIO, Muneco.Pose.POLLO, Muneco.Pose.ROBOT, Muneco.Pose.PATOSO]
## La familia: dónde se sienta y dónde estorba cuando sube a ayudar.
const FAMILIA := {
	"trasto": [Vector3(4.7, 0.5, -4.3), Vector3(-5.0, 1.5, -13.2)], "remedios": [Vector3(-4.6, 0.0, -4.2), Vector3(-3.5, 0.6, -14.0)],
	"evaristo": [Vector3(3.2, 0.1, -5.9), Vector3(0.0, 0.8, -14.3)], "colmillo": [Vector3(5.2, 0.0, -6.0), Vector3(3.4, 0.6, -13.9)],
	"paquito": [Vector3(-5.2, -0.25, -6.0), Vector3(5.1, 0.6, -12.7)],
}
const OFRECE := {
	"beto": "Su pizza, señora. Llevo toda la noche buscando a alguien que me firme el recibo.",
	"vane": "¿Quiere pizza? Es lo único que no se ha roto hoy. ¿La puedo grabar?",
	"pura": "Coma algo, mujer, que está en los huesos. Y no es una forma de hablar.",
	"ramirez": "No es el wifi, pero también llega tarde.",
}

var acabado := false

var _familia: Dictionary[String, Muneco] = {}
var _telon_fondo: Array[Node3D] = []
var _focos: Array[SpotLight3D] = []
var _tira: Notas
var _rotulo: Label
var _suena := false
var _tiempo := 0.0
var _golpe := -1
var _numero := -1
var _ronda_numero := 0
var _papeles: Dictionary = {}
var _votado := true
var _cambiado := true
var _quieto_en := 0.0
var _tomates: Array[Dictionary] = []
var _acto := 0
var _se_ofrece := false
var _ofrecida_por := 0
var _pizza_abierta: Node3D
var _telefono: Node3D
var _suena_telefono := false


func _init() -> void:
	medidas = Vector3(14, 6.4, 18)
	titulo = "El gran teatro"
	quien = "condesa"
	ambiente = [Color("7a4a78"), 0.46, Color("170a18"), 0.012]
	musica_previa = "teatro_previa"


func amueblar() -> void:
	var crema := Casa.madera(Color("d9b98c"), 0.0, 0.45)
	var vino := Casa.madera(Color("7a2440"), 0.4, 0.5)
	var rojo := Casa.tela(Color("b4203c"), Color("e2b25c"), 0.1)
	var tablas := Casa.suelo(0, Color("a86a4c"), Color("633a34"))
	adornos.tono = Color("ffd08c")
	Casa.sala(self, medidas, Casa.papel(Color("561533"), Color("8a2c4c"), Color("7a2f3e"), 1.1, 1.0, 0, Color("d69a4c")), Casa.suelo(4, Color("8a4a4c"), Color("421d30")), Casa.techo(0, Color("3d1230"), Color("8e3350"), Vector2(2.3333, 2.25)), crema)
	Casa.vigas(self, medidas, Vector2(2.3333, 2.25), crema, Vector2(0.24, 0.24))
	adornos.pintar([vino, rojo, tablas])
	adornos.alfombra(Vector3(0, 0, -4.75), Vector2(2.1, 9.3), Color("9c1f3c"), Color("e0b050"), Color("3a1440"), false, 0.0, 1.05)
	# Escenario con dos rampas: una hacia el público y otra hacia la calle.
	Casa.caja(self, Vector3(0, ESCENARIO * 0.5, -12.9), Vector3(14, ESCENARIO, 4.6), tablas)
	_rampa(-10.6, 1.0, 2.2)
	_rampa(-15.2, -1.0, 2.6)
	_embocadura(crema, vino, rojo)
	_decorado_de_carton()
	for lado: float in [-1.0, 1.0]:
		for z: float in [-2.7, -6.1]:
			_palco(lado, z, crema, vino, rojo)
		for z: float in [-0.95, -4.4, -9.75]:
			adornos.poner("columna", Vector3(lado * 6.95, 0, z), -lado * 90.0, Vector3(1.0, 6.05 / 3.96, 0.85), Color("f0cf96"), true)
		Casa.llama(self, Vector3(lado * 6.0, 2.6, -4.4), Color("ffc98a"), 1.9, 6.5)
	for fila in 2:
		for lado: float in [-1.0, 1.0]:
			for i in 3:
				Casa.mueble(self, "butaca", Vector3(lado * (3.0 + i * 1.05), 0, -4.4 - fila * 1.75), 180, 1.05)
	for datos: Array in [[3.0, -4.42, "chistera"], [-3.0, -4.42, "gorro_fiesta"], [-3.0, -6.17, "chistera"], [-4.05, -6.17, ""]]:
		adornos.invitado(Vector3(datos[0], 0.06, datos[1]), 180, datos[2])
	adornos.colgar("arana_grande", Vector3(0, 6.25, -4.3), 0.1, 11.0, 1.55, Color("ffcf9a"))
	Casa.mueble(self, "sillon", SITIO_CONDESA + Vector3(0, 0, 0.25), 180, 1.55)
	monstruo = poner_monstruo("condesa", SITIO_CONDESA + Vector3(0, -0.12, -0.25), 180)
	usable(SITIO_CONDESA + Vector3(0, 1.4, -0.4), _que_ofrecer, func(_quien: Jugador) -> void: avisar("ofrezco"), 1.2)
	for cual: String in FAMILIA:
		var pariente := poner_monstruo(cual, FAMILIA[cual][0], 180)
		pariente.flota = 0.1 if cual in ["trasto", "evaristo"] else 0.0
		_familia[cual] = pariente
	Casa.mueble(self, "microfono", Vector3(0.45, ESCENARIO, -11.4), 180, 0.7, false)
	_camerinos()
	for lado: float in [-1.0, 1.0]:
		adornos.vela(Vector3(lado * 3.2, 5.1, -9.7), 1.2, 4.6, 0.0)
	_focos.append(Casa.foco(self, Vector3(-4.5, 5.6, -6.0), Vector3(-1.0, 0.8, FILA), Color("ffe6c0"), 5.0, 14.0, 30.0, true))
	_focos.append(Casa.foco(self, Vector3(4.5, 5.6, -6.0), Vector3(1.0, 0.8, FILA), Color("ffd0dc"), 4.0, 14.0, 30.0))
	_focos.append(Casa.foco(self, Vector3(0.8, 5.2, -11.5), SITIO_CONDESA + Vector3(0, 1.4, 0), Color("cfd8ff"), 5.0, 9.0, 20.0))
	colgar_cuadro(Vector3(-6.92, 1.1, -8.6), 90, 1.2)
	for datos: Array in [[-3.2, 0], [3.2, 1], [-5.3, 6], [5.3, 14]]:
		adornos.cuadro(Vector3(datos[0], 2.6, -0.01), 180, Vector2(1.1, 1.38), datos[1], datos[1] < 2, datos[0] * 0.7)
	adornos.cuadro(Vector3(6.98, 2.3, -8.7), -90, Vector2(1.15, 1.44), 15, false, 3.0)
	adornos.polvo(130, Color("ffdcae"), 0.55)
	adornos.rincones(1.1)


# El marco dorado del escenario, con su telón, sus máscaras y sus candilejas.
func _embocadura(crema: Material, vino: Material, rojo: ShaderMaterial) -> void:
	for lado: float in [-1.0, 1.0]:
		_telon(Vector3(lado * 5.85, 0.6, -10.95), 2.3, 5.2, rojo)
		var medio := _telon(Vector3(lado * 3.5, 0.6, -15.05), 7.0, 5.0, rojo)
		medio.set_meta("lado", lado)
		_telon_fondo.append(medio)
		adornos.poner("columna", Vector3(lado * 6.62, 0, -10.42), 0, Vector3(1.25, 5.55 / 3.96, 1.25), Color("ffcf7a"), true)
		adornos.obra.caja(Vector3(lado * 6.62, 5.62, -10.42), Vector3(0.95, 0.16, 0.95), adornos.oro, Basis.IDENTITY, 0.03)
		for i in 4:
			var x := lado * (1.65 + i * 1.1)
			adornos.obra.caja(Vector3(x, 0.69, -10.5), Vector3(0.34, 0.2, 0.1), adornos.oro, Basis(Vector3.RIGHT, -0.35), 0.04)
			adornos.halo(Vector3(x, 0.8, -10.66), 0.62, Color("ffc98a"), 0.45, 0.0)
	Casa.caja(self, Vector3(0, 6.02, -10.72), Vector3(14, 0.78, 0.4), vino, false)
	adornos.obra.caja(Vector3(0, 5.66, -10.6), Vector3(14, 0.1, 0.5), adornos.oro, Basis.IDENTITY, 0.03)
	adornos.obra.caja(Vector3(0, ESCENARIO, -10.6), Vector3(14, 0.1, 0.16), adornos.oro, Basis.IDENTITY, 0.03)
	adornos.obra.caja(Vector3(0, 0.06, -10.58), Vector3(14, 0.12, 0.06), adornos.oro, Basis.IDENTITY, 0.02)
	for lado: float in [-1.0, 1.0]:
		for i in 4:
			adornos.obra.caja(Vector3(lado * (1.85 + i * 1.3), 0.32, -10.59), Vector3(1.08, 0.32, 0.05), vino, Basis.IDENTITY, 0.015)
			adornos.obra.caja(Vector3(lado * (1.85 + i * 1.3), 0.32, -10.56), Vector3(0.15, 0.15, 0.03), adornos.oro, Basis(Vector3.BACK, PI * 0.25), 0.01)
			adornos.obra.caja(Vector3(lado * (1.7 + i * 1.35), 6.04, -10.5), Vector3(0.24, 0.24, 0.05), adornos.oro, Basis(Vector3.BACK, PI * 0.25), 0.015)
	adornos.obra.guardamalleta(Transform3D(Basis.IDENTITY, Vector3(0, 5.64, -10.9)), 13.2, 1.15, rojo, 7, 0.24)
	adornos.poner("mascaras", Vector3(0, 5.95, -10.48), 0, 1.7)
	adornos.obra.caja(Vector3(0, 6.05, -9.6), Vector3(11.0, 0.07, 0.07), crema, Basis.IDENTITY, 0.02)
	for i in 6:
		adornos.poner("foco_teatro", Vector3(-4.75 + i * 1.9, 6.02, -9.6), 180.0 + (i - 2.5) * 9.0, 1.15)


# El decorado del concurso, todo de cartón.
func _decorado_de_carton() -> void:
	adornos.poner("castillo_carton", Vector3(-3.05, ESCENARIO, -14.55), 0, 1.3, Color.WHITE, true)
	adornos.poner("arbol_carton", Vector3(-5.75, ESCENARIO, -14.35), 12, 1.35, Color.WHITE, true)
	adornos.poner("arbol_carton", Vector3(2.35, ESCENARIO, -14.55), -6, 1.5, Color.WHITE, true)
	adornos.poner("ola", Vector3(5.1, ESCENARIO, -14.6), 0, 1.25)
	adornos.poner("ola", Vector3(4.6, ESCENARIO, -14.3), 0, 1.0)
	adornos.colgar("luna_carton", Vector3(3.6, 6.3, -14.7), 0.9, 0, 1.35)
	for datos: Array in [[-2.5, -10.95, 30.0], [2.2, -11.05, -50.0], [3.9, -10.95, 80.0]]:
		adornos.poner("flores", Vector3(datos[0], ESCENARIO + 0.1, datos[1]), datos[2], 0.9, Color.WHITE, false, Vector3(82, 0, 0))


# Un palco en la pared, con cortinas y con público de toda la vida. O de toda la muerte.
func _palco(lado: float, z: float, crema: Material, vino: Material, rojo: ShaderMaterial) -> void:
	var y := 2.8
	var obra := adornos.obra
	obra.caja(Vector3(lado * 6.42, y, z), Vector3(1.2, 0.14, 2.7), crema, Basis.IDENTITY, 0.03)
	obra.caja(Vector3(lado * 5.93, y + 0.42, z), Vector3(0.1, 0.76, 2.62), vino, Basis.IDENTITY, 0.02)
	obra.caja(Vector3(lado * 5.92, y + 0.83, z), Vector3(0.2, 0.08, 2.78), adornos.oro, Basis.IDENTITY, 0.03)
	obra.caja(Vector3(lado * 5.9, y + 0.1, z), Vector3(0.14, 0.06, 2.72), adornos.oro, Basis.IDENTITY, 0.02)
	for k: float in [-1.0, 0.0, 1.0]:
		obra.caja(Vector3(lado * 5.87, y + 0.45, z + k * 0.82), Vector3(0.04, 0.24, 0.24), adornos.oro, Basis(Vector3.RIGHT, PI * 0.25), 0.015)
	for k: float in [-1.0, 1.0]:
		obra.caja(Vector3(lado * 6.42, y + 0.42, z + k * 1.28), Vector3(1.0, 0.76, 0.08), vino, Basis.IDENTITY, 0.02)
		for paso: Array in [[0.16, 0.85], [0.33, 0.58], [0.5, 0.32]]:
			obra.caja(Vector3(lado * (7.0 - paso[1] * 0.5), y - paso[0], z + k * 0.95), Vector3(paso[1], 0.19, 0.2), crema, Basis.IDENTITY, 0.04)
		obra.cortina(Transform3D(Basis(Vector3.UP, -lado * PI * 0.5), Vector3(lado * 6.36, y + 2.55, z + k * 0.68)), 1.3, 1.8, rojo, k * lado, 0.62, 8)
	obra.caja(Vector3(lado * 6.97, y + 1.35, z), Vector3(0.04, 2.5, 2.5), vino)
	obra.caja(Vector3(lado * 6.55, y + 2.62, z), Vector3(0.95, 0.14, 2.86), crema, Basis.IDENTITY, 0.03)
	obra.guardamalleta(Transform3D(Basis(Vector3.UP, -lado * PI * 0.5), Vector3(lado * 6.3, y + 2.56, z)), 2.74, 0.5, rojo, 4, 0.18)
	adornos.vela(Vector3(lado * 5.6, y + 0.7, z), 0.9, 3.4, 0.0)
	adornos.invitado(Vector3(lado * 6.55, y + 0.06, z - 0.5), -lado * 128.0, "chistera" if lado * z > 0.0 else "gorro_fiesta")
	adornos.poner("fantasmita", Vector3(lado * 6.45, y + 0.72, z + 0.55), -lado * 115.0, 1.1)
	adornos.poner("aplique", Vector3(lado * 6.98, 1.85, z), -lado * 90.0, 1.2)


# Detrás del telón: trajes, espejo, baúl y el teléfono.
func _camerinos() -> void:
	var mesilla := Casa.mueble(self, "mesa", Vector3(2.3, 0, -17.4), 0, 0.85)
	_telefono = Casa.mueble(mesilla, "telefono", Vector3(0, 0.69, 0), 0, 1.0, false)
	adornos.apoyar("perchero", Vector3(-2.6, 0, -17.35), 15)
	adornos.apoyar("espejo", Vector3(-4.6, 0, -17.4), 12, 1.05)
	adornos.apoyar("baul", Vector3(-6.1, 0, -16.9), 50, 1.1)
	adornos.apoyar("regalos", Vector3(4.6, 0, -17.35), -10, 1.1)
	adornos.apoyar("caballito", Vector3(6.1, 0, -16.6), -60)
	adornos.poner("globos", Vector3(5.6, 0, -17.6), 0, 1.0)
	adornos.vela(Vector3(-3.4, 1.8, -16.6), 1.0, 4.2, 0.0)
	adornos.vela(Vector3(3.2, 1.8, -16.6), 1.0, 4.2, 0.0)


func _rampa(z: float, sentido: float, ancho: float) -> void:
	var largo := 1.6
	var cuerpo := Casa.caja(self, Vector3(0, ESCENARIO * 0.5 - 0.07, z + sentido * largo * 0.5), Vector3(ancho, 0.14, Vector2(largo, ESCENARIO).length()), Casa.madera(Color("9c1f3c"), 0.0, 0.95), false)
	cuerpo.rotation.x = sentido * atan2(ESCENARIO, largo)
	var choque := Casa.choque(self, cuerpo.position, Vector3(ancho, 0.14, Vector2(largo, ESCENARIO).length()))
	choque.rotation.x = cuerpo.rotation.x


# Una tela con pliegues.
func _telon(donde: Vector3, ancho: float, alto: float, material: Material) -> Node3D:
	var tela := SurfaceTool.new()
	tela.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pasos := int(ancho * 14.0)
	for i in pasos + 1:
		var t := i / float(pasos)
		var fase := t * ancho * 11.0
		for y in 2:
			var hondo := 0.09 if y == 0 else 0.05
			tela.set_normal(Vector3(-cos(fase) * 0.75, 0, 1).normalized())
			tela.set_uv(Vector2(t * ancho, y * alto))
			tela.add_vertex(Vector3((t - 0.5) * ancho, y * alto, sin(fase) * hondo))
	for i in pasos:
		for k: int in [0, 1, 2, 2, 1, 3]:
			tela.add_index(i * 2 + k)
	var nodo := MeshInstance3D.new()
	nodo.mesh = tela.commit()
	nodo.material_override = material
	nodo.position = donde
	add_child(nodo)
	return nodo


# ---------- Jugador 1 ----------

func _inicio(cual: int) -> float:
	return (ENTRADA + cual * NUMERO) * PULSO


func presentar() -> void:
	await esperar(1.2)
	await decir("abelardo", "El gran teatro. La Condesa guarda la llave de la calle y no se ha reído jamás. Ni en su bautizo.")
	todos("plano", "cara")
	await decir("condesa", "Impresiónenme.")
	todos("plano", "")
	await decir("abelardo", "Concurso de talentos: se canta, se baila y se esquiva. Cuando oigan «¡Cambio!», toca otra cosa.")
	await decir("abelardo", "Consejo: no hagan lo de la reverencia. Los hemos visto.")


# Quien creó la partida puede saltarse la sala a mitad de la función. Desde ese momento, lo que
# quedaba de ella ni se dice ni se hace: ya están celebrando.
func _cuenta(clave: String, datos: Variant = null) -> void:
	if jugando():
		todos(clave, datos)


func _di(cual: String, frase: String, segundos := 0.0) -> void:
	if jugando():
		await decir(cual, frase, segundos)


func _suelta(cual: String, frase: String) -> void:
	if jugando():
		soltar(cual, frase)


func _aguarda(segundos: float) -> void:
	if jugando():
		await esperar(segundos)


func dirigir() -> void:
	for acto in NUMEROS_POR_ACTO.size():
		_cuenta("acto", acto)
		await _aguarda(0.3)
		_cuenta("cancion")
		for cual: int in NUMEROS_POR_ACTO[acto]:
			var ronda := nueva_ronda()
			_cuenta("numero", [ronda, cual, _repartir_papeles(acto)])
			if acto == 1 and cual == 1:
				partida.decir("trasto", "¡Yo ayudo! ¡Yo tiro cosas!", 1.8)
			var votos := await esperar_votos(_inicio(cual) + 23.0 * PULSO + 0.8 - _tiempo)
			if not jugando():
				return
			_animar(votos)
			await _aguarda(_inicio(cual + 1) - 2.0 * PULSO - _tiempo)
		await _veredicto(acto)
	await _esperar_la_pizza()
	await _la_pizza()


func _repartir_papeles(acto: int) -> Dictionary:
	var reparto := {}
	var orden := PAPELES.keys()
	orden.shuffle()
	var i := 0
	for alguien in partida.jugadores():
		var uno: String = orden[i % 3]
		var dos: String = orden[(i + 1 + randi() % 2) % 3]
		reparto[alguien.id] = [[uno, _notas_de(uno, acto)], [dos, _notas_de(dos, acto)]]
		i += 1
	return reparto


# Cada nota: en qué golpe cae, qué tecla es y cuántos golpes dura.
func _notas_de(papel: String, acto: int) -> Array:
	var notas: Array = []
	match papel:
		"canta":
			if randf() < 0.4:
				for b: float in [0.0, 1.0, 2.0, 4.0, 5.0, 6.0]:
					notas.append([b, "sapo", 0.0])
			else:
				var fuerte := randf() < 0.5
				notas = [[0.0, "grita" if fuerte else "susurra", 2.7], [4.0, "susurra" if fuerte else "grita", 2.7]]
		"baila":
			for b: float in ([0.0, 1.0, 2.0, 4.0, 5.0, 6.0] if acto < 2 else [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0]):
				notas.append([b, ["arriba", "abajo", "izquierda", "derecha"].pick_random(), 0.0])
			notas[-1][1] = "vuelta"
		"esquiva":
			for b: float in ([0.0, 2.0, 4.0, 6.0] if acto == 0 else [0.0, 1.5, 3.0, 4.5, 6.0]):
				notas.append([b, ["salta", "agacha"].pick_random(), 0.0])
	return notas


# La Condesa no se ríe: la barra sube para dar esperanzas y no llega nunca.
func _animar(votos: Dictionary[int, bool]) -> void:
	_cuenta("_notas", votos.duplicate())
	for id in votos:
		partida.apuntar(id, "aciertos" if votos[id] else "fallos")
	var bien := votos.values().count(true) / float(maxi(votos.size(), 1))
	partida.sumar(minf(24.0 + 20.0 * bien, 88.0 - partida.risa))


func _veredicto(acto: int) -> void:
	_cuenta("silencio")
	_cuenta("plano", "cara")
	await _aguarda(0.8)
	for i in 4:
		partida.sumar((96.0 - partida.risa) * 0.5)
		await _aguarda(0.45)
	await _aguarda(0.9)
	if not jugando():
		return
	partida.vaciar_risa()
	_cuenta("nada")
	match acto:
		0:
			await _di("condesa", "Siguiente.")
			_cuenta("plano", "familia")
			await _di("remedios", "¡Esto no hay quien lo salve! ¡Familia, al escenario!")
			await _di("evaristo", "¡Yo pongo los brazos! ¿Alguien ha visto mis brazos?")
		1:
			await _di("condesa", "Ahora son más. Y es peor.")
			_cuenta("plano", "familia")
			await _di("colmillo", "¡Déjenme a mí! ¡BUUU! …¿Nada? ¿Ni un poquito?")
			await _di("paquito", "¿Y si nos escondemos? A mí se me da bien.")
		2:
			await _di("condesa", "Se acabó. Abelardo, saca las perchas.")


func _esperar_la_pizza() -> void:
	_cuenta("rendirse")
	await _di("abelardo", "Bueno. Ha sido un placer. Vayan eligiendo percha.")
	var espera := 0.0
	while jugando() and _ofrecida_por == 0:
		await _aguarda(0.5)
		espera += 0.5
		if partida.pizza.lleva == 0 and fmod(espera, 8.0) == 0.0:
			partida.pizza.dar(partida.jugadores().pick_random().id)
		if is_equal_approx(espera, 6.0):
			_suelta("abelardo", "Y llévense esa pizza, que huele a derrota. O dénsela a alguien. Yo qué sé.")
		elif fmod(espera, 14.0) == 0.0:
			_suelta("abelardo", "La Condesa no ha cenado. Lleva sin cenar desde 1726. Lo digo por decir.")


func al_avisar(id: int, clave: String, _datos: Variant) -> void:
	if clave == "ofrezco" and _se_ofrece and _ofrecida_por == 0 and partida.pizza.lleva == id:
		_ofrecida_por = id


func _la_pizza() -> void:
	if not jugando():
		return
	var quien_ofrece := partida.jugador(_ofrecida_por)
	partida.apuntar(_ofrecida_por, "ofrecio")
	_cuenta("ofrece", _ofrecida_por)
	var voz: String = quien_ofrece.personaje().id if quien_ofrece else "beto"
	await _di(voz, OFRECE[voz])
	await _di("abelardo", "No. No, no, no. A la Condesa no se le da de comer.")
	_cuenta("plano", "cara")
	await _aguarda(1.6)
	await _di("condesa", "…La pedí yo.")
	_cuenta("plano", "familia")
	_cuenta("asombro")
	await _di("abelardo", "¿¡USTED!?")
	_cuenta("abrir")
	await _di("condesa", "Tenía hambre. A ver.")
	await _aguarda(0.6)
	_cuenta("plano", "cara")
	await _di("condesa", "Está helada.")
	await _aguarda(1.4)
	await _di("condesa", "Y tiene piña.")
	await _aguarda(2.6)
	_cuenta("tic")
	await _aguarda(1.3)
	await _di("condesa", "Pf.", 0.8)
	_cuenta("tic")
	await _aguarda(0.7)
	await _di("condesa", "Pffff…", 1.0)
	partida.sumar(100.0)


func celebrar() -> void:
	partida.decir("condesa", "¡JA! ¡JA, JA, JA! ¡PIÑA! ¡LE HAN PUESTO PIÑA!", 4.0)
	await esperar(4.6)
	await decir("abelardo", "Se ha reído. Trescientos años esperando… y era la piña.")
	todos("firma")
	await decir("condesa", "Trae ese recibo, que lo firmo. Propina no hay.", 3.4)
	await esperar(1.6)
	todos("calle")
	await decir("abelardo", "Se ha roto la maldición. La puerta está abierta. Ya pueden irse… Bueno, si quieren. Que tampoco hay prisa.")


func premios() -> Array:
	return [["Le dio de cenar a una condesa", "ofrecio", 1], ["Tomate de oro", "tomatazos", 3], ["Estrella de la noche", "aciertos", 3]]


## Tras los premios: salen a la calle, se hacen la foto y suena el teléfono.
func terminar() -> void:
	for i in 60:
		var fuera := partida.jugadores().filter(func(j: Jugador) -> bool: return j.global_position.z < position.z - medidas.z - 0.5)
		if fuera.size() == partida.jugadores().size() or (i > 24 and fuera):
			break
		await esperar(0.5)
	await esperar(1.2)
	todos("posad")
	await esperar(1.0) # aunque se pase la frase, da tiempo a que todos lleguen a su sitio
	await decir("abelardo", "Quietos ahí. Una foto para el recibidor. Digan «patata». O «socorro», lo que les salga.")
	todos("foto")
	await esperar(5.2)
	todos("telefono")
	await esperar(3.0)
	await decir("telefono", "¿Es la pizzería? Quería una familiar. Sin prisa.")
	var vecina := partida.jugadores().filter(func(j: Jugador) -> bool: return j.personaje().id == "pura")
	await decir("telefono", "Es para la casa de enfrente. La de %s." % ((vecina[0] as Jugador).nombre() if vecina else "Doña Pura"))
	if vecina:
		await decir("pura", "¿La mía? …Pero si yo vivo sola.")
	else:
		await decir("abelardo", "Qué raro. Doña Pura vive sola.")
	todos("ventana")
	await esperar(2.2)
	todos("fin", partida.titulos)


# ---------- Todos ----------

func quien_habla(cual: String) -> Node3D:
	if _familia.has(cual):
		return _familia[cual]
	if cual == "telefono":
		return _telefono
	for alguien in partida.jugadores():
		if alguien.personaje().id == cual:
			return alguien.figura
	return super(cual)


func al_empezar() -> void:
	var mio := partida.yo()
	var orden := partida.jugadores().map(func(j: Jugador) -> int: return j.puesto)
	orden.sort()
	var x := (orden.find(mio.puesto) - (orden.size() - 1) * 0.5) * 1.75
	mio.colocar(position + Vector3(x, ESCENARIO + 0.03, FILA), PI)
	mio.control = Jugador.Mando.NADA
	partida.pizza.en_cabeza = true
	_plano("escena")


# Los planos de la función: el escenario, la cara de la Condesa o la familia.
func _plano(cual: String) -> void:
	var mio := partida.yo()
	match cual:
		"escena":
			_mirar(Vector3(0.8, 2.15, -7.0), Vector3(0.05, 1.2, FILA), 47.0)
		"cara":
			_mirar(SITIO_CONDESA + Vector3(0.75, 1.75, -2.5), SITIO_CONDESA + Vector3(0, 1.62, 0), 40.0)
		"familia":
			_mirar(Vector3(0.0, 2.0, -8.4), Vector3(0, 1.6, -13.4), 62.0)
		"calle":
			_mirar(Vector3(0, 1.7, -19.6), Vector3(1.6, 1.9, -29.0), 55.0)
		_:
			mio.mirar_desde()


func _mirar(donde: Vector3, hacia: Vector3, angulo: float) -> void:
	partida.yo().mirar_desde(Transform3D(Basis.looking_at(hacia - donde), position + donde), angulo)


func al_pasar(clave: String, datos: Variant) -> void:
	match clave:
		"plano": _plano(datos)
		"acto": _empezar_acto(datos)
		"cancion": _arrancar(0.0)
		"numero": _nuevo_numero(datos[0], datos[1], datos[2])
		"silencio":
			_suena = false
			_quitar_tira()
			_limpiar_tomates()
			partida.yo().posar(Muneco.Pose.NINGUNA)
			Sonido.musica("", 0.2)
			Sonido.efecto("redoble", -2.0)
		"nada":
			Sonido.efecto("trombon", 0.0)
			monstruo.pose = Muneco.Pose.NINGUNA
		"rendirse": _rendirse()
		"ofrece": _ofrecer(datos)
		"asombro":
			Sonido.efecto("asombro", 2.0)
			for pariente: Muneco in _familia.values():
				pariente.botar(0.4)
				pariente.temblar(1.5)
		"abrir": _abrir_caja()
		"tic":
			monstruo.temblar(0.7)
			monstruo.botar(0.05)
			Sonido.en(monstruo, "pf", 0.0)
		"firma": _firmar()
		"calle": _abrir_calle()
		"posad": _posar()
		"foto":
			Foto.ensenar_tras(partida.marcador, _pie_de_foto(), Foto.intruso(self, partida.yo().camara), 3.4)
		"telefono":
			_despedir_foto()
			_suena_telefono = true
			_timbre()
		"ventana":
			_suena_telefono = false
			_plano("calle")
			partida.yo().control = Jugador.Mando.NADA
			_silueta()
		"fin": _fin(datos)


func _empezar_acto(acto: int) -> void:
	_acto = acto
	_plano("escena")
	if acto >= 1:
		for cual: String in _familia:
			var pariente := _familia[cual]
			var paso := create_tween()
			paso.tween_property(pariente, "position", FAMILIA[cual][1], 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pariente.rotation.y = 0.0
		_familia.paquito.ponerse("cubo", 0.0, 1.5)
	if _tira:
		return
	_tira = Notas.new()
	_tira.micro = true
	Marcador.colocar(partida.marcador.capa, _tira, 0.5, 1.0, 0, Marcador.TIRA)
	_tira.juzgada.connect(_nota)
	_rotulo = Estilo.texto("", 46, Estilo.PIZZA, 1.2, 14)
	_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Marcador.colocar(partida.marcador.capa, _rotulo, 0.5, 1.0, 0, Marcador.SOBRE_TIRA)


func _arrancar(desde: float) -> void:
	_suena = true
	_tiempo = desde
	_golpe = -1
	_numero = -1
	_votado = true
	_papeles = {}
	Sonido.musica("teatro", 0.0, 0.0, desde)


func _nuevo_numero(ronda: int, cual: int, papeles: Dictionary) -> void:
	_ronda_numero = ronda
	_numero = cual
	_papeles = papeles
	_cambiado = false
	_votado = not papeles.has(partida.yo().id)
	if _tira:
		_tira.vaciar()
	for id: int in papeles:
		for parte in 2:
			var base: float = _inicio(cual) + PARTES[parte] * PULSO
			for nota: Array in papeles[id][parte][1]:
				var t: float = base + nota[0] * PULSO
				if _tira and id == partida.yo().id:
					_tira.poner(t, nota[1], nota[2] * PULSO)
				if nota[1] in ["salta", "agacha"]:
					_tomates.append({"t": t, "id": id, "bajo": nota[1] == "salta", "nodo": null})
	_poner_rotulo(0)
	for id: int in papeles:
		var alguien := partida.jugador(id)
		if alguien and not alguien.es_mio:
			alguien.mostrar(PAPELES[papeles[id][0][0]][0], PAPELES[papeles[id][0][0]][1])


func _poner_rotulo(parte: int) -> void:
	if not _rotulo or not _papeles.has(partida.yo().id):
		return
	var papel: Array = PAPELES[_papeles[partida.yo().id][parte][0]]
	_rotulo.text = papel[0]
	_rotulo.add_theme_color_override("font_color", papel[1])


func _nota(nota: Dictionary, bien: bool) -> void:
	var mio := partida.yo()
	if nota.k == "salta" and bien:
		mio.velocity.y = 4.2
	if not bien and nota.k in ["salta", "agacha"]:
		partida.apuntar_mio("tomatazos")
		mio.ponerse("tomate", 2.5)
		mio.posar(Muneco.Pose.PATOSO)
		Sonido.efecto("tomatazo", 0.0, randf_range(0.9, 1.1))
	elif nota.d <= 0.0:
		mio.posar(Muneco.Pose.NINGUNA)
		mio.posar(POSTURA[nota.k] if bien else DESASTRE.pick_random())
		if nota.k == "sapo" and bien:
			Sonido.efecto("croac", -4.0, randf_range(0.9, 1.15))
		else:
			Sonido.efecto("paso_baile" if bien else "tropiezo", -9.0)
	_quieto_en = _tiempo + PULSO * 0.8


func _process(delta: float) -> void:
	if _acto >= 1 and _suena:
		_familia.trasto.position.x = -5.0 + sin(_tiempo * 1.3) * 0.7
	if not _suena or not partida:
		return
	_tiempo = Sonido.al_compas("teatro", _tiempo + delta)
	var golpe := floori(_tiempo / PULSO)
	if golpe != _golpe:
		_golpe = golpe
		_en_cada_golpe()
	_mover_tomates()
	if not _tira or _numero < 0:
		return
	_tira.tiempo = _tiempo
	var mio := partida.yo()
	var sujeta := false
	var ahora := _tira.actual()
	if not ahora.is_empty() and ahora.d > 0.0 and _tiempo >= ahora.t:
		sujeta = _tira.sujeta(ahora.k)
		mio.posar((Muneco.Pose.GRITA if ahora.k == "grita" else Muneco.Pose.SUSURRA) if sujeta else Muneco.Pose.NINGUNA)
	if not sujeta and _quieto_en > 0.0 and _tiempo > _quieto_en:
		_quieto_en = 0.0
		mio.posar(Muneco.Pose.NINGUNA)
	if not _cambiado and _tiempo > _inicio(_numero) + 12.4 * PULSO:
		_cambiado = true
		_poner_rotulo(1)
		partida.marcador.gritar("¡CAMBIO!", Estilo.PIZZA, 0.5)
		Sonido.efecto("cambio", -2.0)
	if not _votado and _tiempo > _inicio(_numero) + 22.4 * PULSO:
		_votado = true
		votar(_ronda_numero, _tira.resumen(0.0, _tiempo) >= 0.55)


func _en_cada_golpe() -> void:
	for i in _focos.size() - 1:
		_focos[i].light_energy = 5.4 if (_golpe + i) % 2 == 0 else 3.6
	for alguien in partida.jugadores():
		if alguien.figura.pose == Muneco.Pose.GRITA:
			Sonido.en(alguien, "canta_fuerte", -4.0, [1.0, 1.26, 1.5, 1.12][_golpe % 4])
		elif alguien.figura.pose == Muneco.Pose.SUSURRA:
			Sonido.en(alguien, "canta_flojo", -5.0, [1.0, 1.26, 1.5, 1.12][_golpe % 4])
	if _acto == 0:
		return
	# La familia ayuda. Es peor.
	_familia.remedios.compas(_golpe)
	_familia.evaristo.botar(0.14)
	_familia.paquito.botar(0.2)
	if _golpe % 4 == 0:
		_familia.colmillo.pose = [Muneco.Pose.TERROR, Muneco.Pose.DIVA, Muneco.Pose.YOGA, Muneco.Pose.POLLO, Muneco.Pose.SALUDA].pick_random()
		_familia.evaristo.poner_brazos(_golpe % 8 != 0)
	if _golpe % 8 == 5:
		_mueble_volador()
	if _tira:
		_tira.pivot_offset = _tira.size * 0.5
		create_tween().tween_property(_tira, "rotation", deg_to_rad([0.0, 1.6, 0.0, -1.6][_golpe % 4] * _acto), 0.15)


func _mueble_volador() -> void:
	_familia.trasto.gesto_lanzar(0.6)
	var cosa := Modelo.traer(["silla", "cojin", "jarron", "lampara", "pato"].pick_random())
	add_child(cosa)
	cosa.position = _familia.trasto.position + Vector3.UP * 1.2
	var vuelo := create_tween()
	vuelo.tween_property(cosa, "position", Vector3(6.4, randf_range(1.6, 3.4), -13.6), 1.1)
	vuelo.parallel().tween_property(cosa, "rotation", Vector3(5, 8, 3), 1.1)
	vuelo.tween_callback(cosa.queue_free)


func _mover_tomates() -> void:
	for tomate in _tomates:
		var falta: float = tomate.t - _tiempo
		if falta > 0.95:
			continue
		if not tomate.nodo:
			tomate.nodo = Modelo.traer("tomate")
			add_child(tomate.nodo)
			tomate.x = randf_range(-3.5, 3.5)
			Sonido.en(tomate.nodo, "lanzar", -8.0, 1.3)
		var alguien := partida.jugador(tomate.id)
		if not alguien or falta < -0.22:
			tomate.nodo.queue_free()
			tomate.nodo = null
			tomate.t = INF
			continue
		var avance: float = 1.0 - falta / 0.95
		var meta := alguien.global_position - position
		meta.y = ESCENARIO + (0.35 if tomate.bajo else 1.45)
		tomate.nodo.position = Vector3(tomate.x, 1.3, -5.5).lerp(meta, avance) + Vector3.UP * sin(minf(avance, 1.0) * PI) * 0.9
		tomate.nodo.rotation = Vector3(_tiempo * 9.0, _tiempo * 5.0, 0)
	_tomates = _tomates.filter(func(t: Dictionary) -> bool: return t.t < INF)


func _limpiar_tomates() -> void:
	for tomate in _tomates:
		if tomate.nodo:
			tomate.nodo.queue_free()
	_tomates.clear()


func _quitar_tira() -> void:
	if _tira:
		_tira.queue_free()
		_rotulo.queue_free()
	_tira = null
	_rotulo = null


# ---------- El final ----------

func _rendirse() -> void:
	_se_ofrece = true
	partida.pizza.en_cabeza = false
	partida.penumbra(0.45, 1.5)
	for i in 2:
		create_tween().tween_property(_focos[i], "light_energy", 0.8, 1.5)
	for pariente: Muneco in _familia.values():
		pariente.pose = Muneco.Pose.NINGUNA
		pariente.compas(0)
	_familia.evaristo.poner_brazos(true)
	var mio := partida.yo()
	mio.mirar_desde()
	mio.control = Jugador.Mando.LIBRE
	mio.colocar(mio.position, PI)
	Sonido.musica("silencio", 1.0)


func _que_ofrecer(jugador: Jugador) -> String:
	return "Ofrecerle la pizza a la Condesa" if _se_ofrece and jugador.lleva_pizza() else ""


func _ofrecer(_id: int) -> void:
	_se_ofrece = false
	Sonido.musica("", 0.5)
	partida.yo().control = Jugador.Mando.QUIETO


func _abrir_caja() -> void:
	partida.pizza.lleva = 0
	partida.pizza.visible = false
	partida.pizza.en_juego = false
	_pizza_abierta = Modelo.traer("pizza")
	add_child(_pizza_abierta)
	_pizza_abierta.position = SITIO_CONDESA + Vector3(0, 1.02, -0.95)
	_pizza_abierta.rotation.y = PI
	Sonido.en(_pizza_abierta, "caja_abre", 0.0)


func al_reir() -> void:
	_se_ofrece = false
	# Lo normal es que ya no quede nada de esto. Si se ha saltado la sala, sí.
	_suena = false
	_quitar_tira()
	_limpiar_tomates()
	partida.pizza.en_cabeza = false
	if not _pizza_abierta:
		_abrir_caja()
	_familia.evaristo.poner_brazos(true)
	partida.yo().posar(Muneco.Pose.NINGUNA)
	partida.penumbra(1.9, 0.4)
	partida.marcador.fundir(Color(1, 0.95, 0.8, 0.9), 0.8)
	partida.yo().sacudir(1.0)
	_plano("cara")
	monstruo.reir(9.0)
	Sonido.musica("final", 0.3)
	Sonido.en(monstruo, "risa_condesa", 6.0)
	for foco in _focos:
		foco.light_energy = 6.0
	for pariente: Muneco in _familia.values():
		pariente.reir(9.0)
	for alguien in partida.jugadores():
		alguien.figura.reir(4.0)
	_confeti()
	create_tween().tween_callback(func() -> void:
		if not _ventana: # quien llega con la calle abierta ya anda por ella
			_plano("familia")).set_delay(2.6)


func _confeti() -> void:
	for lado: float in [-1.0, 1.0]:
		var nube := CPUParticles3D.new()
		nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nube.amount = 90
		nube.lifetime = 5.0
		nube.one_shot = true
		nube.explosiveness = 0.85
		nube.direction = Vector3(-lado * 0.5, 1, 0.3)
		nube.spread = 38.0
		nube.initial_velocity_min = 5.0
		nube.initial_velocity_max = 9.5
		nube.gravity = Vector3(0, -3.2, 0)
		nube.damping_min = 0.6
		nube.damping_max = 1.4
		nube.angular_velocity_min = -300.0
		nube.angular_velocity_max = 300.0
		nube.position = Vector3(lado * 5.2, 1.0, -11.6)
		var papelito := BoxMesh.new()
		papelito.size = Vector3(0.09, 0.012, 0.06)
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		papelito.material = material
		nube.mesh = papelito
		var tonos := Gradient.new()
		tonos.colors = PackedColorArray([Color("ffc145"), Color("ff7a9c"), Color("7fd8ff"), Color("b8f06a")])
		tonos.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
		nube.color_initial_ramp = tonos
		add_child(nube)


func _firmar() -> void:
	_plano("cara")
	var papel := Estilo.panel(Color("fff7e6"), 4, 34)
	var letras := VBoxContainer.new()
	letras.add_theme_constant_override("separation", 4)
	for linea: Array in [["Recibo", 34, 1.2], ["Mansión Malasombra", 20, 0.5], ["1 familiar con piña", 20, 0.2], ["Entrega: 6 horas tarde", 20, 0.2], ["Temperatura: polar", 20, 0.2], ["Firmado:", 20, 0.5]]:
		letras.add_child(Estilo.texto(linea[0], linea[1], Color("3b1a2a"), linea[2]))
	var firma := Estilo.texto("La Condesa", 44, Color("7a1f5c"), 0.2)
	firma.rotation = -0.05
	firma.visible_ratio = 0.0
	letras.add_child(firma)
	papel.add_child(letras)
	Marcador.colocar(partida.marcador.capa, papel, 0.97, 0.45)
	papel.rotation = 0.04
	Sonido.efecto("papel", 0.0)
	var paso := create_tween()
	paso.tween_interval(1.0)
	paso.tween_callback(func() -> void: Sonido.efecto("firma", 0.0))
	paso.tween_property(firma, "visible_ratio", 1.0, 0.9)
	paso.tween_interval(2.6)
	paso.tween_property(papel, "modulate:a", 0.0, 0.4)
	paso.tween_callback(papel.queue_free)


# Se abre el telón del fondo, la puerta de la calle, y ya es de día.
func _abrir_calle() -> void:
	partida.yo().mirar_desde()
	partida.yo().colocar(partida.yo().position, 0.0)
	partida.yo().control = Jugador.Mando.LIBRE
	partida.marcador.poner_risa(0.0, "")
	for tela in _telon_fondo:
		var paso := create_tween().set_parallel()
		paso.tween_property(tela, "scale:x", 0.34, 1.6).set_trans(Tween.TRANS_SINE)
		paso.tween_property(tela, "position:x", float(tela.get_meta("lado")) * 5.8, 1.6).set_trans(Tween.TRANS_SINE)
	Sonido.efecto("telon", 0.0)
	_hacer_calle()
	partida.marcador.poner_sala("", "6:00")
	await esperar(1.2)
	puerta.abrir()
	partida.amanecer(Color("f7c9a4"), 2.5)
	for cual: String in _familia:
		_familia[cual].pose = Muneco.Pose.SALUDA


var _ventana: MeshInstance3D
var _sombra: Node3D


func _hacer_calle() -> void:
	var calle := Node3D.new()
	calle.position.z = -medidas.z - Casa.ENTRE
	add_child(calle)
	var hierba := Casa.color(Color("6d8a4c"))
	Casa.caja(calle, Vector3(0, -0.1, -14), Vector3(70, 0.2, 30), hierba)
	Casa.caja(calle, Vector3(0, -0.04, -2.6), Vector3(2.0, 0.12, 5.6), Casa.color(Color("b59a90")), false)
	Casa.caja(calle, Vector3(0, -0.03, -6.7), Vector3(70, 0.12, 2.8), Casa.color(Color("5b5068")), false)
	for i in 14:
		Casa.caja(calle, Vector3(i * 2.6 - 17.0, 0.035, -6.7), Vector3(1.2, 0.01, 0.12), Casa.color(Color("ffe2b0")), false)
	# El cielo y las colinas de detrás.
	var cielo := MeshInstance3D.new()
	cielo.mesh = SphereMesh.new()
	cielo.scale = Vector3.ONE * 124.0
	cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cielo.material_override = ShaderMaterial.new()
	(cielo.material_override as ShaderMaterial).shader = preload("res://juego/casa/amanecer.gdshader")
	cielo.position = Vector3(0, 0, -12)
	calle.add_child(cielo)
	for colina: Array in [[-17.0, 15.0, 4.6, "6a5a74"], [14.0, 19.0, 3.4, "7c6276"], [0.0, 26.0, 2.6, "58506c"]]:
		var loma := MeshInstance3D.new()
		loma.mesh = SphereMesh.new()
		loma.scale = Vector3(colina[1] * 2.0, colina[2] * 2.0, 8.0)
		loma.position = Vector3(colina[0], -0.4, -33.0)
		loma.material_override = Casa.color(Color(colina[3]))
		calle.add_child(loma)
	# La fachada de la mansión, para quien mire atrás.
	var piedra := Casa.madera(Color("5a4670"), 0.0, 0.9)
	for lado: float in [-1.0, 1.0]:
		Casa.caja(calle, Vector3(lado * (Casa.PUERTA.x * 0.5 + 8.0), 4.5, 0.05), Vector3(16.0, 9.0, 0.3), piedra, false)
	Casa.caja(calle, Vector3(0, 5.8, 0.05), Vector3(Casa.PUERTA.x, 6.4, 0.3), piedra, false)
	# Nadie se pierde por el campo.
	for lado: float in [-1.0, 1.0]:
		Casa.choque(calle, Vector3(lado * 7.0, 1.5, -5.0), Vector3(0.3, 3.0, 12.0))
		for i in 5:
			Casa.mueble(calle, "valla", Vector3(1.8 + lado * (2.0 + i * 2.2), 0, -9.0), 0, 1.0, false)
	Casa.choque(calle, Vector3(0, 1.5, -8.0), Vector3(16, 3.0, 0.3))
	for arbol: Array in [[-5.6, -13.5, 1.15], [-9.4, -10.8, 0.9], [7.6, -14.2, 1.3], [11.2, -11.4, 1.0], [-5.4, -3.0, 0.75], [6.0, -2.6, 0.8]]:
		Casa.mueble(calle, "arbol", Vector3(arbol[0], 0, arbol[1]), arbol[0] * 40.0, arbol[2], false)
	Casa.mueble(calle, "buzon", Vector3(0.55, 0, -8.6), 0, 1.0, false)
	# La casa de enfrente, la de Doña Pura.
	var casita := Casa.mueble(calle, "casita", Vector3(1.8, 0, -12.5), 0, 1.0, false)
	Casa.caja(calle, Vector3(0.4, -0.04, -9.6), Vector3(1.1, 0.12, 2.6), Casa.color(Color("d8b8a6")), false)
	_ventana = Casa.caja(casita, Vector3(1.0, 1.85, 1.44), Vector3(1.3, 1.1, 0.04), Casa.color(Color("2b2440")), false)
	_sombra = Node3D.new()
	_sombra.position = Vector3(1.0, 1.35, 1.48)
	_sombra.visible = false
	casita.add_child(_sombra)
	var negro := Casa.color(Color("120818"))
	negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bola := MeshInstance3D.new()
	bola.mesh = SphereMesh.new()
	bola.scale = Vector3(0.36, 0.42, 0.05)
	bola.position.y = 0.62
	bola.material_override = negro
	_sombra.add_child(bola)
	Casa.caja(_sombra, Vector3(0, 0.24, 0), Vector3(0.62, 0.4, 0.04), negro, false)
	for lado: float in [-1.0, 1.0]:
		var cuerno := Casa.caja(_sombra, Vector3(lado * 0.17, 0.85, 0), Vector3(0.07, 0.24, 0.03), negro, false)
		cuerno.rotation.z = -lado * 0.4
	Casa.luz(calle, Vector3(6.5, 5.0, -8.5), Color("ffc98f"), 4.2, 16.0)
	Casa.luz(calle, Vector3(-5.0, 4.0, -3.5), Color("ff9f8a"), 1.8, 14.0)
	_jardin(calle)


# El jardín y la fachada, con todo lo que nadie ve al entrar porque es de noche.
func _jardin(calle: Node3D) -> void:
	var fuera := Decorado.new()
	fuera.medidas = Vector3(30, 9, 20)
	fuera.tono = Color("ffd08c")
	calle.add_child(fuera)
	var piedra := Casa.madera(Color("8a7a9c"), 0.0, 0.8)
	fuera.pintar([piedra])
	_fachada(fuera, piedra)
	for lado: float in [-1.0, 1.0]:
		fuera.poner("columna", Vector3(lado * 1.35, 0, -0.75), 180, Vector3(0.8, 0.78, 0.8), Color("b9a6c8"), true)
		fuera.poner("farola", Vector3(lado * 1.75, 0, -4.3), lado * 30.0, 1.0, Color.WHITE, true)
		fuera.halo(Vector3(lado * 1.75, 2.8, -4.3), 0.8, Color("ffd08c"), 0.5)
		fuera.poner("calabaza", Vector3(lado * 1.9, 0, -1.0), 180.0 + lado * 25.0, 1.3)
		for i in 3:
			fuera.poner("verja", Vector3(lado * (2.75 + i * 2.05), 0, -4.9), 0, Vector3(1.0, 0.85, 1.0), Color.WHITE, true)
		fuera.poner("lapida", Vector3(lado * 3.9, 0, -2.4), 180.0 + lado * 14.0, 1.0, Color.WHITE, true)
		fuera.poner("flores", Vector3(lado * 3.5, 0, -2.75), 0, 1.0)
	fuera.poner("lapida_pato", Vector3(5.4, 0, -2.9), 165, 1.05, Color.WHITE, true)
	fuera.poner("lapida", Vector3(-5.6, 0, -3.1), 200, 1.15, Color.WHITE, true)
	fuera.obra.caja(Vector3(0, 3.2, -0.6), Vector3(3.5, 0.2, 1.3), piedra, Basis.IDENTITY, 0.05)
	fuera.obra.caja(Vector3(0, 3.36, -0.6), Vector3(3.8, 0.12, 1.5), piedra, Basis.IDENTITY, 0.04)
	fuera.poner("busto_pato", Vector3(0, 3.42, -0.75), 180, 1.5)
	fuera.poner("gato", Vector3(2.35, 0.98, -8.98), 180, 0.9)
	fuera.cerrar()


# Desde fuera, la mansión parece casi acogedora. En las ventanas, la familia dice adiós.
func _fachada(fuera: Decorado, piedra: Material) -> void:
	var sillares := [Casa.madera(Color("6b5684"), 0.0, 0.9), Casa.madera(Color("4d3b62"), 0.0, 0.9)]
	var pizarra := Casa.madera(Color("3a3560"), 0.0, 0.7)
	var suerte := RandomNumberGenerator.new()
	suerte.seed = 1726
	for i in 110:
		var x := suerte.randf_range(-11.0, 11.0)
		var y := 0.5 + suerte.randi() % 20 * 0.42
		var ventana := absf(absf(absf(x) - 5.2) - 1.8) < 1.35 and fposmod(y - 0.75, 3.8) < 2.75
		if absf(x) > 2.0 and not ventana:
			fuera.obra.caja(Vector3(x, y, -0.105), Vector3(suerte.randf_range(0.5, 0.95), 0.34, 0.05), sillares[i % 2], Basis.IDENTITY, 0.02)
	for y: float in [0.16, 4.02, 8.86]:
		fuera.obra.caja(Vector3(0, y, -0.16) if y > 1.0 else Vector3(-6.4, y, -0.16), Vector3(23.0 if y > 1.0 else 10.0, 0.2, 0.2), piedra, Basis.IDENTITY, 0.04)
	fuera.obra.caja(Vector3(6.4, 0.16, -0.16), Vector3(10.0, 0.2, 0.2), piedra, Basis.IDENTITY, 0.04)
	var quienes := [3, 0, 1, 0, 0, 2, 0, 3]
	for i in 8:
		var lado := -1.0 if i % 2 else 1.0
		var base := Transform3D(Basis(Vector3.UP, PI), Vector3(lado * (3.4 + (i / 2) % 2 * 3.6), 0.95 if i < 4 else 4.75, -0.1))
		var dentro := ShaderMaterial.new()
		dentro.shader = preload("res://juego/casa/encendida.gdshader")
		dentro.set_shader_parameter("quien", quienes[i])
		dentro.set_shader_parameter("fase", i * 0.29)
		fuera.cristal(base.translated_local(Vector3(0, 1.15, 0.012)), Vector2(1.3, 2.3), dentro)
		fuera.marco_ojival(base, Vector2(1.3, 2.3), piedra)
	# San Pato, encima de la puerta.
	var santo := ShaderMaterial.new()
	santo.shader = preload("res://juego/casa/vidriera.gdshader")
	santo.set_shader_parameter("tam", Vector2(1.9, 3.1))
	santo.set_shader_parameter("fuerza", 1.25)
	var arriba := Transform3D(Basis(Vector3.UP, PI), Vector3(0, 4.95, -0.1))
	fuera.cristal(arriba.translated_local(Vector3(0, 1.55, 0.012)), Vector2(1.9, 3.1), santo)
	fuera.obra.barrido(Obra.ojiva(1.9, 3.1), Obra.MARCO, arriba, piedra, false, 1.3)
	fuera.obra.caja(Vector3(0, 4.88, -0.22), Vector3(2.5, 0.12, 0.3), piedra, Basis.IDENTITY, 0.03)
	# Tejado de pizarra con tres hastiales, chimeneas y un gato que lo vigila todo.
	for datos: Array in [[0.0, 5.2, 3.4], [-6.6, 3.6, 2.3], [6.6, 3.6, 2.3]]:
		var hastial := MeshInstance3D.new()
		hastial.mesh = PrismMesh.new()
		hastial.mesh.size = Vector3(datos[1], datos[2], 0.3)
		hastial.material_override = piedra
		hastial.position = Vector3(datos[0], 8.95 + datos[2] * 0.5, 0.05)
		fuera.add_child(hastial)
		var falda := atan2(datos[2], datos[1] * 0.5)
		for lado: float in [-1.0, 1.0]:
			fuera.obra.caja(Vector3(datos[0] + lado * datos[1] * 0.25, 8.99 + datos[2] * 0.5, -0.1), Vector3(Vector2(datos[1] * 0.5, datos[2]).length() + 0.3, 0.2, 0.7), pizarra, Basis(Vector3.BACK, -lado * falda), 0.04)
		fuera.obra.caja(Vector3(datos[0], 9.5 + datos[2] * 0.28, -0.12), Vector3(0.5, 0.5, 0.1), Casa.color(Color("ffcf7a"), 0.7, 0.9), Basis(Vector3.BACK, PI * 0.25), 0.03)
	for x: float in [-3.7, 3.9, 9.6]:
		fuera.obra.caja(Vector3(x, 9.9, 0.3), Vector3(0.7, 2.1, 0.6), piedra, Basis.IDENTITY, 0.04)
		fuera.obra.caja(Vector3(x, 11.0, 0.3), Vector3(0.86, 0.16, 0.76), pizarra, Basis.IDENTITY, 0.04)


# Todos delante de la puerta, de cara a la calle. Los puestos y las caras, a suertes.
func _posar() -> void:
	var mio := partida.yo()
	var gente := partida.jugadores().duplicate()
	gente.sort_custom(func(a: Jugador, b: Jugador) -> bool: return a.puesto < b.puesto)
	var calle := position + Vector3(0, 0, -medidas.z - Casa.ENTRE)
	for i in gente.size():
		var alguien: Jugador = gente[i]
		alguien.colocar(calle + Vector3((i - (gente.size() - 1) * 0.5) * 1.05, 0.04, -2.5 - 0.35 * (i % 2)), 0.0)
		alguien.linterna = false
	mio.control = Jugador.Mando.NADA
	mio.posar([Muneco.Pose.TERROR, Muneco.Pose.DIVA, Muneco.Pose.SALUDA, Muneco.Pose.PATOSO][mio.puesto % 4])
	var ojo := calle + Vector3(0.0, 1.5, -6.9)
	mio.mirar_desde(Transform3D(Basis.looking_at(calle + Vector3(0, 1.95, 0) - ojo), ojo), 50.0)
	for alguien in partida.jugadores():
		alguien.ver_nombre(false)
	partida.marcador.guardar_premios()
	partida.marcador.fundir(Color.BLACK, 0.5)


func _pie_de_foto() -> String:
	# De izquierda a derecha, como en los pies de foto de verdad. La cámara mira desde la calle: van al revés que los puestos.
	var gente := partida.jugadores().duplicate()
	gente.sort_custom(func(a: Jugador, b: Jugador) -> bool: return a.puesto > b.puesto)
	return "%s y un pato. Mansión Malasombra, seis de la mañana." % ", ".join(gente.map(func(j: Jugador) -> String: return j.nombre()))


func _despedir_foto() -> void:
	var mio := partida.yo()
	mio.posar(Muneco.Pose.NINGUNA)
	mio.mirar_desde()
	mio.colocar(mio.position, 0.0)
	mio.control = Jugador.Mando.LIBRE
	for alguien in partida.jugadores():
		if not alguien.es_mio:
			alguien.ver_nombre(true)


func _timbre() -> void:
	while _suena_telefono:
		Sonido.en(_telefono, "telefono", 6.0)
		var paso := create_tween()
		for k in 10:
			paso.tween_property(_telefono, "rotation:z", 0.12 if k % 2 else -0.12, 0.06)
		await esperar(2.4)


# En la casa de alguien que vive sola se enciende una luz. Y hay alguien.
func _silueta() -> void:
	Sonido.musica("", 0.2)
	await esperar(0.7)
	(_ventana.material_override as StandardMaterial3D).albedo_color = Color("ffe08a")
	(_ventana.material_override as StandardMaterial3D).emission_enabled = true
	(_ventana.material_override as StandardMaterial3D).emission = Color("ffd060")
	Sonido.efecto("clic", 0.0)
	await esperar(0.6)
	_sombra.visible = true
	Sonido.efecto("susto_final", 2.0)


func _fin(titulos: Array) -> void:
	partida.marcador.oscurecer(0.96, 0.25)
	await esperar(0.9)
	acabado = true
	Sonido.musica("tema", 1.5)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	partida.raton_suelto = true
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	caja.add_child(_centrado("ScaryNight", 76, Estilo.PIZZA, 1.5))
	caja.add_child(_centrado("Han salido. Esta vez." if partida.jugadores().size() > 1 else "Has salido. Esta vez.", 26, Estilo.HUESO, 0.5))
	if titulos:
		caja.add_child(HSeparator.new())
	for titulo: Array in titulos:
		caja.add_child(_centrado("%s: %s" % [titulo[1], titulo[0]], 20, Estilo.SUAVE, 0.3))
	caja.add_child(HSeparator.new())
	caja.add_child(_centrado("Pulsa Intro para volver a jugar" if manda() else "Quien creó la partida puede empezar otra", 22, Estilo.PIZZA, 0.6))
	if Propina.hay():
		var aire := Control.new()
		aire.custom_minimum_size.y = 18
		caja.add_child(aire)
		var invita := Propina.boton()
		invita.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		invita.focus_mode = Control.FOCUS_NONE # Intro es para volver a jugar
		caja.add_child(invita)
	Marcador.colocar(partida.marcador.capa, caja, 0.36 if Foto.hay() else 0.5, 0.5)
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	if Foto.hay():
		_poner_foto()


# La foto de recuerdo, a un lado, con su botón para guardarla.
func _poner_foto() -> void:
	var lado := VBoxContainer.new()
	lado.add_theme_constant_override("separation", 26)
	var hoja := Foto.papel(minf(400.0, partida.marcador.capa.size.x * 0.3), 0.05)
	lado.add_child(hoja)
	var guarda := Estilo.boton("Guardar la foto")
	guarda.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	guarda.focus_mode = Control.FOCUS_NONE # Intro es para volver a jugar
	guarda.pressed.connect(Foto.guardar)
	lado.add_child(guarda)
	Marcador.colocar(partida.marcador.capa, lado, 0.8, 0.5)
	lado.grow_horizontal = Control.GROW_DIRECTION_BOTH


func _centrado(texto: String, tam: int, tono: Color, gordo: float) -> Label:
	var letra := Estilo.texto(texto, tam, tono, gordo, 8)
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return letra


func _unhandled_input(evento: InputEvent) -> void:
	if acabado and manda() and not partida.pausa and evento.is_action_pressed("empezar"):
		get_viewport().set_input_as_handled()
		partida.otra_vez()


func estado() -> Variant:
	return [_acto, _tiempo if _suena else -1.0, _se_ofrece, _ventana != null]


func poner_estado(datos: Variant) -> void:
	if not datos is Array:
		return
	if datos[3]:
		_abrir_calle()
	if not jugando():
		return
	if datos[2]:
		_empezar_acto(datos[0])
		_quitar_tira()
		_rendirse()
	elif datos[1] >= 0.0:
		_empezar_acto(datos[0])
		_arrancar(datos[1])
