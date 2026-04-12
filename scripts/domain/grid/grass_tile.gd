extends Tile
class_name GrassTile

func initialize(tile_data: GridTileData) -> void:
	tile_data.tile_type = TileType.Value.GRASS
	super.initialize(tile_data)
