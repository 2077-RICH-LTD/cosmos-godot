extends "res://scripts/domain/grid/grid_feature_entity.gd"
class_name ResourceNodeEntity

var resource_type: String = "resource"
var current_amount: float = 0.0

func setup_from_resource_def(p_definition, p_entity_id := "") -> void:
	entity_type = "resource_node"
	setup_from_def(p_definition, p_entity_id)

func _on_definition_applied(p_definition) -> void:
	super._on_definition_applied(p_definition)
	entity_type = "resource_node"
	if p_definition == null:
		return
	resource_type = String(p_definition.get("resource_type", resource_type))
	var base_amount: float = float(p_definition.get("base_amount", current_amount))
	if current_amount <= 0.0:
		current_amount = base_amount
	else:
		current_amount = min(current_amount, base_amount)

