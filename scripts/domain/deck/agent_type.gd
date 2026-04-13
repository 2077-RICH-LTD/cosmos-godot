extends RefCounted
class_name AgentType

enum Value {
	WARRIOR,
	MAGE,
	ARCHER,
}

# Returns the display label string for the given agent type.
static func get_label(type: Value) -> String:
	match type:
		Value.WARRIOR:
			return "Warrior"
		Value.MAGE:
			return "Mage"
		Value.ARCHER:
			return "Archer"
		_:
			return "Unknown"

# Returns the stat ranges for the given agent type.
# Each entry: { "hp_min", "hp_max", "atk_min", "atk_max" }
static func get_stat_range(type: Value) -> Dictionary:
	match type:
		Value.WARRIOR:
			return { "hp_min": 80, "hp_max": 120, "atk_min": 10, "atk_max": 20 }
		Value.MAGE:
			return { "hp_min": 50, "hp_max": 80,  "atk_min": 20, "atk_max": 35 }
		Value.ARCHER:
			return { "hp_min": 60, "hp_max": 100, "atk_min": 15, "atk_max": 25 }
		_:
			return { "hp_min": 50, "hp_max": 50,  "atk_min": 10, "atk_max": 10 }

# Returns a random AgentType value.
static func random_value() -> Value:
	var values: Array = Value.values()
	return values[randi() % values.size()] as Value
