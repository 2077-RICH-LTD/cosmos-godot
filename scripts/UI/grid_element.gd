extends Control
class_name GridElement

enum GridType {
	NONE,
	LAND,
	MONSTER
}

var type : GridType = GridType.NONE
var icon : TextureRect
var label = RichTextLabel

func _ready() -> void:
	icon = $MarginContainer/VBoxContainer/TextureRect
	label = $MarginContainer/VBoxContainer/RichTextLabel
	
func set_grid(_def, _type : GridType):
	icon.texture = _def.icon;
	label.text  = _def.name
	type = _type
