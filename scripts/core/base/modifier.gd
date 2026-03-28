extends RefCounted
class_name Modifier

const StatBlockScript = preload("res://scripts/core/base/stat_block.gd")

const MODE_FLAT := "flat"
const MODE_PERCENT := "percent"

var stat_key: String = ""
var mode: String = MODE_FLAT
var value: float = 0.0
var source_id: String = ""

func _init(p_stat_key := "", p_mode := MODE_FLAT, p_value := 0.0, p_source_id := "") -> void:
	stat_key = p_stat_key
	mode = p_mode
	value = p_value
	source_id = p_source_id

func apply_to(stat_block) -> void:
	if stat_key.is_empty():
		return
	if stat_block == null or not (stat_block is StatBlockScript):
		return
	if mode == MODE_PERCENT:
		stat_block.add_percent(stat_key, value)
		return
	stat_block.add_flat(stat_key, value)

