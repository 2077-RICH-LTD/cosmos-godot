extends RefCounted
class_name TileType

enum Value {
	GRASS,
	WATER,
	MOUNTAIN
}

static func to_texture_path(tile_type: Value) -> String:
	match tile_type:
		Value.GRASS:
			return "res://assets/core/tile/grass.png"
		Value.WATER:
			return "res://assets/core/tile/water.png"
		Value.MOUNTAIN:
			return "res://assets/core/tile/mountain.png"
		_:
			return ""

# Returns a random TileType value.
static func random_value() -> Value:
	var values: Array = Value.values()
	return values[randi() % values.size()] as Value
