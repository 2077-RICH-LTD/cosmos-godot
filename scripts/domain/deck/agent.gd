extends Area2D
class_name Agent

const DRAG_Z_INDEX: int = 4096
const AGENT_INPUT_GROUP: StringName = &"agent_input_pickable"

# ---------------------------------------------------------------------------
# Properties
# ---------------------------------------------------------------------------

var hp: int = 0
var atk: int = 0
var agent_type: AgentType.Value = AgentType.Value.WARRIOR
var disabled: bool = false

# Rounds required before the active skill fires; resets to max after each use.
@export var skill_cooldown_max: float = 3
var skill_cooldown: float = 0

var _image: Texture2D = null
var _skill_timer: Timer = null
var _hover_delay_timer: Timer = null
var tile_source: TileController = null
var _is_dragging: bool = false
var _is_mouse_over_area: bool = false
var _is_hover_ready: bool = false
var _drag_origin_global_position: Vector2 = Vector2.ZERO
var _drag_offset: Vector2 = Vector2.ZERO
var _initial_z_index: int = 0
var _initial_z_as_relative: bool = true

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _type_label: Label = $Sprite2D/Control/title
@onready var _description_label: Label = $Sprite2D/Control/Desc

# ---------------------------------------------------------------------------
# Initialization
# ---------------------------------------------------------------------------

# Initializes the agent with randomized stats based on its type.
# UI refresh is deferred to _ready() since the scene may not be mounted yet.
func initialize(p_agent_type: AgentType.Value) -> void:
	agent_type = p_agent_type
	var range_data: Dictionary = AgentType.get_stat_range(agent_type)
	hp = randi_range(range_data["hp_min"], range_data["hp_max"])
	atk = randi_range(range_data["atk_min"], range_data["atk_max"])
	skill_cooldown = skill_cooldown_max

func _ready() -> void:
	add_to_group(AGENT_INPUT_GROUP)
	input_pickable = true
	_initial_z_index = z_index
	_initial_z_as_relative = z_as_relative
	_setup_skill_timer()
	_setup_hover_delay_timer()
	_connect_pointer_signals()
	_refresh_ui()
	
	on_round_started()

func _exit_tree() -> void:
	if _is_dragging:
		_set_agent_pickable_state(true)

func _setup_skill_timer() -> void:
	_skill_timer = Timer.new()
	_skill_timer.wait_time = 0.1
	_skill_timer.one_shot = false
	_skill_timer.timeout.connect(trigger_active_skill)
	add_child(_skill_timer)

func _setup_hover_delay_timer() -> void:
	_hover_delay_timer = Timer.new()
	_hover_delay_timer.wait_time = 0.2
	_hover_delay_timer.one_shot = true
	_hover_delay_timer.timeout.connect(_on_hover_delay_timeout)
	add_child(_hover_delay_timer)

func _connect_pointer_signals() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _input(event: InputEvent) -> void:
	if not _is_dragging:
		return
	if event is InputEventMouseMotion:
		global_position = get_global_mouse_position() + _drag_offset
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_finish_drag()

func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_start_drag()

# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

func set_image(texture: Texture2D) -> void:
	_image = texture
	if is_node_ready():
		_apply_sprite_texture()

func _refresh_ui() -> void:
	if not is_node_ready():
		return
	_apply_sprite_texture()
	_type_label.text = AgentType.get_label(agent_type)
	_update_description_visibility()

func _apply_sprite_texture() -> void:
	if _image != null:
		_sprite.texture = _image

func _on_mouse_entered() -> void:
	_set_hover_tracking(true)

func _on_mouse_exited() -> void:
	_set_hover_tracking(false)

func _start_drag() -> void:
	_is_dragging = true
	_stop_hover_delay()
	_set_agent_pickable_state(false)
	_raise_drag_visual()
	_update_description_visibility()
	_drag_origin_global_position = global_position
	_drag_offset = global_position - get_global_mouse_position()

func _finish_drag() -> void:
	if not _is_dragging:
		return
	var drop_target: Tile = _get_drop_target_tile()
	global_position = _drag_origin_global_position
	_reset_drag_state()
	_set_agent_pickable_state(true)
	_set_hover_tracking(_is_mouse_inside_area())
	_on_drag_released_placeholder(drop_target)

func _on_drag_released_placeholder(_target_tile: Tile) -> void:
	pass

func _get_drop_target_tile() -> Tile:
	if tile_source == null:
		return null
	return tile_source.get_tile_at_global_position(get_global_mouse_position())

func _on_hover_delay_timeout() -> void:
	if _is_dragging or not _is_mouse_over_area:
		return
	_is_hover_ready = true
	_update_description_visibility()

func _update_description_visibility() -> void:
	_description_label.visible = _is_mouse_over_area and _is_hover_ready and not _is_dragging

func _set_hover_tracking(is_mouse_over: bool) -> void:
	_is_mouse_over_area = is_mouse_over
	if _is_mouse_over_area and not _is_dragging:
		_restart_hover_delay()
		return
	_stop_hover_delay()
	_update_description_visibility()

func _restart_hover_delay() -> void:
	_is_hover_ready = false
	if _hover_delay_timer != null:
		_hover_delay_timer.stop()
		_hover_delay_timer.start()
	_update_description_visibility()

func _stop_hover_delay() -> void:
	_is_hover_ready = false
	if _hover_delay_timer != null:
		_hover_delay_timer.stop()

func _raise_drag_visual() -> void:
	z_as_relative = false
	z_index = max(z_index, DRAG_Z_INDEX)

func _reset_drag_state() -> void:
	_is_dragging = false
	_drag_origin_global_position = Vector2.ZERO
	_drag_offset = Vector2.ZERO
	z_index = _initial_z_index
	z_as_relative = _initial_z_as_relative

func _set_agent_pickable_state(enabled: bool) -> void:
	for node in get_tree().get_nodes_in_group(AGENT_INPUT_GROUP):
		var agent: Agent = node as Agent
		if agent == null:
			continue
		agent.input_pickable = enabled or agent == self
		if not enabled and agent != self:
			agent._clear_hover_state()

func _clear_hover_state() -> void:
	_is_mouse_over_area = false
	_stop_hover_delay()
	_update_description_visibility()

func _is_mouse_inside_area() -> bool:
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = get_global_mouse_position()
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var results: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(query)
	for result in results:
		if result.get("collider") == self:
			return true
	return false

# ---------------------------------------------------------------------------
# Passive Skill stubs
# Subclasses override these methods to implement passive skill logic.
# ---------------------------------------------------------------------------

func on_round_started() -> void:
	if disabled:
		return
	_skill_timer.start()
	_on_passive_round_started()

func on_round_ended() -> void:
	if disabled:
		return
	_skill_timer.stop()
	_on_passive_round_ended()

func on_tile_recycled() -> void:
	if disabled:
		return
	_on_passive_tile_recycled()

func _on_passive_round_started() -> void:
	pass

func _on_passive_round_ended() -> void:
	pass

func _on_passive_tile_recycled() -> void:
	pass

# ---------------------------------------------------------------------------
# Active Skill stub
# Called once automatically at the start of each round (if not disabled).
# ---------------------------------------------------------------------------

# Decrements the cooldown each round. Fires and resets when it reaches zero.
func trigger_active_skill() -> void:
	if disabled:
		return
	skill_cooldown -= 0.1
	if skill_cooldown <= 0:
		skill_cooldown = skill_cooldown_max
		_on_active_skill()

# Picks a random tile and reduces its resource_amount by a random value in [0, 5].
func _on_active_skill() -> void:
	if tile_source == null:
		return
	var tiles: Array[Tile] = tile_source.get_tiles()
	if tiles.is_empty():
		return
	for _i in range(10):
		var target: Tile = tiles[randi() % tiles.size()]
		var reduction: int = randi_range(0, 5)
		target.update_resource_amount(max(0, target.resource_amount - reduction))
