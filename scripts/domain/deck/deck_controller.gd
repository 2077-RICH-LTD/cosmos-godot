extends GridGeneratorBase
class_name DeckController

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

@export var tile_controller: TileController = null
@export var round_selection_count: int = 3

# ---------------------------------------------------------------------------
# Internal state
# ---------------------------------------------------------------------------

# All agents currently managed by this deck (including disabled ones).
var _agents: Array[Agent] = []

# Agents selected for the current round.
var _selected_agents: Array[Agent] = []

# Queue used by _create_item() during grid regeneration.
var _pending_agents: Array[Agent] = []

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func _ready() -> void:
	super._ready()

# ---------------------------------------------------------------------------
# Agent management
# ---------------------------------------------------------------------------

# Creates and registers a new Agent of the given type.
func add_agent(agent_type: AgentType.Value) -> Agent:
	if item_scene == null:
		push_error("DeckController: agent_scene is not set.")
		return null
	var agent: Agent = item_scene.instantiate() as Agent
	if agent == null:
		push_error("DeckController: agent_scene does not contain an Agent node.")
		return null
	agent.initialize(agent_type)
	agent.tile_source = tile_controller
	_agents.append(agent)
	return agent

# Removes and frees a specific agent from the deck.
func remove_agent(agent: Agent) -> void:
	var index: int = _agents.find(agent)
	if index == -1:
		return
	_agents.remove_at(index)
	if is_instance_valid(agent):
		agent.queue_free()

# Sets the disabled state of a specific agent.
func set_agent_disabled(agent: Agent, value: bool) -> void:
	agent.disabled = value

# ---------------------------------------------------------------------------
# Round management
# ---------------------------------------------------------------------------

# Called at the start of each round.
# Selects agents, triggers passive round_started on all active agents,
# then triggers active skill only on the selected agents for this round.
func on_round_start() -> void:
	_select_agents_for_round()
	for agent in _get_active_agents():
		agent.on_round_started()
	refresh_grid()

# Called at the end of each round. Triggers passive round_ended skills.
func on_round_end() -> void:
	for agent in _get_active_agents():
		agent.on_round_ended()

# Called when a tile is recycled. Triggers passive tile_recycled skills.
func on_tile_recycled() -> void:
	for agent in _get_active_agents():
		agent.on_tile_recycled()

# Returns the agents selected for the current round.
func get_selected_agents() -> Array[Agent]:
	return _selected_agents.duplicate()

# ---------------------------------------------------------------------------
# Grid display
# ---------------------------------------------------------------------------

# Rebuilds the grid to display all non-disabled agents.
# Keeps cols fixed and recalculates rows to fit the current active agent count.
func refresh_grid() -> void:
	_pending_agents = _get_active_agents()
	var count: int = _pending_agents.size()
	var target_cols: int = max(1, cols)
	var target_rows: int = max(1, ceili(float(count) / float(target_cols)))
	rows = target_rows
	cols = target_cols
	regenerate_items()

# Typed accessor for all Agent nodes currently on the grid.
func get_agents_on_grid() -> Array[Agent]:
	var result: Array[Agent] = []
	for item in get_items():
		var agent: Agent = item as Agent
		if agent != null:
			result.append(agent)
	return result

# ---------------------------------------------------------------------------
# GridGeneratorBase overrides
# ---------------------------------------------------------------------------

func _create_item(_row: int, _col: int) -> Node2D:
	if _pending_agents.is_empty():
		return null
	var agent: Agent = _pending_agents.pop_front()
	return agent

# ---------------------------------------------------------------------------
# Private helpers
# ---------------------------------------------------------------------------

func _get_active_agents() -> Array[Agent]:
	var result: Array[Agent] = []
	for agent in _agents:
		if is_instance_valid(agent) and not agent.disabled:
			result.append(agent)
	return result

func _select_agents_for_round() -> void:
	var active: Array[Agent] = _get_active_agents()
	active.shuffle()
	var count: int = min(round_selection_count, active.size())
	_selected_agents = active.slice(0, count)
