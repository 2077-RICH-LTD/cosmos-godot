extends RefCounted
class_name AbilitySystem

func collect_entity_modifiers(entity, trigger_id: String, target = null, payload := {}) -> Array:
	if entity == null:
		return []
	return entity.collect_modifiers(trigger_id, target, payload)

