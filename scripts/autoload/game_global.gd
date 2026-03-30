extends Node

const DEFAULT_SESSION_DEF_PATH := "res://assets/data/game/default_session.tres"

@export var default_session_def: GameSessionDef
@export var auto_run_runtime_def_demo: bool = false
@export var runtime_def_demo_replacement_ship_def: ShipDef

var current_session: GameSession

var round_num: int

func _ready() -> void:
	start_new_game()

func _process(_delta: float) -> void:
	pass

func start_new_game(session_def: GameSessionDef = default_session_def) -> void:
	round_num = 0
	current_session = GameSession.new()
	var selected_session_def: GameSessionDef = session_def
	if selected_session_def == null and ResourceLoader.exists(DEFAULT_SESSION_DEF_PATH):
		selected_session_def = load(DEFAULT_SESSION_DEF_PATH) as GameSessionDef
	if selected_session_def != null:
		current_session.bootstrap_from_def(selected_session_def)
	else:
		current_session.bootstrap()
	if auto_run_runtime_def_demo and current_session != null:
		current_session.debug_demo_warship_runtime_def_flow(runtime_def_demo_replacement_ship_def)

func end_current_game() -> void:
	current_session = null
	round_num = 0

func start_new_round() -> void:
	if current_session == null:
		return
	round_num = current_session.start_new_round()

func get_warship() -> ShipEntity:
	if current_session == null:
		return null
	return current_session.warship

func get_planet_map() -> PlanetMap:
	if current_session == null:
		return null
	return current_session.planet_map

func get_round_state() -> RoundState:
	if current_session == null:
		return null
	return current_session.round_state

func get_action_system() -> ActionSystem:
	if current_session == null:
		return null
	return current_session.action_system

func get_ability_system() -> AbilitySystem:
	if current_session == null:
		return null
	return current_session.ability_system

func debug_upgrade_current_warship_definition(upgrades := {"base_stats": {"attack": 30.0, "max_health": 150.0}}) -> void:
	if current_session == null:
		return
	current_session.debug_upgrade_warship_definition(upgrades)

func debug_replace_current_warship_definition(new_ship_def: ShipDef) -> void:
	if current_session == null:
		return
	current_session.debug_replace_warship_definition(new_ship_def)

func debug_demo_current_warship_runtime_def_flow(new_ship_def: ShipDef = null) -> void:
	if current_session == null:
		return
	current_session.debug_demo_warship_runtime_def_flow(new_ship_def)
