extends StrategyBase
class_name TransformStrategy

# transform_rules: { from_type: { to: int, ratio: float } }
var transform_rules: Dictionary = {}

func set_rule(from_type: int, to_type: int, ratio: float = 1.0) -> void:
	transform_rules[from_type] = {"to": to_type, "ratio": ratio}

func apply_data(data: ResourceData, context: Dictionary, manager) -> bool:
	if not enabled:
		return false
		
	var rtype = data.type
	if not transform_rules.has(rtype):
		return false
		
	if data.amount <= 0.0:
		return false
		
	var rule = transform_rules[rtype]
	var amount = data.amount
	var produced = amount * rule["ratio"]
	data.amount = 0.0
	
	if not context.has("transformed"):
		context["transformed"] = []
	context["transformed"].append({"from": rtype, "to": rule["to"], "amount": produced, "pos": [data.i, data.j]})
	
	return true
