class_name ContentRegistry
extends RefCounted
## Punto único para obtener el contenido del juego (piezas, enemigos, patrones).
##
## Carga todos los recursos de cada carpeta de contenido, tanto del juego base
## ([code]res://resources/<tipo>[/code]) como de cada mod montado
## ([code]res://mods/<mod>/<tipo>[/code]). Añadir contenido es solo añadir archivos.

const BASE_DIR := "res://resources"
const MODS_DIR := "res://mods"

static var _cache: Dictionary[String, Array] = {}


static func parts() -> Array:
	var list := _load_kind("parts")
	list.sort_custom(func(a: PartDefinition, b: PartDefinition) -> bool: return a.base_cost < b.base_cost)
	return list


static func enemies() -> Array:
	return _load_kind("enemies")


static func patterns() -> Array:
	return _load_kind("patterns")


## Olvida lo cargado (por ejemplo, después de montar mods nuevos).
static func clear_cache() -> void:
	_cache.clear()


static func _load_kind(kind: String) -> Array:
	if _cache.has(kind):
		return _cache[kind].duplicate()
	var dirs: Array[String] = [BASE_DIR.path_join(kind)]
	if DirAccess.dir_exists_absolute(MODS_DIR):
		for mod in ResourceLoader.list_directory(MODS_DIR):
			if mod.ends_with("/"):
				dirs.append(MODS_DIR.path_join(mod).path_join(kind))
	var found: Array = []
	for dir in dirs:
		if not DirAccess.dir_exists_absolute(dir):
			continue
		var files := Array(ResourceLoader.list_directory(dir))
		files.sort()  # Orden estable: las semillas deben dar siempre la misma run.
		for file: String in files:
			if file.ends_with(".tres") or file.ends_with(".res"):
				var resource := load(dir.path_join(file))
				if resource:
					found.append(resource)
	_cache[kind] = found
	return found.duplicate()
