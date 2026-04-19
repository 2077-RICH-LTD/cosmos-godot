extends Node2D
class_name Agent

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
var tile_source: TileController = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _type_label: Label = $TypeLabel
@onready var _skill_bar: ProgressBar = $SkillBar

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
	_refresh_ui()
	_skill_timer = Timer.new()
	_skill_timer.wait_time = 0.1
	_skill_timer.one_shot = false
	_skill_timer.timeout.connect(trigger_active_skill)
	add_child(_skill_timer)
	_skill_bar.max_value = skill_cooldown_max
	_skill_bar.value = 0.0
	
	on_round_started()

# Updates the skill cooldown progress bar each frame.
func _process(_delta: float) -> void:
	var ticks_done: float = float(skill_cooldown_max - skill_cooldown)
	_skill_bar.value = ticks_done

# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

func set_image(texture: Texture2D) -> void:
	_image = texture
	if is_node_ready():
		_sprite.texture = _image

func _refresh_ui() -> void:
	if not is_node_ready():
		return
	if _image != null:
		_sprite.texture = _image
	_type_label.text = AgentType.get_label(agent_type)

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
