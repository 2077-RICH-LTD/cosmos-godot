extends GridGeneratorBase
class_name TileController

@export var default_resource_amount: int = 1
@export var randomize_resource_amount: bool = true
@export var resource_amount_min: int = 1
@export var resource_amount_max: int = 10

func _create_item(row: int, col: int) -> Node2D:
	if item_scene == null:
		push_error("TileController: item_scene is not set.")
		return null
	var tile: Tile = item_scene.instantiate() as Tile
	if tile == null:
		push_error("TileController: item_scene does not contain a Tile node.")
		return null
	var resource_amount: int = randi_range(resource_amount_min, resource_amount_max) if randomize_resource_amount else default_resource_amount
	var tile_data: GridTileData = GridTileData.new({
		"x": col,
		"y": row,
		"width": item_width,
		"height": item_height,
		"resource_amount": resource_amount,
	})
	tile.initialize(tile_data)
	return tile
