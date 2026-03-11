extends Node2D

var page_container

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	page_container = $CanvasLayer/UI/PageContainer
	page_container.open_panel( page_container.welcome_panel )
	
	EventBus.start_new_game.connect( start_new_game )
	EventBus.hero_choice_finished.connect( open_battle_panel )

func start_new_game() -> void:
	page_container.open_panel( page_container.hero_choice_panel )
	
func open_battle_panel() -> void:
	page_container.open_panel( page_container.battle_panel )
