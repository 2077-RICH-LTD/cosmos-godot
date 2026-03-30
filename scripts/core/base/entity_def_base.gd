extends Resource
class_name EntityDefBase

const AbilityDefBaseScript = preload("res://scripts/core/base/ability_def_base.gd")
const GameEntityBaseScript = preload("res://scripts/core/base/game_entity_base.gd")

@export var definition_id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D
@export var tags: PackedStringArray = PackedStringArray()
@export var base_stats: Dictionary = {}
@export var ability_defs: Array[Resource] = []
@export var entity_script: Script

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

func prepare_runtime_data() -> void:
	pass

func instantiate_entity(p_entity_id := ""):
	var script_to_spawn: Script = entity_script if entity_script != null else _get_default_entity_script()
	if script_to_spawn == null:
		push_warning("EntityDefBase.instantiate_entity failed: no entity script set for %s" % definition_id)
		return null

	var entity = script_to_spawn.new()
	if entity == null:
		push_warning("EntityDefBase.instantiate_entity failed: could not instantiate script for %s" % definition_id)
		return null
	if not (entity is GameEntityBaseScript):
		push_warning("EntityDefBase.instantiate_entity failed: spawned object is not GameEntityBase for %s" % definition_id)
		return null

	entity.setup_from_def(self, p_entity_id)
	return entity

func _get_default_entity_script() -> Script:
	return GameEntityBaseScript

