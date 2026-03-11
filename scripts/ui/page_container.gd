extends Control

@export var welcome_panel : PackedScene
@export var battle_panel : PackedScene
@export var hero_choice_panel : PackedScene
var current_panel: Control = null

func _ready() -> void:
	pass
	
func open_panel(panel_scene : PackedScene):
	if current_panel:
		current_panel.queue_free()
		current_panel = null
	
	current_panel = panel_scene.instantiate()
	add_child(current_panel)
	
func open_welcome_panel():
	open_panel(welcome_panel)
	
func open_battle_panel():
	open_panel(battle_panel)
	
func open_hero_choice_panel():
	open_panel(hero_choice_panel)
	
	
