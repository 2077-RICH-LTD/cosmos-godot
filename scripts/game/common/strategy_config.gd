extends Resource
class_name StrategyConfig

# Individual strategy configuration with fixed, user-friendly properties
# Designers can now see and edit these directly without guessing dictionary keys

@export var type: String = "collect"
@export var id: String = ""
@export var priority: int = 0
@export var enabled: bool = true
@export var dependencies: Array[String] = []
@export var parameters: Dictionary = {}

func _init() -> void:
	pass

# Convert to dictionary format for StrategyFactory
func to_dictionary() -> Dictionary:
	return {
		"type": type,
		"id": id,
		"priority": priority,
		"enabled": enabled,
		"dependencies": dependencies,
		"parameters": parameters
	}

# Convert from dictionary format
func from_dictionary(data: Dictionary) -> void:
	type = data.get("type", "collect")
	id = data.get("id", "")
	priority = data.get("priority", 0)
	enabled = data.get("enabled", true)
	dependencies = data.get("dependencies", [])
	parameters = data.get("parameters", {})
