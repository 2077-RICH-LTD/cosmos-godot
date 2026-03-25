extends Resource
class_name StrategyConfigResource

# Array of strategy configurations with fixed, user-friendly properties
# Designers can see type, priority, enabled, etc. directly in the Inspector
@export var strategies: Array[StrategyConfig] = []

func _init(p_configs: Array = []) -> void:
	if p_configs.size() > 0:
		strategies = p_configs

func add_config(config: StrategyConfig) -> void:
	if config:
		strategies.append(config)

func get_strategy_configs() -> Array:
	# Convert StrategyConfig objects to dictionaries for StrategyFactory
	var result = []
	for config in strategies:
		if config:
			result.append(config.to_dictionary())
	return result

func get_config_by_id(id: String) -> StrategyConfig:
	for config in strategies:
		if config and config.id == id:
			return config
	return null

func remove_config_by_id(id: String) -> void:
	strategies = strategies.filter(func(c): return c and c.id != id)

func get_all_configs() -> Array[StrategyConfig]:
	return strategies
