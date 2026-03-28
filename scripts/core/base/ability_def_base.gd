extends Resource
class_name AbilityDefBase

const AbilityRuntimeBaseScript = preload("res://scripts/core/base/ability_runtime_base.gd")

@export var ability_id: String = ""
@export var display_name: String = ""
@export var trigger_ids: PackedStringArray = PackedStringArray()
@export var active_states: PackedStringArray = PackedStringArray(["active"])
@export var priority: int = 0
@export var modifier_configs: Array[Dictionary] = []

func build_runtime(owner):
	var runtime = AbilityRuntimeBaseScript.new()
	runtime.setup(self, owner)
	return runtime

