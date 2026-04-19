extends Node2D
class_name GridGeneratorBase

enum AnchorMode {
	TOP_LEFT,
	CENTER,
}

@export var rows: int = 4
@export var cols: int = 4
@export var anchor_mode: AnchorMode = AnchorMode.CENTER
@export var reference_node_path: NodePath
@export var auto_generate_on_ready: bool = true
@export var item_scene: PackedScene = null
@export var item_width: int = 64
@export var item_height: int = 64
@export var item_offset: Vector2 = Vector2.ZERO

var _generated_items: Array[Node2D] = []

func _ready() -> void:
	if auto_generate_on_ready:
		regenerate_items()

# Rebuild is the safe default when callers want a fresh NxM layout.
func regenerate_items(reference_node: Node2D = null) -> void:
	clear_items()
	generate_items(reference_node)

# Generate is append-free by design; call regenerate_items() for repeated runs.
func generate_items(reference_node: Node2D = null) -> void:
	if rows <= 0 or cols <= 0:
		return
	if not _generated_items.is_empty():
		push_warning("generate_items() skipped because items already exist. Use regenerate_items() or clear_items() first.")
		return
	var parent_node: Node2D = _resolve_parent_node(reference_node)
	for row in range(rows):
		for col in range(cols):
			var item: Node2D = _create_item(row, col)
			if item == null:
				continue
			item.position = _calculate_item_position(row, col)
			parent_node.add_child(item)
			_generated_items.append(item)

func clear_items() -> void:
	for item in _generated_items:
		if is_instance_valid(item):
			item.queue_free()
	_generated_items.clear()

func set_grid_size(new_rows: int, new_cols: int, rebuild: bool = true) -> void:
	rows = max(0, new_rows)
	cols = max(0, new_cols)
	if rebuild:
		regenerate_items()

func set_anchor_mode(new_anchor_mode: AnchorMode, rebuild: bool = true) -> void:
	anchor_mode = new_anchor_mode
	if rebuild:
		regenerate_items()

func set_item_offset(new_offset: Vector2, rebuild: bool = true) -> void:
	item_offset = new_offset
	if rebuild:
		regenerate_items()

func regenerate_items_from_node(reference_node: Node2D) -> void:
	regenerate_items(reference_node)

func get_items() -> Array[Node2D]:
	return _generated_items.duplicate()

func get_item(x: int, y: int) -> Node2D:
	if x < 0 or x >= cols or y < 0 or y >= rows:
		return null
	return get_item_at(y * cols + x)

func get_item_at(n: int) -> Node2D:
	if n < 0 or n >= _generated_items.size():
		return null
	return _generated_items[n]

# Default implementation instantiates item_scene if assigned.
# Subclasses may override for custom creation logic.
func _create_item(_row: int, _col: int) -> Node2D:
	if item_scene == null:
		return null
	return item_scene.instantiate() as Node2D

func _get_cell_size() -> Vector2:
	return Vector2(float(item_width), float(item_height))

func _get_item_offset() -> Vector2:
	return item_offset

func _convert_center_to_item_position(item_center_position: Vector2, _item_size: Vector2) -> Vector2:
	return item_center_position

func _calculate_item_position(row: int, col: int) -> Vector2:
	var item_size: Vector2 = _get_cell_size()
	var cell_size: Vector2 = item_size + _get_item_offset()
	var item_center_position: Vector2 = Vector2(float(col) * cell_size.x, float(row) * cell_size.y)
	if anchor_mode == AnchorMode.CENTER:
		var center_offset: Vector2 = Vector2(float(cols - 1), float(rows - 1)) * cell_size * 0.5
		item_center_position -= center_offset
	return _convert_center_to_item_position(item_center_position, item_size)

func _resolve_parent_node(reference_node: Node2D) -> Node2D:
	if reference_node != null:
		return reference_node
	if not reference_node_path.is_empty():
		var node_from_path: Node2D = get_node_or_null(reference_node_path) as Node2D
		if node_from_path != null:
			return node_from_path
	return self
