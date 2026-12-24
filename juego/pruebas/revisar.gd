extends Node
## Carga todos los programas del juego y avisa de los que no se entienden.
## godot --headless juego/pruebas/revisar.tscn


func _ready() -> void:
	var malos := 0
	for ruta in _buscar("res://juego"):
		if load(ruta) == null:
			malos += 1
	print("revisados, con fallos: ", malos)
	get_tree().quit(malos)


func _buscar(carpeta: String) -> Array[String]:
	var lista: Array[String] = []
	for sub in DirAccess.get_directories_at(carpeta):
		lista.append_array(_buscar(carpeta + "/" + sub))
	for archivo in DirAccess.get_files_at(carpeta):
		if archivo.ends_with(".gd"):
			lista.append(carpeta + "/" + archivo)
	return lista
