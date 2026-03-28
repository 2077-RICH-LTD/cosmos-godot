extends RefCounted
class_name GameEntityBase

const StatBlockScript = preload("res://scripts/core/base/stat_block.gd")
const AbilityControllerScript = preload("res://scripts/core/base/ability_controller.gd")
const EffectContextScript = preload("res://scripts/core/base/effect_context.gd")

var entity_id: String = ""
var entity_type: String = "entity"
var definition = null
var tags: PackedStringArray = PackedStringArray()
var state_id: String = "active"
var state_flags: Dictionary = {}
var stat_block = StatBlockScript.new()
var ability_controller = AbilityControllerScript.new(self)

func setup_from_def(p_definition, p_entity_id := "") -> void:
	definition = p_definition
	entity_id = p_entity_id if not p_entity_id.is_empty() else p_definition.definition_id
	tags = p_definition.tags.duplicate()
	stat_block.load_from_dictionary(p_definition.base_stats)
	ability_controller.set_owner(self)
	ability_controller.build_from_defs(p_definition.get_ability_defs())

func get_state_id() -> String:
	return state_id

func set_state_id(p_state_id: String) -> void:
	state_id = p_state_id

func set_state_flag(flag_key: String, enabled: bool) -> void:
	state_flags[flag_key] = enabled

func has_state_flag(flag_key: String) -> bool:
	return bool(state_flags.get(flag_key, false))

func has_tag(tag: String) -> bool:
	return tags.has(tag)

func build_effect_context(trigger_id: String, target = null, payload := {}):
	return EffectContextScript.new(trigger_id, self, target, payload)

func collect_modifiers(trigger_id: String, target = null, payload := {}) -> Array:
	return ability_controller.collect_modifiers(build_effect_context(trigger_id, target, payload))

func rebuild_runtime_stats() -> void:
	if definition == null:
		return
	stat_block.load_from_dictionary(definition.base_stats)
	for modifier in collect_modifiers("rebuild", self):
		modifier.apply_to(stat_block)

