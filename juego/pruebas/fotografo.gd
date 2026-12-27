extends Node
## Enseña la casa desde los sitios que se le piden y espera a que se haga cada foto.
##   ?robot=fotos&vistas=0:0,1.7,-1,0,0;3:2,1.8,-4,30,-5,60;m
## Cada vista es sala:x,y,z,giro,inclinación[,ángulo]. La «m» es el menú.
## Y «x:reloj,mesa,busto» enseña esos modelos sueltos, en fila; «r:condesa» posa para un retrato.
## «y:beto,lp» son mis manos, con la linterna (l) y la pizza (p) o sin nada.
## «a:0» apaga las velas de la sala en la que se está.
## «e:…» es el vestíbulo mientras se espera a los demás, y «f:…», la calle del final.
## Las fotos las hace navegador.mjs con --hasta «FOTOS HECHAS».

var principal: Node
var vistas := ""
## Con gente=1 salen también los cuatro jugadores, parados cerca de la entrada.
var con_gente := false
var linternas := false
var foco := "" # mi linterna: margen, margen de lado y borrosidad de las sombras, fuerza y cuánto cae con la distancia

var _camara: Camera3D


func _ready() -> void:
	Engine.max_fps = 60
	Ajustes.poner("graficos", 1)
	var hechas := 0
	for vista in vistas.split(";"):
		hechas += 1
		if vista == "m":
			await _esperar(2.5)
		else:
			await _colocar(vista)
		var antes := _cuantas()
		print("[fotos] FOTO %02d" % hechas)
		for i in 60:
			await _esperar(0.1)
			if _cuantas() > antes:
				break
		print("[fotos] vista %02d %s: %d dibujos, %d triángulos" % [hechas, vista, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("[fotos] FOTOS HECHAS")


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, true, false, true).timeout


func _cuantas() -> int:
	return int(JavaScriptBridge.eval("window.FOTOS || 0", true)) if OS.has_feature("web") else 0


func _colocar(vista: String) -> void:
	var trozos := vista.split(":")
	var cual := 6 if trozos[0] == "f" else int(trozos[0])
	if not principal.partida:
		Red.solo()
		while not principal.partida:
			await _esperar(0.1)
		await _esperar(0.4)
		principal.partida.marcador.visible = false
	var p: Partida = principal.partida
	if trozos[0] == "a":
		p.reto.adornos.avivar(float(trozos[1]))
		for luz: Node in p.reto.find_children("*", "OmniLight3D", true, false):
			if luz.get("viva") != null:
				luz.set("viva", float(trozos[1]))
		await _esperar(0.3)
		return
	if trozos[0] in ["x", "r", "y"]:
		match trozos[0]:
			"x": _muestrario(p, trozos[1].split(","))
			"r": _retrato(p, trozos[1].split(","))
			"y": _mis_manos(p, trozos[1].split(","))
		await _esperar(0.7)
		return
	if trozos[0] == "e":
		if not _camara:
			_camara = Camera3D.new()
			p.reto.add_child(_camara)
	elif p.sala != cual or not _camara:
		var antes := Time.get_ticks_msec()
		p._ir_a(cual)
		print("[fotos] sala %d levantada en %d ms" % [cual, Time.get_ticks_msec() - antes])
		_camara = Camera3D.new()
		p.reto.add_child(_camara)
		if con_gente:
			_poner_gente(p)
		await _esperar(1.0)
	if trozos[0] == "f" and not p.reto.has_meta("calle"):
		p.reto.set_meta("calle", true)
		p.reto._abrir_calle()
		await _esperar(3.4)
	var n := trozos[1].split_floats(",")
	_camara.position = Vector3(n[0], n[1], n[2])
	_camara.rotation_degrees = Vector3(n[4], n[3], 0)
	_camara.fov = n[5] if n.size() > 5 else 74.0
	_camara.make_current()
	if foco != "" and not _camara.has_node("Foco"):
		var luz := Linterna.foco()
		luz.name = "Foco"
		_camara.add_child(luz)
	if foco != "" and trozos.size() > 2:
		var m := trozos[2].split_floats(",")
		var suya := _camara.get_node("Foco") as SpotLight3D
		suya.shadow_bias = m[0]
		suya.shadow_normal_bias = m[1]
		suya.shadow_blur = m[2]
		suya.light_energy = m[3]
		suya.spot_attenuation = m[4]
	p.yo().figura.visible = con_gente
	p.yo().manos.scale = Vector3.ONE * 0.001 # que no salgan mis manos sueltas en medio de la sala
	await _esperar(0.7)


func _poner_gente(p: Partida) -> void:
	for i in 4:
		var figura := Muneco.new()
		p.reto.add_child(figura)
		figura.cargar(Jugador.PERSONAJES[i].id)
		figura.position = Vector3(-1.5 + i, 0, -3.4 - 0.5 * (i % 2))
		figura.rotation_degrees.y = 160.0 + 14.0 * i
		figura.lleva_linterna = linternas


# Cada modelo ocupa el mismo hueco, sea como sea de grande.
func _muestrario(p: Partida, nombres: PackedStringArray) -> void:
	var viejo := p.get_node_or_null("Muestrario")
	if viejo:
		viejo.free()
	var sitio := Node3D.new()
	sitio.name = "Muestrario"
	p.add_child(sitio)
	sitio.position = Vector3(0, 80, 0)
	var columnas := ceili(sqrt(nombres.size() * 1.8))
	var filas := ceili(float(nombres.size()) / columnas)
	var fondo := Casa.caja(sitio, Vector3(0, 0, -1.6), Vector3(40, 40, 0.1), Casa.color(Color("574a80")), false)
	fondo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in nombres.size():
		var figura := Modelo.traer(nombres[i])
		var medida := Modelo.medida(figura)
		var caja := Node3D.new()
		sitio.add_child(caja)
		caja.position = Vector3((i % columnas - (columnas - 1) * 0.5) * 1.15, ((filas - 1) * 0.5 - i / columnas) * 1.15, 0)
		caja.scale = Vector3.ONE / maxf(medida.size.y, maxf(medida.size.x, medida.size.z))
		caja.rotation_degrees = Vector3(12, -28, 0)
		caja.add_child(figura)
		figura.position = -medida.get_center()
	Casa.luz(sitio, Vector3(-2.0, 2.4, 4.0), Color("ffe9cf"), 2.2, 12.0)
	Casa.luz(sitio, Vector3(3.0, -0.5, 3.0), Color("8fa6ff"), 1.0, 10.0)
	var camara := Camera3D.new()
	sitio.add_child(camara)
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = maxf(filas * 1.15, columnas * 1.15 / 1.78) + 0.1
	camara.position = Vector3(0, 0, 6)
	camara.make_current()
	p.yo().figura.visible = false
	p.marcador.visible = false
	_camara = null


# r:nombre,altura,cuánto se ve,giro,tono del fondo[,pose[,lo que lleva: l linterna, p pizza]]. Con altura 0, se ajusta al modelo entero.
func _retrato(p: Partida, datos: PackedStringArray) -> void:
	var viejo := p.get_node_or_null("Muestrario")
	if viejo:
		viejo.free()
	var sitio := Node3D.new()
	sitio.name = "Muestrario"
	p.add_child(sitio)
	sitio.position = Vector3(0, 80, 0)
	var fondo := Casa.caja(sitio, Vector3(0, 0, -1.4), Vector3(20, 20, 0.1), Casa.color(Color(datos[4])), false)
	fondo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var camara := Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = float(datos[2])
	camara.position = Vector3(0, 0, 5)
	sitio.add_child(camara)
	camara.make_current()
	var nodo: Node3D
	if float(datos[1]) > 0.0:
		nodo = Muneco.new()
		sitio.add_child(nodo)
		nodo.cargar(datos[0])
		nodo.position.y = -float(datos[1])
		if datos.size() > 5:
			nodo.pose = int(datos[5])
		if datos.size() > 6:
			nodo.lleva_linterna = "l" in datos[6]
			nodo.lleva_pizza = "p" in datos[6]
			nodo.agachado = "a" in datos[6]
			nodo.en_aire = "s" in datos[6]
			nodo.velocidad = Vector3(0, 0, 3.4 if "c" in datos[6] else 0.0)
			nodo.mirada = 0.7 if "u" in datos[6] else -0.7 if "d" in datos[6] else 0.0
			if "p" in datos[6]:
				nodo.caja = Modelo.traer("pizza_cerrada")
				nodo.add_child(nodo.caja)
	else:
		nodo = Node3D.new()
		sitio.add_child(nodo)
		var figura := Modelo.traer(datos[0])
		nodo.add_child(figura)
		figura.position = -Modelo.medida(figura).get_center()
	nodo.rotation_degrees.y = float(datos[3])
	Casa.luz(sitio, Vector3(-1.6, 1.4, 2.4), Color("ffe2b8"), 3.0, 9.0)
	Casa.luz(sitio, Vector3(2.4, 0.2, 1.6), Color("a884ff"), 1.0, 8.0)
	p.yo().figura.visible = false
	p.marcador.visible = false
	_camara = null


# Lo que ve cada uno de sus propias manos. Con un tercer dato, desde más cerca.
func _mis_manos(p: Partida, datos: PackedStringArray) -> void:
	var viejo := p.get_node_or_null("Muestrario")
	if viejo:
		viejo.free()
	var sitio := Node3D.new()
	sitio.name = "Muestrario"
	p.add_child(sitio)
	sitio.position = Vector3(0, 80, 0)
	var fondo := Casa.caja(sitio, Vector3(0, 0, -3.0), Vector3(20, 20, 0.1), Casa.color(Color("574a80")), false)
	fondo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var camara := Camera3D.new()
	camara.fov = Jugador.ANGULO
	camara.near = 0.05
	sitio.add_child(camara)
	camara.make_current()
	var manos := Manos.new()
	for quien: Dictionary in Jugador.PERSONAJES:
		if quien.id == datos[0]:
			manos.preparar(quien)
	camara.add_child(manos)
	var lleva := datos[1] if datos.size() > 1 else ""
	for i in 40:
		manos.mover(0.03, Vector3.ZERO, "p" in lleva, "l" in lleva)
	Casa.luz(sitio, Vector3(-1.0, 1.2, 0.8), Color("ffe2b8"), 2.2, 9.0)
	Casa.luz(sitio, Vector3(1.4, 0.4, -1.4), Color("a884ff"), 1.0, 8.0)
	p.yo().figura.visible = false
	p.marcador.visible = false
	_camara = null
