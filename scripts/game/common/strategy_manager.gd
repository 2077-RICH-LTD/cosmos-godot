extends RefCounted
class_name StrategyManager

var strategies: Array = []

# Registry for strategy types
var strategy_types: Dictionary = {
	"collect": CollectStrategy,
	"merge": MergeStrategy,
	"transform": TransformStrategy,
}

func add_strategy(s: StrategyBase) -> void:
	strategies.append(s)

func remove_strategy_by_id(sid: String) -> void:
	strategies = strategies.filter(func(x): return x.id != sid)

# Load strategies from StrategyConfigResource
func load_from_config(config_resource: StrategyConfigResource) -> bool:
	if not config_resource:
		push_error("StrategyConfigResource is null")
		return false
	
	var configs = config_resource.get_strategy_configs()
	for config in configs:
		var strategy = _create_strategy(config)
		if strategy:
			add_strategy(strategy)
	
	return true

# Clear all strategies
func clear_strategies() -> void:
	strategies.clear()

# Get strategy by ID
func get_strategy_by_id(id: String) -> StrategyBase:
	for strategy in strategies:
		if strategy.id == id:
			return strategy
	return null

# Get all strategies
func get_all_strategies() -> Array:
	return strategies.duplicate()

# Get enabled strategies count
func get_enabled_count() -> int:
	return strategies.filter(func(s): return s.enabled).size()

# Get total strategies count
func get_total_count() -> int:
	return strategies.size()

# Execute all strategies on resource data
func apply_all_data(data: ResourceData, context: Dictionary, manager) -> void:
	var enabled_list = strategies.filter(func(s): return s.enabled)
	enabled_list.sort_custom(self._sort_by_priority)
	
	var executed = {}
	var remaining = enabled_list.duplicate()
	var progress = true
	while progress and remaining.size() > 0:
		progress = false
		for i in range(remaining.size() - 1, -1, -1):
			var s = remaining[i]
			var deps_ok = true
			for dep in s.dependencies:
				if not executed.has(dep):
					deps_ok = false
					break
			if deps_ok:
				var res = s.apply_data(data, context, manager)
				executed[s.id] = res
				remaining.remove_at(i)
				progress = true
	return

# Create strategy instance from configuration
func _create_strategy(config: Dictionary) -> StrategyBase:
	if not config.has("type"):
		push_error("Strategy config missing 'type' field")
		return null
	
	var strategy_type = config["type"]
	if not strategy_types.has(strategy_type):
		push_error("Unknown strategy type: %s" % strategy_type)
		return null
	
	var strategy_class = strategy_types[strategy_type]
	var id = config.get("id", strategy_type + "_" + str(randi()))
	var priority = config.get("priority", 0)
	
	var strategy: StrategyBase = strategy_class.new(id, priority)
	strategy.enabled = config.get("enabled", true)
	strategy.dependencies = config.get("dependencies", [])
	
	_apply_parameters(strategy, strategy_type, config.get("parameters", {}))
	
	return strategy

# Apply parameters based on strategy type
func _apply_parameters(strategy: StrategyBase, strategy_type: String, params: Dictionary) -> void:
	match strategy_type:
		"collect":
			_apply_collect_parameters(strategy as CollectStrategy, params)
		"merge":
			_apply_merge_parameters(strategy as MergeStrategy, params)
		"transform":
			_apply_transform_parameters(strategy as TransformStrategy, params)

func _apply_collect_parameters(strategy: CollectStrategy, params: Dictionary) -> void:
	var rules = params.get("rules", [])
	for rule in rules:
		var resource_type = rule.get("type", ResourceType.Type.NONE)
		var allowed = rule.get("allowed", true)
		var multiplier = rule.get("multiplier", 1.0)
		var consume = rule.get("consume", true)
		strategy.set_rule(resource_type, allowed, multiplier, consume)

func _apply_merge_parameters(strategy: MergeStrategy, params: Dictionary) -> void:
	var rules = params.get("rules", [])
	for rule in rules:
		var from_type = rule.get("from_type", ResourceType.Type.NONE)
		var neighbor_type = rule.get("neighbor_type", ResourceType.Type.NONE)
		var radius = rule.get("radius", 1)
		var effect_name = rule.get("effect_name", "default")
		var effect = _get_effect_callback(effect_name)
		
		if effect:
			strategy.set_rule(from_type, neighbor_type, radius, effect)

func _apply_transform_parameters(strategy: TransformStrategy, params: Dictionary) -> void:
	var rules = params.get("rules", [])
	for rule in rules:
		var from_type = rule.get("from_type", ResourceType.Type.NONE)
		var to_type = rule.get("to_type", ResourceType.Type.NONE)
		var ratio = rule.get("ratio", 1.0)
		strategy.set_rule(from_type, to_type, ratio)

func _get_effect_callback(effect_name: String) -> Callable:
	match effect_name:
		"default":
			return func(data, neighbors, context, manager): pass
		_:
			return func(data, neighbors, context, manager): pass

func _sort_by_priority(a, b):
	return b.priority - a.priority
