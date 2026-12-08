class_name MetaProgress
extends RefCounted
## Progreso que sobrevive entre runs, guardado en disco.

const SAVE_PATH := "user://meta.cfg"

static var scrap := 0
static var best_round := 0
static var runs_played := 0

static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	scrap = config.get_value("meta", "scrap", 0)
	best_round = config.get_value("meta", "best_round", 0)
	runs_played = config.get_value("meta", "runs_played", 0)


## Registra una run terminada y devuelve la chatarra ganada.
static func record_run(round_reached: int, rounds_cleared: int) -> int:
	ensure_loaded()
	var earned := rounds_cleared * 5 + round_reached * 2
	scrap += earned
	best_round = maxi(best_round, round_reached)
	runs_played += 1
	_save()
	return earned


static func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "scrap", scrap)
	config.set_value("meta", "best_round", best_round)
	config.set_value("meta", "runs_played", runs_played)
	config.save(SAVE_PATH)
