extends "res://scripts/core/base/entity_def_base.gd"
class_name GridFeatureDefBase

const GridFeatureEntityScript = preload("res://scripts/domain/grid/grid_feature_entity.gd")

@export var feature_kind: String = "feature"
@export var blocks_movement: bool = false

func _get_default_entity_script() -> Script:
	return GridFeatureEntityScript

