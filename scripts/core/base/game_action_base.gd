extends RefCounted
class_name GameActionBase

const EffectContextScript = preload("res://scripts/core/base/effect_context.gd")

var action_id: String = ""
var actor
var target
var payload: Dictionary = {}

func _init(p_action_id := "", p_actor = null, p_target = null, p_payload := {}) -> void:
	action_id = p_action_id
	actor = p_actor
	target = p_target
	payload = p_payload.duplicate(true)

func validate() -> bool:
	return actor != null

func build_context():
	return EffectContextScript.new(action_id, actor, target, payload)

func execute() -> Dictionary:
	if not validate():
		return {"success": false, "reason": "validation_failed"}
	return resolve(build_context())

func resolve(_context) -> Dictionary:
	return {"success": true}

