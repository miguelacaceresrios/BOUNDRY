class_name ModLoader
extends RefCounted
## Monta los mods del jugador antes de cargar el contenido.
##
## Cada mod es un archivo [code].pck[/code] o [code].zip[/code] en
## [code]user://mods/[/code] cuyos archivos viven bajo [code]res://mods/<nombre>/[/code]
## (por ejemplo [code]res://mods/mi_mod/parts/laser.tres[/code]).
## Más adelante Steam Workshop solo tendrá que dejar los archivos en esa carpeta.

const USER_MODS_DIR := "user://mods"

static var _loaded := false
static var loaded_mods: PackedStringArray = []


static func load_all() -> void:
	if _loaded:
		return
	_loaded = true
	DirAccess.make_dir_recursive_absolute(USER_MODS_DIR)
	for file in DirAccess.get_files_at(USER_MODS_DIR):
		if not (file.ends_with(".pck") or file.ends_with(".zip")):
			continue
		var path := USER_MODS_DIR.path_join(file)
		if ProjectSettings.load_resource_pack(path, false):
			loaded_mods.append(file.get_basename())
		else:
			push_warning("No se pudo cargar el mod: %s" % path)
	if not loaded_mods.is_empty():
		ContentRegistry.clear_cache()
		print("Mods cargados: ", ", ".join(loaded_mods))
