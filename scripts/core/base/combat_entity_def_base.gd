extends "res://scripts/core/base/entity_def_base.gd"
class_name CombatEntityDefBase

@export var max_health: float = 100.0
@export var attack: float = 10.0
@export var defense: float = 0.0
@export var shield: float = 0.0

func prepare_runtime_data() -> void:
	setup_default_combat_stats()

func setup_default_combat_stats() -> void:
	base_stats["max_health"] = max_health
	base_stats["attack"] = attack
	base_stats["defense"] = defense
	base_stats["shield"] = shield

