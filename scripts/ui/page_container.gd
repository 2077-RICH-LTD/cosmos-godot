extends Control

@export var welcome_panel : PackedScene
@export var battle_panel : PackedScene
var current_panel: Control = null

func _ready() -> void:
	open_welcome_panel()
	
	EventBus.start_new_game.connect(open_battle_panel)
	
	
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
	
	
