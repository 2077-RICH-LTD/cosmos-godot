extends "res://scripts/core/base/game_entity_base.gd"
class_name CombatEntityBase

var current_health: float = 0.0
var current_shield: float = 0.0

func setup_from_combat_def(p_definition, p_entity_id := "") -> void:
	setup_from_def(p_definition, p_entity_id)

func _on_definition_applied(_definition) -> void:
	var max_health: float = stat_block.get_value("max_health", 100.0)
	var max_shield: float = stat_block.get_value("shield", 0.0)
	if current_health <= 0.0 and current_shield <= 0.0:
		current_health = max_health
		current_shield = max_shield
		return
	current_health = min(max(current_health, 0.0), max_health)
	current_shield = min(max(current_shield, 0.0), max_shield)

func is_alive() -> bool:
	return current_health > 0.0

func receive_damage(amount: float) -> float:
	var incoming: float = max(amount - stat_block.get_value("defense", 0.0), 0.0)
	var shield_absorb: float = min(current_shield, incoming)
	current_shield -= shield_absorb
	incoming -= shield_absorb
	current_health = max(current_health - incoming, 0.0)
	return incoming

