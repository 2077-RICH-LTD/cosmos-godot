extends "res://scripts/core/base/combat_entity_def_base.gd"
class_name MonsterUnitDef

const MonsterEntityScript = preload("res://scripts/domain/combat/monster_entity.gd")

@export var bounty_value: int = 0
@export var is_boss: bool = false

func _get_default_entity_script() -> Script:
	return MonsterEntityScript

