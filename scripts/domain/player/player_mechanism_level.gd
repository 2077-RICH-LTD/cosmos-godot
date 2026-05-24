extends Node2D
class_name PlayerMechanismLevel

@export var tile_map_layer_path: NodePath = NodePath("GroundTileLayer")
@export var player_path: NodePath = NodePath("Player")
@export var target_screen_width: float = 1920.0
@export var map_rows: int = 13
@export var map_cols: int = 13
@export var tile_size: Vector2i = Vector2i(160, 80)
@export var tile_texture: Texture2D = preload("res://assets/raw/icon.svg")

func _ready() -> void:
	var tile_map_layer: TileMapLayer = get_node_or_null(tile_map_layer_path) as TileMapLayer
	var player: Player = get_node_or_null(player_path) as Player
	if tile_map_layer == null:
		push_error("PlayerMechanismLevel: TileMapLayer node is missing.")
		return
	if player == null:
		push_error("PlayerMechanismLevel: Player node is missing.")
		return
	
	# level is designed in level editor
	# _setup_tile_map_layer(tile_map_layer)
	player.global_position = _get_map_center_global_position(tile_map_layer)
	_configure_player_camera(player)

func _setup_tile_map_layer(tile_map_layer: TileMapLayer) -> void:
	if tile_texture == null:
		push_error("PlayerMechanismLevel: tile_texture is missing.")
		return

	var tile_set: TileSet = TileSet.new()
	tile_set.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tile_set.tile_size = tile_size

	var atlas_source: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas_source.texture = tile_texture
	var texture_size: Vector2i = Vector2i(
		maxi(int(round(tile_texture.get_size().x)), 1),
		maxi(int(round(tile_texture.get_size().y)), 1)
	)
	atlas_source.texture_region_size = texture_size
	atlas_source.create_tile(Vector2i.ZERO)
	tile_set.add_source(atlas_source, 0)

	tile_map_layer.tile_set = tile_set
	tile_map_layer.clear()

	var half_rows: int = map_rows / 2
	var half_cols: int = map_cols / 2
	for row in range(map_rows):
		for col in range(map_cols):
			var cell_coords: Vector2i = Vector2i(col - half_cols, row - half_rows)
			tile_map_layer.set_cell(cell_coords, 0, Vector2i.ZERO, 0)

func _get_map_center_global_position(tile_map_layer: TileMapLayer) -> Vector2:
	var local_center: Vector2 = tile_map_layer.map_to_local(Vector2i.ZERO)
	return tile_map_layer.to_global(local_center)

func _configure_player_camera(player: Player) -> void:
	var camera: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		push_error("PlayerMechanismLevel: Player Camera2D is missing.")
		return

	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0.0:
		return

	var zoom_factor: float = max(target_screen_width, 1.0) / viewport_size.x
	camera.zoom = Vector2(zoom_factor, zoom_factor)
