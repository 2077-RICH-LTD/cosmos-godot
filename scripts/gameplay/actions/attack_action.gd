extends "res://scripts/core/base/game_action_base.gd"
class_name AttackAction

const CombatEntityBaseScript = preload("res://scripts/core/base/combat_entity_base.gd")
const ModifierScript = preload("res://scripts/core/base/modifier.gd")

func validate() -> bool:
	return actor != null and actor is CombatEntityBaseScript and _resolve_target() != null

func _resolve_target():
	if target != null and target is CombatEntityBaseScript:
		return target

	if payload == null:
		return null

	var map = payload.get("map", null)
	if map == null or not map.has_method("get_cell"):
		return null

	if not payload.has("target_x") or not payload.has("target_y"):
		return null

	var target_x: int = int(payload.get("target_x", -1))
	var target_y: int = int(payload.get("target_y", -1))
	var cell = map.get_cell(target_x, target_y)
	if cell == null or cell.feature == null:
		return null

	if cell.feature is CombatEntityBaseScript:
		return cell.feature

	if cell.feature.has_method("get_combat_target"):
		var combat_target = cell.feature.get_combat_target()
		if combat_target != null and combat_target is CombatEntityBaseScript:
			return combat_target

	return null

func resolve(context) -> Dictionary:
	var defender = _resolve_target()
	if defender == null:
		return {"success": false, "reason": "invalid_attack_target"}

	var target_x: int = int(payload.get("target_x", -1))
	var target_y: int = int(payload.get("target_y", -1))

	var damage: float = actor.stat_block.get_value("attack", 0.0)
	for modifier in actor.collect_modifiers("before_attack", defender, payload):
		if modifier.stat_key == "attack":
			if modifier.mode == ModifierScript.MODE_PERCENT:
				damage *= 1.0 + modifier.value
			else:
				damage += modifier.value
	var dealt: float = defender.receive_damage(damage)
	return {
		"success": true,
		"damage": dealt,
		"target_alive": defender.is_alive(),
		"target_x": target_x,
		"target_y": target_y,
		"context": context,
	}
