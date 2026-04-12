extends Node2D
class_name NxMGeneratorBase

enum AnchorMode {
	TOP_LEFT,
	CENTER,
}

@export var rows: int = 4
@export var cols: int = 4
@export var anchor_mode: AnchorMode = AnchorMode.CENTER
@export var reference_node_path: NodePath
@export var auto_generate_on_ready: bool = true
@export var enable_test_mode: bool = false
@export var show_test_labels_in_world: bool = true

var _generated_items: Array[Node2D] = []
var _test_labels: Array[Label] = []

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
	if enable_test_mode:
		if show_test_labels_in_world:
			_render_item_center_world_labels(parent_node)
		else:
			_clear_test_labels()
	else:
		_clear_test_labels()

func clear_items() -> void:
	_clear_test_labels()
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

func regenerate_items_from_node(reference_node: Node2D) -> void:
	regenerate_items(reference_node)

func get_items() -> Array[Node2D]:
	return _generated_items.duplicate()

# Subclasses must create and return a Node2D instance for each grid cell.
func _create_item(_row: int, _col: int) -> Node2D:
	return null

func _get_cell_size() -> Vector2:
	return Vector2(64.0, 64.0)

func _get_item_offset() -> Vector2:
	return Vector2.ZERO

func _convert_center_to_item_position(item_center_position: Vector2, _item_size: Vector2) -> Vector2:
	return item_center_position

func _get_item_center_world(item: Node2D) -> Vector2:
	return item.global_position

func _get_debug_label_world_offset(_item: Node2D) -> Vector2:
	return Vector2.ZERO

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

func _render_item_center_world_labels(parent_node: Node2D) -> void:
	_clear_test_labels()
	for item in _generated_items:
		if not is_instance_valid(item):
			continue
		var center_world: Vector2 = _get_item_center_world(item)
		var center_local: Vector2 = parent_node.to_local(center_world)
		var label: Label = Label.new()
		label.text = "(%.1f, %.1f)" % [center_world.x, center_world.y]
		label.size = Vector2(140.0, 20.0)
		label.position = center_local - label.size * 0.5 + _get_debug_label_world_offset(item)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 12)
		label.modulate = Color(1.0, 0.95, 0.3)
		label.z_index = 100
		parent_node.add_child(label)
		_test_labels.append(label)

func _clear_test_labels() -> void:
	for label in _test_labels:
		if is_instance_valid(label):
			label.queue_free()
	_test_labels.clear()
