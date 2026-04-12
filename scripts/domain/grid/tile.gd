extends Node2D
class_name Tile

const RESOURCE_LABEL_OFFSET_Y: float = 24.0

@export var default_font_size: int = 16

var x: int = 0
var y: int = 0
var width: int = 64
var height: int = 64
var tile_type: int = TileType.Value.GRASS
var resource_amount: int = 0

var _sprite: Sprite2D
var _fallback_rect: ColorRect
var _resource_label: Label

func _ready() -> void:
	_setup_nodes()
	render_tile()

func initialize(tile_data: GridTileData) -> void:
	x = tile_data.x
	y = tile_data.y
	width = tile_data.width
	height = tile_data.height
	tile_type = tile_data.tile_type
	resource_amount = tile_data.resource_amount
	position = Vector2(float(x * width), float(y * height))
	if is_node_ready():
		render_tile()

func initialize_from_dict(params: Dictionary) -> void:
	initialize(GridTileData.new(params))

func render_tile() -> void:
	_apply_tile_visual()
	_resource_label.text = str(resource_amount)
	_resource_label.position = Vector2(0.0, float(height) - RESOURCE_LABEL_OFFSET_Y)

func update_resource_amount(new_amount: int) -> void:
	resource_amount = new_amount
	if is_node_ready():
		_resource_label.text = str(resource_amount)

func _setup_nodes() -> void:
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.centered = false
		add_child(_sprite)
	if _fallback_rect == null:
		_fallback_rect = ColorRect.new()
		_fallback_rect.visible = false
		add_child(_fallback_rect)
	if _resource_label == null:
		_resource_label = Label.new()
		_resource_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_resource_label.size = Vector2(float(width), 24.0)
		_resource_label.add_theme_font_size_override("font_size", default_font_size)
		add_child(_resource_label)

func _apply_tile_visual() -> void:
	var texture_path: String = TileType.to_texture_path(tile_type)
	if texture_path != "" and ResourceLoader.exists(texture_path):
		var texture: Texture2D = load(texture_path)
		_sprite.texture = texture
		_sprite.visible = true
		_fallback_rect.visible = false
		return
	_sprite.texture = null
	_sprite.visible = false
	_fallback_rect.visible = true
	_fallback_rect.color = _get_fallback_color(tile_type)
	_fallback_rect.position = Vector2.ZERO
	_fallback_rect.size = Vector2(float(width), float(height))

func _get_fallback_color(value: int) -> Color:
	match value:
		TileType.Value.GRASS:
			return Color(0.35, 0.65, 0.25)
		TileType.Value.WATER:
			return Color(0.2, 0.45, 0.8)
		TileType.Value.MOUNTAIN:
			return Color(0.45, 0.45, 0.45)
		_:
			return Color(0.7, 0.7, 0.7)
