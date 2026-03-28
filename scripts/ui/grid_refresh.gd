extends GridContainer

@export var grid_item : PackedScene
@export var rows : int = 5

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
