class_name Relevo
## Una animación por cosa: la nueva corta a la anterior. Si dos mueven lo mismo a
## la vez, gana la que acaba la última, que suele ser la vieja.


static func paso(dueno: Node, cosa: Object, clave := &"relevo") -> Tween:
	if cosa.has_meta(clave):
		(cosa.get_meta(clave) as Tween).kill()
	var nuevo := dueno.create_tween()
	cosa.set_meta(clave, nuevo)
	return nuevo
