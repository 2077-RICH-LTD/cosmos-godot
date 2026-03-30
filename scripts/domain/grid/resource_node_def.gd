extends "res://scripts/domain/grid/grid_feature_def_base.gd"
class_name ResourceNodeDef

const ResourceNodeEntityScript = preload("res://scripts/domain/grid/resource_node_entity.gd")

@export var resource_type: String = "resource"
@export var base_amount: float = 10.0

func _get_default_entity_script() -> Script:
	return ResourceNodeEntityScript

