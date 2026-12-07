class_name PartCatalog
extends RefCounted
## Lista de piezas disponibles en el taller, en el orden en que se muestran.

const PARTS: Array[PartDefinition] = [
	preload("res://resources/parts/bumper.tres"),
	preload("res://resources/parts/ring.tres"),
]
