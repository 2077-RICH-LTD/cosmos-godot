extends "res://scripts/core/base/game_entity_base.gd"
class_name GridFeatureEntity

var cell = null

func _on_definition_applied(p_definition) -> void:
	super._on_definition_applied(p_definition)
	entity_type = String(p_definition.get("feature_kind", "feature"))

func bind_to_cell(p_cell) -> void:
	cell = p_cell

