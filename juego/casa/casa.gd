class_name Casa
## Piezas con las que se levantan las salas. Cada sala empieza en z = 0 y avanza
## hacia -z; las dos puertas están en el centro de los lados cortos.

const PARED := 0.2
const PUERTA := Vector2(1.7, 2.6)
## Hueco entre dos salas: el grosor de sus dos paredes.
const ENTRE := PARED * 2.0


static func color(tono: Color, rugoso := 0.85, brilla := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tono
	material.roughness = rugoso
	material.metallic_specular = 0.3
	if brilla > 0.0:
		material.emission_enabled = true
		material.emission = tono
		material.emission_energy_multiplier = brilla
	return material


## Madera, piedra (veta 0) u oro viejo (metal 1). Responde a las velas de la sala.
static func madera(tono: Color, veta := 1.0, aspero := 0.6, metal := 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/madera.gdshader")
	material.set_shader_parameter("tono", tono)
	material.set_shader_parameter("veta", veta)
	material.set_shader_parameter("aspero", aspero)
	material.set_shader_parameter("metal", metal)
	return material


## Terciopelo para cortinas, telones y doseles.
static func tela(tono: Color, borde := Color("d9a75a"), greca := 0.07, dibujo := 0.35) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/tela.gdshader")
	material.set_shader_parameter("tono", tono)
	material.set_shader_parameter("borde", borde)
	material.set_shader_parameter("greca", greca)
	material.set_shader_parameter("dibujo", dibujo)
	return material


## estilo: 0 damasco, 1 rayas, 2 azulejos, 3 lunas y estrellas, 4 plumas.
static func papel(fondo: Color, dibujo: Color, zocalo_de: Color, zocalo := 1.0, grande := 0.62, estilo := 0, oro := Color("9e7340")) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/papel.gdshader")
	material.set_shader_parameter("fondo", fondo)
	material.set_shader_parameter("dibujo", dibujo)
	material.set_shader_parameter("madera", zocalo_de)
	material.set_shader_parameter("oro", oro)
	material.set_shader_parameter("zocalo", zocalo)
	material.set_shader_parameter("grande", grande)
	material.set_shader_parameter("estilo", estilo)
	return material


## tipo: 0 casetones, 1 cielo estrellado, 2 escayola, 3 tablones.
static func techo(tipo: int, fondo: Color, dibujo: Color, celda := Vector2(1.6, 1.6)) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/techo.gdshader")
	material.set_shader_parameter("tipo", tipo)
	material.set_shader_parameter("fondo", fondo)
	material.set_shader_parameter("dibujo", dibujo)
	material.set_shader_parameter("celda", celda)
	return material


static func suelo(tipo: int, uno: Color, dos: Color, medida := 0.6) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/suelo.gdshader")
	material.set_shader_parameter("tipo", tipo)
	material.set_shader_parameter("uno", uno)
	material.set_shader_parameter("dos", dos)
	material.set_shader_parameter("medida", medida)
	return material


static func caja(padre: Node3D, centro: Vector3, tam: Vector3, material: Material, choca := true) -> MeshInstance3D:
	var nodo := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tam
	nodo.mesh = malla
	nodo.material_override = material
	nodo.position = centro
	padre.add_child(nodo)
	if choca:
		choque(padre, centro, tam)
	return nodo


static func choque(padre: Node3D, centro: Vector3, tam: Vector3, giro := 0.0) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tam
	cuerpo.add_child(forma)
	cuerpo.position = centro
	cuerpo.rotation.y = giro
	padre.add_child(cuerpo)
	return cuerpo


## Cuatro paredes con zócalo y cornisa, suelo y techo.
static func sala(padre: Node3D, medidas: Vector3, pared: Material, piso: Material, techo_de: Material, moldura: Material, entrada := true, salida := true) -> void:
	var ancho := medidas.x
	var alto := medidas.y
	var largo := medidas.z
	var adornos := Decorado.de(padre)
	adornos.pintar([pared, piso, techo_de, moldura])
	caja(padre, Vector3(0, -0.1, -largo * 0.5), Vector3(ancho + ENTRE, 0.2, largo + ENTRE), piso)
	caja(padre, Vector3(0, alto + 0.1, -largo * 0.5), Vector3(ancho + ENTRE, 0.2, largo + ENTRE), techo_de)
	for lado: float in [-1.0, 1.0]:
		caja(padre, Vector3(lado * (ancho + PARED) * 0.5, alto * 0.5, -largo * 0.5), Vector3(PARED, alto, largo + ENTRE), pared)
		_molduras(adornos, Vector3(lado * ancho * 0.5, 0, 0), Vector3(lado * ancho * 0.5, 0, -largo), Vector3(-lado, 0, 0), alto, pared, moldura)
	_frente(padre, adornos, PARED * 0.5, 0.0, ancho, alto, pared, moldura, entrada, -1.0)
	_frente(padre, adornos, -largo - PARED * 0.5, -largo, ancho, alto, pared, moldura, salida, 1.0)


static func _frente(padre: Node3D, adornos: Decorado, z: float, cara: float, ancho: float, alto: float, pared: Material, moldura: Material, hueco: bool, mira: float) -> void:
	var fuera := Vector3(0, 0, mira)
	if not hueco:
		caja(padre, Vector3(0, alto * 0.5, z), Vector3(ancho, alto, PARED), pared)
		_molduras(adornos, Vector3(-ancho * 0.5, 0, cara), Vector3(ancho * 0.5, 0, cara), fuera, alto, pared, moldura)
		return
	var lateral := (ancho - PUERTA.x) * 0.5
	for lado: float in [-1.0, 1.0]:
		var x := lado * (PUERTA.x + lateral) * 0.5
		caja(padre, Vector3(x, alto * 0.5, z), Vector3(lateral, alto, PARED), pared)
		_molduras(adornos, Vector3(lado * PUERTA.x * 0.5, 0, cara), Vector3(lado * ancho * 0.5, 0, cara), fuera, alto, pared, moldura, false)
	caja(padre, Vector3(0, (alto + PUERTA.y) * 0.5, z), Vector3(PUERTA.x, alto - PUERTA.y, PARED), pared)
	adornos.obra.perfil(Obra.CORNISA, Vector3(-ancho * 0.5, alto, cara), Vector3(ancho * 0.5, alto, cara), fuera, moldura)


static func _molduras(adornos: Decorado, desde: Vector3, hasta: Vector3, fuera: Vector3, alto: float, pared: Material, moldura: Material, cornisa := true) -> void:
	var zocalo := 1.0
	if pared is ShaderMaterial and pared.get_shader_parameter("zocalo") != null:
		zocalo = pared.get_shader_parameter("zocalo")
	adornos.obra.perfil(Obra.RODAPIE, desde, hasta, fuera, moldura)
	if zocalo > 0.2:
		adornos.obra.perfil(Obra.LISTON, desde + Vector3.UP * zocalo, hasta + Vector3.UP * zocalo, fuera, moldura)
	if pared is ShaderMaterial and pared.get_shader_parameter("estilo") == 2:
		adornos.obra.perfil(Obra.LISTON, desde + Vector3.UP * 2.05, hasta + Vector3.UP * 2.05, fuera, moldura)
	if cornisa:
		adornos.obra.perfil(Obra.CORNISA, desde + Vector3.UP * alto, hasta + Vector3.UP * alto, fuera, moldura)


## Vigas cruzadas que dibujan los casetones del techo.
static func vigas(padre: Node3D, medidas: Vector3, celda: Vector2, material: Material, gordo := Vector2(0.2, 0.2)) -> void:
	var adornos := Decorado.de(padre)
	adornos.pintar([material])
	var y := medidas.y - gordo.y * 0.5
	if celda.x > 0.0:
		for i in range(-floori(medidas.x * 0.5 / celda.x + 0.5), floori(medidas.x * 0.5 / celda.x + 0.5) + 1):
			var x := (i + 0.5) * celda.x
			if absf(x) < medidas.x * 0.5 - 0.1:
				adornos.obra.caja(Vector3(x, y + 0.02, -medidas.z * 0.5), Vector3(gordo.x * 0.8, gordo.y - 0.04, medidas.z), material, Basis.IDENTITY, 0.03)
	for i in ceili(medidas.z / celda.y) + 1:
		var z := -(i + 0.5) * celda.y
		if z > -medidas.z + 0.1:
			adornos.obra.caja(Vector3(0, y, z), Vector3(medidas.x, gordo.y, gordo.x), material, Basis.IDENTITY, 0.03)


## Coloca un mueble. Con choque, nadie puede atravesarlo.
static func mueble(padre: Node3D, nombre: String, donde: Vector3, giro := 0.0, tam := 1.0, choca := true) -> Node3D:
	var nodo := Node3D.new()
	nodo.position = donde
	nodo.rotation.y = deg_to_rad(giro)
	var figura := Modelo.traer(nombre)
	figura.scale = Vector3.ONE * tam
	nodo.add_child(figura)
	padre.add_child(nodo)
	var medida := Modelo.medida(figura)
	if choca and medida.size != Vector3.ZERO:
		choque(nodo, medida.get_center() * tam, medida.size * tam)
	var adornos := Decorado.de(padre)
	if adornos and nodo.is_inside_tree():
		if nombre in Decorado.CON_LLAMA:
			Modelo.vestir(figura, adornos.pintura_llamas)
			adornos.encender(nombre, adornos.global_transform.affine_inverse() * figura.global_transform)
		if choca and padre == adornos.get_parent() and donde.y < 0.05:
			var centro := donde + Basis(Vector3.UP, nodo.rotation.y) * (medida.get_center() * tam)
			adornos.sombra(Vector3(centro.x, 0, centro.z), medida.size.x * tam * 1.5 + 0.1, medida.size.z * tam * 1.5 + 0.1, nodo.rotation.y)
	return nodo


## Para lo que está pegado a una luz: su sombra llenaría las paredes de manchas.
static func sin_sombra(nodo: Node3D) -> void:
	for malla in Modelo.mallas(nodo):
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _sombra(lampara: Light3D, con_sombra: bool) -> void:
	lampara.shadow_bias = 0.12
	lampara.shadow_normal_bias = 2.5
	lampara.shadow_blur = 1.6
	if con_sombra:
		lampara.add_to_group("sombras")
		lampara.shadow_enabled = not Ajustes.rapidos()


static func luz(padre: Node3D, donde: Vector3, tono: Color, fuerza: float, alcance: float, sombra := false) -> OmniLight3D:
	var lampara := OmniLight3D.new()
	lampara.position = donde
	lampara.light_color = tono
	lampara.light_energy = fuerza
	lampara.omni_range = alcance
	lampara.omni_attenuation = 1.1
	lampara.light_specular = 0.4
	_sombra(lampara, sombra)
	padre.add_child(lampara)
	return lampara


## Una luz que tiembla como una llama.
static func llama(padre: Node3D, donde: Vector3, tono: Color, fuerza: float, alcance: float, sombra := false) -> OmniLight3D:
	var lampara := luz(padre, donde, tono, fuerza, alcance, sombra)
	lampara.set_script(preload("res://juego/casa/llama.gd"))
	lampara.fuerza = fuerza
	lampara.set_process(true) # ya estaba en la sala: sin esto no temblaría nunca
	return lampara


static func foco(padre: Node3D, donde: Vector3, hacia: Vector3, tono: Color, fuerza: float, alcance: float, angulo: float, sombra := false) -> SpotLight3D:
	var lampara := SpotLight3D.new()
	lampara.light_color = tono
	lampara.light_energy = fuerza
	lampara.spot_range = alcance
	lampara.spot_angle = angulo
	lampara.spot_angle_attenuation = 0.8
	_sombra(lampara, sombra)
	padre.add_child(lampara)
	apuntar(lampara, donde, hacia)
	return lampara


## Coloca un nodo mirando a un punto, aunque esté justo encima.
static func apuntar(nodo: Node3D, donde: Vector3, hacia: Vector3) -> void:
	var rumbo := (hacia - donde).normalized()
	var arriba := Vector3.UP if absf(rumbo.y) < 0.98 else Vector3.FORWARD
	nodo.transform = Transform3D(Basis.looking_at(rumbo, arriba), donde)
