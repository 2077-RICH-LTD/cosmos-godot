extends Resource
class_name EntityDefBase

const AbilityDefBaseScript = preload("res://scripts/core/base/ability_def_base.gd")

@export var definition_id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D
@export var tags: PackedStringArray = PackedStringArray()
@export var base_stats: Dictionary = {}
@export var ability_defs: Array[Resource] = []

func get_ability_defs() -> Array:
	var result: Array = []
	for ability_def in ability_defs:
		if ability_def != null and ability_def is AbilityDefBaseScript:
			result.append(ability_def)
	return result

func get_stat(stat_key: String, default_value := 0.0) -> float:
	return float(base_stats.get(stat_key, default_value))

func has_tag(tag: String) -> bool:
	return tags.has(tag)

