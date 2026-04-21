extends Node2D
class_name Tile

@export var default_font_size: int = 16

var x: int = 0
var y: int = 0
var width: int = 64
var height: int = 64
var tile_type: TileType.Value = TileType.Value.GRASS
var resource_amount: int = 0

@onready var _sprite: Sprite2D = $_sprite
@onready var _amount_label: Label = $_sprite/Control/_amount_label

func _ready() -> void:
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
	_amount_label.text = str(resource_amount)

func update_resource_amount(new_amount: int) -> void:
	resource_amount = new_amount
	if is_node_ready():
		_amount_label.text = str(resource_amount)

func _apply_tile_visual() -> void:
	pass
