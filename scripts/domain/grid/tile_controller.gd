extends NxMGeneratorBase
class_name TileController

@export var tile_width: int = 64
@export var tile_height: int = 64
@export var tile_offset: Vector2 = Vector2.ZERO
@export var default_tile_type: int = TileType.Value.GRASS
@export var randomize_tile_type: bool = true
@export var default_resource_amount: int = 0
@export var randomize_resource_amount: bool = true
@export var resource_amount_min: int = 0
@export var resource_amount_max: int = 10

# Preferred entry point for repeated grid updates.
func regenerate_tiles(reference_node: Node2D = null) -> void:
	regenerate_items(reference_node)

# One-shot generation; if tiles already exist, base class will skip and warn.
func generate_tiles(reference_node: Node2D = null) -> void:
	generate_items(reference_node)

func clear_tiles() -> void:
	clear_items()

func set_tile_offset(new_offset: Vector2, rebuild: bool = true) -> void:
	tile_offset = new_offset
	if rebuild:
		regenerate_tiles()

func regenerate_tiles_from_node(reference_node: Node2D) -> void:
	regenerate_tiles(reference_node)

# Typed accessor for callers that work with Tile-specific APIs.
func get_tiles() -> Array[Tile]:
	var result: Array[Tile] = []
	for item in get_items():
		var tile: Tile = item as Tile
		if tile != null:
			result.append(tile)
	return result

func _create_item(row: int, col: int) -> Node2D:
	var tile_type: int = TileType.random_value() if randomize_tile_type else default_tile_type
	var resource_amount: int = randi_range(resource_amount_min, resource_amount_max) if randomize_resource_amount else default_resource_amount
	var tile_data: GridTileData = GridTileData.new({
		"x": col,
		"y": row,
		"width": tile_width,
		"height": tile_height,
		"tile_type": tile_type,
		"resource_amount": resource_amount,
	})
	var tile: Tile = Tile.new()
	tile.initialize(tile_data)
	return tile

func _get_cell_size() -> Vector2:
	return Vector2(float(tile_width), float(tile_height))

func _get_item_offset() -> Vector2:
	return tile_offset

func _convert_center_to_item_position(item_center_position: Vector2, item_size: Vector2) -> Vector2:
	return item_center_position - item_size * 0.5

func _get_item_center_world(item: Node2D) -> Vector2:
	return item.to_global(Vector2(float(tile_width), float(tile_height)) * 0.5)

func _get_debug_label_world_offset(_item: Node2D) -> Vector2:
	return Vector2(0.0, -float(tile_height) * 0.35)
