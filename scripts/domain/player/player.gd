extends CharacterBody2D
class_name Player

@export var move_speed: float = 260.0
@export var enable_camera_smoothing: bool = false
@export var camera_smoothing_speed: float = 8.0

func _ready() -> void:
	var camera: Camera2D = get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		push_error("Player: Camera2D is missing.")
		return
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.position_smoothing_enabled = enable_camera_smoothing
	camera.position_smoothing_speed = camera_smoothing_speed

func _physics_process(_delta: float) -> void:
	var move_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = move_direction * move_speed
	move_and_slide()
