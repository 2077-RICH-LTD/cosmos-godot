extends RefCounted
class_name GridCell

var x: int = 0
var y: int = 0
var terrain_def = null
var feature = null

func _init(p_x := 0, p_y := 0, p_terrain_def = null) -> void:
	x = p_x
	y = p_y
	terrain_def = p_terrain_def

func set_feature(p_feature) -> void:
	feature = p_feature
	if feature != null and feature.has_method("bind_to_cell"):
		feature.bind_to_cell(self)

func clear_feature() -> void:
	feature = null

