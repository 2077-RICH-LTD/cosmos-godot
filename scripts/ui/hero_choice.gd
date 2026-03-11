extends Control

var icon : TextureRect
var label = RichTextLabel

func _ready() -> void:
	icon = $MarginContainer/VBoxContainer/TextureRect
	label = $MarginContainer/VBoxContainer/RichTextLabel
	
func set_hero( _def ):
	icon.texture = _def.icon;
	label.text  = _def.name

func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		EventBus.hero_choice_finished.emit()
