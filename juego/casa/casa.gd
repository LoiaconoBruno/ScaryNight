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


static func papel(fondo: Color, dibujo: Color, madera: Color, zocalo := 1.0, grande := 0.62) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://juego/casa/papel.gdshader")
	material.set_shader_parameter("fondo", fondo)
	material.set_shader_parameter("dibujo", dibujo)
	material.set_shader_parameter("madera", madera)
	material.set_shader_parameter("zocalo", zocalo)
	material.set_shader_parameter("grande", grande)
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
static func sala(padre: Node3D, medidas: Vector3, pared: Material, piso: Material, techo: Material, moldura: Material, entrada := true, salida := true) -> void:
	var ancho := medidas.x
	var alto := medidas.y
	var largo := medidas.z
	caja(padre, Vector3(0, -0.1, -largo * 0.5), Vector3(ancho + ENTRE, 0.2, largo + ENTRE), piso)
	caja(padre, Vector3(0, alto + 0.1, -largo * 0.5), Vector3(ancho + ENTRE, 0.2, largo + ENTRE), techo)
	for lado: float in [-1.0, 1.0]:
		caja(padre, Vector3(lado * (ancho + PARED) * 0.5, alto * 0.5, -largo * 0.5), Vector3(PARED, alto, largo + ENTRE), pared)
		_molduras(padre, Vector3(lado * ancho * 0.5, 0, -largo * 0.5), Vector3(0.05, 0, largo), alto, moldura)
	_frente(padre, PARED * 0.5, 0.0, ancho, alto, pared, moldura, entrada)
	_frente(padre, -largo - PARED * 0.5, -largo, ancho, alto, pared, moldura, salida)


static func _frente(padre: Node3D, z: float, cara: float, ancho: float, alto: float, pared: Material, moldura: Material, hueco: bool) -> void:
	if not hueco:
		caja(padre, Vector3(0, alto * 0.5, z), Vector3(ancho, alto, PARED), pared)
		_molduras(padre, Vector3(0, 0, cara), Vector3(ancho, 0, 0.05), alto, moldura)
		return
	var lateral := (ancho - PUERTA.x) * 0.5
	for lado: float in [-1.0, 1.0]:
		var x := lado * (PUERTA.x + lateral) * 0.5
		caja(padre, Vector3(x, alto * 0.5, z), Vector3(lateral, alto, PARED), pared)
		_molduras(padre, Vector3(x, 0, cara), Vector3(lateral, 0, 0.05), alto, moldura)
	caja(padre, Vector3(0, (alto + PUERTA.y) * 0.5, z), Vector3(PUERTA.x, alto - PUERTA.y, PARED), pared)
	caja(padre, Vector3(0, alto - 0.08, cara), Vector3(PUERTA.x, 0.16, 0.12), moldura, false)


static func _molduras(padre: Node3D, base: Vector3, tam: Vector3, alto: float, moldura: Material) -> void:
	var gordo := func(g: float, h: float) -> Vector3:
		return Vector3(tam.x if tam.x > 0.1 else g, h, tam.z if tam.z > 0.1 else g)
	caja(padre, base + Vector3(0, 0.07, 0), gordo.call(0.06, 0.14), moldura, false)
	caja(padre, base + Vector3(0, 1.02, 0), gordo.call(0.09, 0.07), moldura, false)
	caja(padre, base + Vector3(0, alto - 0.08, 0), gordo.call(0.16, 0.16), moldura, false)


## Coloca un mueble. Con choque, nadie puede atravesarlo.
static func mueble(padre: Node3D, nombre: String, donde: Vector3, giro := 0.0, tam := 1.0, choca := true) -> Node3D:
	var nodo := Node3D.new()
	nodo.position = donde
	nodo.rotation.y = deg_to_rad(giro)
	var figura := Modelo.traer(nombre)
	figura.scale = Vector3.ONE * tam
	nodo.add_child(figura)
	padre.add_child(nodo)
	if choca:
		var medida := Modelo.medida(figura)
		if medida.size != Vector3.ZERO:
			choque(nodo, medida.get_center() * tam, medida.size * tam)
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
