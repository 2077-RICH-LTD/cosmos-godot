extends "res://scripts/core/base/combat_entity_def_base.gd"
class_name ShipDef

const ShipEntityScript = preload("res://scripts/domain/ship/ship_entity.gd")

@export var crew_capacity: int = 3
@export var cargo_capacity: int = 100
@export var gather_range: int = 1
@export var attack_range: int = 1

func _get_default_entity_script() -> Script:
	return ShipEntityScript

