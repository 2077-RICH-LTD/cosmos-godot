extends GridGeneratorBase
class_name TileController

@export var tile_entries: Array[WeightedTileScene] = []
@export var default_tile_type: TileType.Value = TileType.Value.GRASS
@export var randomize_tile_type: bool = true
@export var default_resource_amount: int = 1
@export var randomize_resource_amount: bool = true
@export var resource_amount_min: int = 1
@export var resource_amount_max: int = 10

# Typed accessor for callers that work with Tile-specific APIs.
func get_tiles() -> Array[Tile]:
	var result: Array[Tile] = []
	for item in get_items():
		var tile: Tile = item as Tile
		if tile != null:
			result.append(tile)
	return result

func get_tile_at_global_position(global_position: Vector2) -> Tile:
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = global_position
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var results: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(query)
	for result in results:
		var tile: Tile = result.get("collider") as Tile
		if tile != null:
			return tile
	return null

func _create_item(row: int, col: int) -> Node2D:
	var scene: PackedScene = _pick_tile_scene()
	if scene == null:
		push_error("TileController: no valid tile scene available.")
		return null
	var tile: Tile = scene.instantiate() as Tile
	if tile == null:
		push_error("TileController: tile scene does not contain a Tile node.")
		return null
	var tile_type: TileType.Value = TileType.random_value() if randomize_tile_type else default_tile_type
	var resource_amount: int = randi_range(resource_amount_min, resource_amount_max) if randomize_resource_amount else default_resource_amount
	var tile_data: GridTileData = GridTileData.new({
		"x": col,
		"y": row,
		"width": item_width,
		"height": item_height,
		"tile_type": tile_type,
		"resource_amount": resource_amount,
	})
	tile.initialize(tile_data)
	return tile

# Picks a tile scene using weighted random selection from tile_entries.
# Falls back to item_scene when tile_entries is empty.
func _pick_tile_scene() -> PackedScene:
	if tile_entries.is_empty():
		return item_scene
	var total_weight: float = 0.0
	for entry in tile_entries:
		if entry != null:
			total_weight += maxf(0.0, entry.weight)
	if total_weight <= 0.0:
		return item_scene
	var roll: float = randf() * total_weight
	var cumulative: float = 0.0
	for entry in tile_entries:
		if entry == null or entry.scene == null:
			continue
		cumulative += maxf(0.0, entry.weight)
		if roll <= cumulative:
			return entry.scene
	return item_scene
