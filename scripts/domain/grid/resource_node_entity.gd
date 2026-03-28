extends "res://scripts/domain/grid/grid_feature_entity.gd"
class_name ResourceNodeEntity

var resource_type: String = "resource"
var current_amount: float = 0.0

func setup_from_resource_def(p_definition, p_entity_id := "") -> void:
	entity_type = "resource_node"
	setup_from_def(p_definition, p_entity_id)
	resource_type = p_definition.resource_type
	current_amount = p_definition.base_amount

