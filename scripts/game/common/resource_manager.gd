# ResourceManager.gd
extends Node2D
class_name ResourceManager

@export var cols: int = 10
@export var rows: int = 10
var tiles_data: Array = []
var strategy_manager: StrategyManager

func _ready() -> void:
	strategy_manager = StrategyManager.new()

func generate_grid(_cols: int, _rows: int, generator_func: Callable) -> void:
	cols = _cols
	rows = _rows
	tiles_data.resize(cols * rows)
	for i in range(cols):
		for j in range(rows):
			var d: ResourceData = generator_func.call(i, j)
			d.i = i
			d.j = j
			tiles_data[i + j * cols] = d

func get_data(i: int, j: int) -> ResourceData:
	if i < 0 or j < 0 or i >= cols or j >= rows:
		return null
	return tiles_data[i + j * cols]

func set_data(i: int, j: int, data: ResourceData) -> void:
	if i < 0 or j < 0 or i >= cols or j >= rows:
		return
	tiles_data[i + j * cols] = data

func apply_action(i: int, j: int, player_ctx: Dictionary) -> Dictionary:
	var data = get_data(i, j)
	if data == null:
		return player_ctx
	var ctx = player_ctx.duplicate(true)
	strategy_manager.apply_all_data(data, ctx, self)
	return ctx

func get_neighbors_of_type(i: int, j: int, rtype: int, radius: int = 1) -> Array:
	var res: Array = []
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if dx == 0 and dy == 0:
				continue
			var nx = i + dx
			var ny = j + dy
			if nx < 0 or ny < 0 or nx >= cols or ny >= rows:
				continue
			var d = get_data(nx, ny)
			if d and d.type == rtype and d.amount > 0:
				res.append(d)
	return res

func advance_turn() -> void:
	for idx in range(tiles_data.size()):
		var d = tiles_data[idx]
		if d and d.amount > 0:
			d.amount += 1.0
