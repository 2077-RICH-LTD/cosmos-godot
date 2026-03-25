extends RefCounted
class_name StrategyBase

var id: String = ""
var priority: int = 0
var enabled: bool = true
var dependencies: Array = []

func _init(_id: String = "", _priority: int = 0) -> void:
	id = _id
	priority = _priority

# 返回 true 表示策略已执行或生效
func apply_data(data: ResourceData, context: Dictionary, manager) -> bool:
	return false
