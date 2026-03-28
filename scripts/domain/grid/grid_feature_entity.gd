extends "res://scripts/core/base/game_entity_base.gd"
class_name GridFeatureEntity

var cell = null

func bind_to_cell(p_cell) -> void:
	cell = p_cell

