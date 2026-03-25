extends StrategyBase
class_name MergeStrategy

# merge_rules: { resource_type: { neighbor_type: { radius: int, effect: Callable } } }
var merge_rules: Dictionary = {}

func set_rule(resource_type: int, neighbor_type: int, radius: int, effect: Callable) -> void:
	if not merge_rules.has(resource_type):
		merge_rules[resource_type] = {}
	merge_rules[resource_type][neighbor_type] = {"radius": radius, "effect": effect}

func apply_data(data: ResourceData, context: Dictionary, manager) -> bool:
	if not enabled:
		return false
		
	var rtype = data.type
	if not merge_rules.has(rtype):
		return false
		
	var applied = false
	for neighbor_type in merge_rules[rtype].keys():
		var rule = merge_rules[rtype][neighbor_type]
		var neighbors = manager.get_neighbors_of_type(data.i, data.j, neighbor_type, rule["radius"])
		if neighbors.size() > 0:
			rule["effect"].call(data, neighbors, context, manager)
			applied = true
			
	return applied
