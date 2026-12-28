class_name Foto
extends RefCounted
## La foto de recuerdo: lo que se ve en pantalla, sin letreros, revelado en una copia con
## su marco blanco y su pie escrito a mano. Se guarda en el ordenador de cada cual.

const TAM := Vector2i(1200, 1060)
const HUECO := Rect2i(50, 50, 1100, 825)

## La última que se ha hecho. Sirve para enseñarla al final y para guardarla.
static var ultima: Image


## Dispara y revela. «intruso» solo existe en el instante de la foto.
static func hacer(marcador: Marcador, pie: String, intruso: Node3D = null) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ventana := marcador.get_viewport()
	# Quien tenga el menú abierto también quiere salir bien.
	var tapan := marcador.get_tree().get_nodes_in_group("tapan_la_foto").filter(func(capa: CanvasLayer) -> bool: return capa.visible)
	var teclado := ventana.gui_get_focus_owner() # al esconder el menú, lo marcado se desmarca
	for capa: CanvasLayer in tapan:
		capa.visible = false
	marcador.despejar_para_la_foto(true)
	if intruso:
		intruso.visible = true
	await RenderingServer.frame_post_draw
	var vista := ventana.get_texture().get_image()
	for capa: Variant in tapan:
		if is_instance_valid(capa):
			capa.visible = true
	if is_instance_valid(teclado) and teclado.is_visible_in_tree():
		teclado.grab_focus()
	if not is_instance_valid(marcador):
		return
	if is_instance_valid(intruso):
		intruso.visible = false
	marcador.despejar_para_la_foto(false)
	marcador.fundir(Color.WHITE, 0.9)
	Sonido.efecto("clic", 6.0, 0.7)
	Sonido.efecto("clic", 2.0, 1.4)
	ultima = await _revelar(marcador, vista, pie)


## En la copia sale quien no estaba. Siempre es el pato, y se pone delante de la cámara.
static func intruso(donde: Node3D, camara: Camera3D) -> Node3D:
	var pato := Modelo.traer("pato")
	donde.add_child(pato)
	var ojo := camara.global_transform
	pato.global_transform = Transform3D(ojo.basis * Basis.from_euler(Vector3(0, 0.55, 0.16)), ojo.origin + ojo.basis * Vector3(0.62, -0.62, -1.5))
	pato.visible = false
	return pato


static func _revelar(marcador: Marcador, vista: Image, pie: String) -> Image:
	# Se recorta a la forma del papel, por el centro.
	var forma := float(HUECO.size.x) / HUECO.size.y
	var trozo := Vector2i(mini(vista.get_width(), roundi(vista.get_height() * forma)), mini(vista.get_height(), roundi(vista.get_width() / forma)))
	vista = vista.get_region(Rect2i((vista.get_size() - trozo) / 2, trozo))
	var cuarto := SubViewport.new()
	cuarto.size = TAM
	cuarto.disable_3d = true
	cuarto.render_target_update_mode = SubViewport.UPDATE_ONCE
	var papel := ColorRect.new()
	papel.color = Color("fbf6ee")
	papel.size = TAM
	cuarto.add_child(papel)
	var copia := TextureRect.new()
	copia.texture = ImageTexture.create_from_image(vista)
	copia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	copia.position = HUECO.position
	copia.size = HUECO.size
	cuarto.add_child(copia)
	var letra := Estilo.texto(pie, 52, Color("4a2a5e"), 1.0)
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letra.position = Vector2(HUECO.position.x, HUECO.end.y + 8)
	letra.size = Vector2(HUECO.size.x, TAM.y - HUECO.end.y - 22)
	letra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cuarto.add_child(letra)
	var marca := Estilo.texto("ScaryNight", 40, Color(1, 1, 1, 0.92), 1.0, 12)
	marca.position = Vector2(HUECO.position.x + 26, HUECO.position.y + 16)
	cuarto.add_child(marca)
	marcador.add_child(cuarto)
	# Los nombres largos no caben en una línea grande: se encogen hasta que quepan en dos.
	var tam := 52
	while tam > 26 and letra.get_line_count() * letra.get_line_height() > letra.size.y:
		tam -= 4
		letra.add_theme_font_size_override("font_size", tam)
	await RenderingServer.frame_post_draw
	var foto := cuarto.get_texture().get_image()
	cuarto.queue_free()
	return foto


## La copia de papel, para ponerla en pantalla.
static func papel(ancho: float, torcida := -0.06) -> Control:
	var hoja := TextureRect.new()
	hoja.texture = ImageTexture.create_from_image(ultima)
	hoja.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hoja.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hoja.custom_minimum_size = Vector2(ancho, ancho * TAM.y / TAM.x)
	hoja.pivot_offset = hoja.custom_minimum_size * 0.5
	hoja.rotation = torcida
	hoja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return hoja


## La enseña a toda pantalla un momento, recién salida de la cámara.
static func ensenar(marcador: Marcador, segundos: float) -> void:
	if not ultima or not is_instance_valid(marcador):
		return
	var hoja := papel(minf(620.0, marcador.capa.size.y * 0.86))
	Marcador.colocar(marcador.capa, hoja, 0.5, 0.5)
	hoja.scale = Vector2.ONE * 0.2
	hoja.rotation = 0.9
	var paso := hoja.create_tween()
	paso.tween_property(hoja, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.parallel().tween_property(hoja, "rotation", -0.05, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	paso.tween_interval(segundos)
	paso.tween_property(hoja, "modulate:a", 0.0, 0.35)
	paso.tween_callback(hoja.queue_free)


static func ensenar_tras(marcador: Marcador, pie: String, intruso: Node3D, segundos: float) -> void:
	await hacer(marcador, pie, intruso)
	if is_instance_valid(intruso):
		intruso.queue_free()
	ensenar(marcador, segundos)


static func hay() -> bool:
	return ultima != null


## La descarga como cualquier otra imagen.
static func guardar() -> void:
	if not ultima:
		return
	var datos := ultima.save_jpg_to_buffer(0.92)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(datos, "ScaryNight.jpg", "image/jpeg")
	else:
		ultima.save_jpg(OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("ScaryNight.jpg"), 0.92)
