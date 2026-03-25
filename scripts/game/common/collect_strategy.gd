# CollectStrategy.gd
extends StrategyBase
class_name CollectStrategy

# collect_rules: { resource_type: { allowed: bool, multiplier: float, consume: bool } }
var collect_rules: Dictionary = {}

func set_rule(resource_type: int, allowed: bool, multiplier: float = 1.0, consume: bool = true) -> void:
	collect_rules[resource_type] = {"allowed": allowed, "multiplier": multiplier, "consume": consume}

func apply_data(data: ResourceData, context: Dictionary, manager) -> bool:
	if not enabled:
		return false
		
	var rtype = data.type
	if not collect_rules.has(rtype):
		return false
		
	var rule = collect_rules[rtype]
	if not rule["allowed"]:
		return false
		
	if data.amount <= 0.0:
		return false
		
	var base_amount = data.amount
	var collected = base_amount * rule["multiplier"]
	
	if rule["consume"]:
		data.amount = max(0.0, data.amount - base_amount)
		
	if not context.has("collected"):
		context["collected"] = {}
		
	context["collected"][rtype] = context["collected"].get(rtype, 0.0) + collected
	
	return true
