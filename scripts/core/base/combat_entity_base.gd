extends "res://scripts/core/base/game_entity_base.gd"
class_name CombatEntityBase

var current_health: float = 0.0
var current_shield: float = 0.0

func setup_from_combat_def(p_definition, p_entity_id := "") -> void:
	p_definition.setup_default_combat_stats()
	setup_from_def(p_definition, p_entity_id)
	current_health = stat_block.get_value("max_health", p_definition.max_health)
	current_shield = stat_block.get_value("shield", p_definition.shield)

func is_alive() -> bool:
	return current_health > 0.0

func receive_damage(amount: float) -> float:
	var incoming: float = max(amount - stat_block.get_value("defense", 0.0), 0.0)
	var shield_absorb: float = min(current_shield, incoming)
	current_shield -= shield_absorb
	incoming -= shield_absorb
	current_health = max(current_health - incoming, 0.0)
	return incoming

