extends RefCounted
class_name AbilityController

var owner
var runtimes: Array = []

func _init(p_owner = null) -> void:
	owner = p_owner

func set_owner(p_owner) -> void:
	owner = p_owner

func clear() -> void:
	runtimes.clear()

func build_from_defs(defs: Array) -> void:
	clear()
	for ability_def in defs:
		if ability_def == null:
			continue
		add_runtime(ability_def.build_runtime(owner))

func add_runtime(runtime) -> void:
	if runtime == null:
		return
	runtimes.append(runtime)
	runtimes.sort_custom(_sort_by_priority)

func collect_modifiers(context) -> Array:
	var result: Array = []
	for runtime in runtimes:
		result.append_array(runtime.collect_modifiers(context))
	return result

func _sort_by_priority(a, b) -> bool:
	var a_priority: int = 0 if a.definition == null else a.definition.priority
	var b_priority: int = 0 if b.definition == null else b.definition.priority
	return a_priority > b_priority

