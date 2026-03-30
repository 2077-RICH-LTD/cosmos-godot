extends "res://scripts/core/base/combat_entity_base.gd"
class_name MonsterEntity

func setup_from_monster_def(p_definition, p_entity_id := "") -> void:
	entity_type = "monster"
	setup_from_combat_def(p_definition, p_entity_id)

func _on_definition_applied(p_definition) -> void:
	super._on_definition_applied(p_definition)
	entity_type = "monster"

