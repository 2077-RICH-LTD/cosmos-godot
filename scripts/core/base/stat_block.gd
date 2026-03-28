extends RefCounted
class_name StatBlock

var base_values: Dictionary = {}
var flat_bonuses: Dictionary = {}
var percent_bonuses: Dictionary = {}

func load_from_dictionary(values: Dictionary) -> void:
	base_values = values.duplicate(true)
	flat_bonuses.clear()
	percent_bonuses.clear()

func set_base(stat_key: String, value: float) -> void:
	base_values[stat_key] = value

func add_flat(stat_key: String, value: float) -> void:
	flat_bonuses[stat_key] = float(flat_bonuses.get(stat_key, 0.0)) + value

func add_percent(stat_key: String, value: float) -> void:
	percent_bonuses[stat_key] = float(percent_bonuses.get(stat_key, 0.0)) + value

func get_value(stat_key: String, default_value := 0.0) -> float:
	var base_value := float(base_values.get(stat_key, default_value))
	var flat_value := float(flat_bonuses.get(stat_key, 0.0))
	var percent_value := float(percent_bonuses.get(stat_key, 0.0))
	return (base_value + flat_value) * (1.0 + percent_value)

func snapshot() -> Dictionary:
	var result := {}
	for stat_key in base_values.keys():
		result[stat_key] = get_value(String(stat_key))
	return result

