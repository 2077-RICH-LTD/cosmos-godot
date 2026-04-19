extends RefCounted
class_name GridTileData

var x: int = 0
var y: int = 0
var width: int = 64
var height: int = 64
var tile_type: TileType.Value = TileType.Value.GRASS
var resource_amount: int = 0

func _init(params: Dictionary = {}) -> void:
	x = int(params.get("x", 0))
	y = int(params.get("y", 0))
	width = int(params.get("width", 64))
	height = int(params.get("height", 64))
	tile_type = params.get("tile_type", TileType.Value.GRASS) as TileType.Value
	resource_amount = int(params.get("resource_amount", 0))
