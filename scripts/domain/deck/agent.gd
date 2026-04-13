extends Node2D
class_name Agent

# ---------------------------------------------------------------------------
# Properties
# ---------------------------------------------------------------------------

var hp: int = 0
var atk: int = 0
var agent_type: AgentType.Value = AgentType.Value.WARRIOR
var disabled: bool = false

var _image: Texture2D = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _type_label: Label = $TypeLabel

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

func _ready() -> void:
	_refresh_ui()

# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

func set_image(texture: Texture2D) -> void:
	_image = texture
	if is_node_ready() and _sprite != null:
		_sprite.texture = _image

func _refresh_ui() -> void:
	if not is_node_ready():
		return
	if _sprite != null and _image != null:
		_sprite.texture = _image
	if _type_label != null:
		_type_label.text = AgentType.get_label(agent_type)

# ---------------------------------------------------------------------------
# Passive Skill stubs
# Subclasses override these methods to implement passive skill logic.
# ---------------------------------------------------------------------------

func on_round_started() -> void:
	if disabled:
		return
	_on_passive_round_started()

func on_round_ended() -> void:
	if disabled:
		return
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

func trigger_active_skill() -> void:
	if disabled:
		return
	_on_active_skill()

func _on_active_skill() -> void:
	pass
