class_name Ensayo
extends Node
## El ensayo general. La primera vez que algo sale en pantalla, la tarjeta gráfica
## tiene que prepararlo, y a mitad de partida eso es un tirón. Lo mismo pasa con cada
## canción. Por eso, antes de abrir la puerta, la casa entera se enseña una vez detrás
## de la pantalla de carga.

## Si un ordenador tarda más que esto, se abre igual y lo que falte se prepara sobre la marcha.
const TOPE := 30000
## Con la página tapada el navegador no pinta y el ensayo se para: ese rato no cuenta.
const TOPE_POR_SALA := 6000

## Lo que ya está preparado se tira en cuanto nadie lo usa: aquí se guarda para toda la noche.
static var _guardado: Array[Resource] = []

var _partida: Partida
var _focos: Array[SpotLight3D] = []


func hacer() -> void:
	var desde := Time.get_ticks_msec()
	var gastado := 0
	AudioServer.set_bus_mute(0, true)
	_partida = Partida.new()
	add_child(_partida)
	_partida.marcador.hide()
	_partida.set_process_unhandled_input(false)
	var salas := Partida.SALAS.size() + 1
	for cual in salas:
		_contar(cual, salas)
		await get_tree().process_frame
		if gastado > TOPE:
			break
		var antes := Time.get_ticks_msec()
		Sonido.preparar(cual, salas)
		await _ensayar(cual)
		gastado += mini(Time.get_ticks_msec() - antes, TOPE_POR_SALA)
	_partida.queue_free()
	Sonido.musica("", 0.0)
	await get_tree().process_frame
	AudioServer.set_bus_mute(0, false)
	_contar(salas, salas)
	print("Ensayo general: %.1f s" % ((Time.get_ticks_msec() - desde) / 1000.0))


# La pantalla de carga enseña por qué sala va.
func _contar(van: int, total: int) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.ENSAYO && ENSAYO(%d, %d)" % [van, total])


func _ensayar(cual: int) -> void:
	if cual != _partida.sala:
		_partida._ir_a(cual)
	_partida.fase = Partida.Fase.PRESENTACION
	var reto := _partida.reto
	var mio := _partida.yo()
	# Desde fuera y desde lo alto, para que quepa todo.
	var lejos := maxf(reto.medidas.x * 0.55, reto.medidas.y) + 1.5
	var ojo := Vector3(0, reto.medidas.y * 0.6, lejos)
	mio.mirar_desde(Transform3D(Basis.looking_at(Vector3(0, reto.medidas.y * 0.4, -reto.medidas.z * 0.5) - ojo), ojo), 100.0)
	mio.manos.visible = true
	_partida.pizza.dar(mio.id)
	_partida.pizza.visible = true
	# Cada cosa se prepara de una forma si le da una linterna con sombra, de otra si es
	# sin sombra y de otra si no le da ninguna.
	_alumbrar(mio.camara)
	_ensenar_lo_suelto(mio.camara)
	for paso in 3:
		_focos[0].visible = paso == 1
		_focos[1].visible = paso == 2
		mio.linterna = paso == 2
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	_guardar(reto)
	_guardar(mio)


func _alumbrar(ojo: Camera3D) -> void:
	if _focos:
		return
	for con_sombra: bool in [true, false]:
		var foco := Linterna.foco()
		foco.spot_angle = 85.0
		foco.spot_range = 60.0
		foco.position = Vector3.ZERO
		if not con_sombra:
			foco.remove_from_group("sombras")
			foco.shadow_enabled = false
		ojo.add_child(foco)
		_focos.append(foco)


# Lo que no está en ninguna sala hasta que alguien lo saca: las manos vacías y los
# carteles que se leen a través de las cosas.
func _ensenar_lo_suelto(ojo: Camera3D) -> void:
	if ojo.has_node("Suelto"):
		return
	var suelto := Node3D.new()
	suelto.name = "Suelto"
	suelto.position.z = -1.6
	ojo.add_child(suelto)
	suelto.add_child(Modelo.traer("mano"))
	for clavado: bool in [false, true]:
		var letra := Label3D.new()
		letra.text = "¡Pato!"
		letra.font = Estilo.letra(1.0 if not clavado else 0.6)
		letra.outline_size = 14
		letra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letra.no_depth_test = true
		letra.fixed_size = clavado
		letra.pixel_size = 0.0011 if clavado else 0.004
		suelto.add_child(letra)


func _guardar(de: Node) -> void:
	_guardado.append(de.get_script())
	for nodo: GeometryInstance3D in de.find_children("*", "GeometryInstance3D", true, false):
		_guardar_pintura(nodo.material_override)
		_guardar_pintura(nodo.material_overlay)
		var malla: Mesh = null
		if nodo is MeshInstance3D:
			malla = nodo.mesh
			for i in nodo.get_surface_override_material_count():
				_guardar_pintura(nodo.get_surface_override_material(i))
		elif nodo is MultiMeshInstance3D and nodo.multimesh:
			malla = nodo.multimesh.mesh
		elif nodo is CPUParticles3D:
			malla = nodo.mesh
		if malla:
			for i in malla.get_surface_count():
				_guardar_pintura(malla.surface_get_material(i))


func _guardar_pintura(pintura: Material) -> void:
	var que: Resource = (pintura as ShaderMaterial).shader if pintura is ShaderMaterial else pintura
	if que and que not in _guardado:
		_guardado.append(que)
