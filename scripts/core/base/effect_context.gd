extends RefCounted
class_name EffectContext

var trigger_id: String = ""
var actor
var target
var source_cell
var payload: Dictionary = {}

func _init(p_trigger_id := "", p_actor = null, p_target = null, p_payload := {}) -> void:
	trigger_id = p_trigger_id
	actor = p_actor
	target = p_target
	payload = p_payload.duplicate(true)

