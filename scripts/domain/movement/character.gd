extends CharacterBody2D


const SPEED = 200.0
@onready var _sprite: Node2D = get_node_or_null("Sprite2D") as Node2D


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
