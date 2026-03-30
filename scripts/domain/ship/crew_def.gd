extends "res://scripts/core/base/entity_def_base.gd"
class_name CrewDef

const CrewEntityScript = preload("res://scripts/domain/ship/crew_entity.gd")

@export var role: String = "generalist"
@export var rest_keeps_passive_effects: bool = false
@export var onboard_tags: PackedStringArray = PackedStringArray()

func _get_default_entity_script() -> Script:
	return CrewEntityScript

