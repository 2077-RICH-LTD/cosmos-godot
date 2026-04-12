extends RefCounted
class_name TileType

enum Value {
	GRASS,
	WATER,
	MOUNTAIN
}

static func to_texture_path(tile_type: int) -> String:
	match tile_type:
		Value.GRASS:
			return "res://assets/core/tile/grass.png"
		Value.WATER:
			return "res://assets/core/tile/water.png"
		Value.MOUNTAIN:
			return "res://assets/core/tile/mountain.png"
		_:
			return ""
