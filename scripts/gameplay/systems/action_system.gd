extends RefCounted
class_name ActionSystem

const CollectActionScript = preload("res://scripts/gameplay/actions/collect_action.gd")
const AttackActionScript = preload("res://scripts/gameplay/actions/attack_action.gd")

func execute_action(action) -> Dictionary:
	if action == null:
		return {"success": false, "reason": "missing_action"}
	return action.execute()

func execute_collect_at(actor, map, target_x: int, target_y: int, extra_payload := {}) -> Dictionary:
	var payload: Dictionary = extra_payload.duplicate(true)
	payload["map"] = map
	payload["target_x"] = target_x
	payload["target_y"] = target_y
	var action = CollectActionScript.new("collect_at", actor, null, payload)
	return execute_action(action)

func execute_attack_at(actor, map, target_x: int, target_y: int, extra_payload := {}) -> Dictionary:
	var payload: Dictionary = extra_payload.duplicate(true)
	payload["map"] = map
	payload["target_x"] = target_x
	payload["target_y"] = target_y
	var action = AttackActionScript.new("attack_at", actor, null, payload)
	return execute_action(action)