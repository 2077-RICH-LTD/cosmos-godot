extends Node2D
class_name Tile

var x: int = 0
var y: int = 0
var width: int = 64
var height: int = 64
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
	resource_amount = tile_data.resource_amount
	position = Vector2(float(x * width), float(y * height))
	if is_node_ready():
		render_tile()

func render_tile() -> void:
	_amount_label.text = str(resource_amount)

func update_resource_amount(new_amount: int) -> void:
	resource_amount = new_amount
	if is_node_ready():
		_amount_label.text = str(resource_amount)
