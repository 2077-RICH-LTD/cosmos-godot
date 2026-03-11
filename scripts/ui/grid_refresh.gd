extends GridContainer

@export var grid_item : PackedScene
@export var rows : int = 5
@export var monster_database : MonsterDatabase
@export var land_database : LandDatabase

func _ready() -> void:
	if grid_item == null:
		grid_item = preload("res://assets/ui/widget/grid_widget.tscn")
		
	grid_refresh()
		
func grid_refresh():
	
	for child in get_children():
		child.queue_free()
		
	var grid_size = rows * columns
	for i in range( grid_size ):
		var item = grid_item.instantiate()
		add_child( item )
		
		if randf() < 0.3:
			var monster = monster_database.monsters.pick_random()
			item.set_grid(monster, GridElement.GridType.MONSTER);
		else:
			var land = land_database.lands.pick_random()
			item.set_grid(land, GridElement.GridType.LAND);
			
