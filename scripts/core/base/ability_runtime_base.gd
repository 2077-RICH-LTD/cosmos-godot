extends RefCounted
class_name AbilityRuntimeBase

const ModifierScript = preload("res://scripts/core/base/modifier.gd")

var definition = null
var owner
var source_enabled: bool = true

func setup(p_definition, p_owner) -> void:
	definition = p_definition
	owner = p_owner

func is_active(context) -> bool:
	if not source_enabled or definition == null:
		return false
	if context != null and definition.trigger_ids.size() > 0 and not definition.trigger_ids.has(context.trigger_id):
		return false
	if owner != null and definition.active_states.size() > 0 and owner.has_method("get_state_id"):
		return definition.active_states.has(owner.get_state_id())
	return true

func collect_modifiers(context) -> Array:
	if not is_active(context):
		return []
	var result: Array = []
	for config in definition.modifier_configs:
		var modifier = ModifierScript.new(
			String(config.get("stat_key", "")),
			String(config.get("mode", ModifierScript.MODE_FLAT)),
			float(config.get("value", 0.0)),
			definition.ability_id
		)
		result.append(modifier)
	return result

