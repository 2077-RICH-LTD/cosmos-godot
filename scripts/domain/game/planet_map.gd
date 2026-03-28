extends RefCounted
class_name PlanetMap

const GridCellScript = preload("res://scripts/domain/grid/grid_cell.gd")

const PRESET_3X3 := "3x3"
const PRESET_5X5 := "5x5"

const CARDINAL_DIRECTIONS := [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]

const EIGHT_DIRECTIONS := [
	Vector2i(-1, -1),
	Vector2i(0, -1),
	Vector2i(1, -1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
	Vector2i(-1, 1),
	Vector2i(0, 1),
	Vector2i(1, 1),
]

var width: int = 0
var height: int = 0
var cells: Array = []

func build_empty_map(p_width: int, p_height: int, default_terrain = null) -> void:
	width = p_width
	height = p_height
	cells.clear()
	for row in range(height):
		var line: Array = []
		for column in range(width):
			line.append(GridCellScript.new(column, row, default_terrain))
		cells.append(line)

func build_from_preset(preset: String, default_terrain = null) -> bool:
	match preset:
		PRESET_3X3:
			build_empty_map(3, 3, default_terrain)
			return true
		PRESET_5X5:
			build_empty_map(5, 5, default_terrain)
			return true
		_:
			return false

func build_small_map_3x3(default_terrain = null) -> void:
	build_empty_map(3, 3, default_terrain)

func build_small_map_5x5(default_terrain = null) -> void:
	build_empty_map(5, 5, default_terrain)

func is_in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < width and y >= 0 and y < height

func get_cell(x: int, y: int):
	if not is_in_bounds(x, y):
		return null
	var line: Array = cells[y]
	return line[x]

func get_neighbors(x: int, y: int, include_diagonal := false) -> Array:
	var result: Array = []
	var directions: Array = EIGHT_DIRECTIONS if include_diagonal else CARDINAL_DIRECTIONS
	for dir in directions:
		var nx: int = x + dir.x
		var ny: int = y + dir.y
		var cell = get_cell(nx, ny)
		if cell != null:
			result.append(cell)
	return result

func get_cells_in_range(center_x: int, center_y: int, radius: int, include_center := false) -> Array:
	var result: Array = []
	if radius < 0:
		return result
	for y in range(center_y - radius, center_y + radius + 1):
		for x in range(center_x - radius, center_x + radius + 1):
			if not is_in_bounds(x, y):
				continue
			var distance: int = abs(x - center_x) + abs(y - center_y)
			if distance > radius:
				continue
			if distance == 0 and not include_center:
				continue
			result.append(get_cell(x, y))
	return result

func for_each_cell(processor: Callable) -> void:
	for row in cells:
		for cell in row:
			processor.call(cell)

