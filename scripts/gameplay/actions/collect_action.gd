extends "res://scripts/core/base/game_action_base.gd"
class_name CollectAction

const ResourceNodeEntityScript = preload("res://scripts/domain/grid/resource_node_entity.gd")
const ModifierScript = preload("res://scripts/core/base/modifier.gd")

func validate() -> bool:
	return actor != null and actor.has_method("add_resource") and _resolve_node() != null

func _resolve_node():
	if target != null and target is ResourceNodeEntityScript:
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
	if cell == null:
		return null
	if cell.feature != null and cell.feature is ResourceNodeEntityScript:
		return cell.feature
	return null

func resolve(context) -> Dictionary:
	var node = _resolve_node()
	if node == null:
		return {"success": false, "reason": "invalid_collect_target"}

	if node.current_amount <= 0.0:
		return {"success": false, "reason": "empty_node"}

	var target_x: int = int(payload.get("target_x", -1))
	var target_y: int = int(payload.get("target_y", -1))
	var node_cell = node.get("cell")
	if node_cell != null:
		target_x = int(node_cell.x)
		target_y = int(node_cell.y)

	var amount: float = node.current_amount
	for modifier in actor.collect_modifiers("before_collect", node, payload):
		if modifier.stat_key == "collect_amount":
			if modifier.mode == ModifierScript.MODE_PERCENT:
				amount *= 1.0 + modifier.value
			else:
				amount += modifier.value
	amount = max(amount, 0.0)
	actor.add_resource(node.resource_type, amount)
	node.current_amount = 0.0
	return {
		"success": true,
		"resource_type": node.resource_type,
		"amount": amount,
		"target_x": target_x,
		"target_y": target_y,
		"context": context,
	}

