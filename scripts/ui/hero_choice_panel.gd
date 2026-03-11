extends Control

@export var hero_database : HeroDatabase
@export var choice_widget : PackedScene
@export var choice_num : int
var choice_index : int

func _ready() -> void:
	load_choices()
	
func load_choices() -> void:
	var hcontainer = $MarginContainer/HBoxContainer
	
	for i in range( choice_num ):
		var choice = choice_widget.instantiate()
		hcontainer.add_child( choice )

		var hero = hero_database.heros.pick_random()
		choice.set_hero(hero)
