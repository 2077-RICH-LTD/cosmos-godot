extends "res://scripts/core/base/game_entity_base.gd"
class_name CrewEntity

const CrewStateScript = preload("res://scripts/domain/ship/crew_state.gd")
const CrewDefScript = preload("res://scripts/domain/ship/crew_def.gd")

var owner_ship = null

func setup_from_crew_def(p_definition, p_entity_id := "") -> void:
	entity_type = "crew"
	setup_from_def(p_definition, p_entity_id)
	state_id = CrewStateScript.ACTIVE

func _on_definition_applied(p_definition) -> void:
	super._on_definition_applied(p_definition)
	entity_type = "crew"
	if state_id.is_empty():
		state_id = CrewStateScript.ACTIVE

func assign_to_ship(ship) -> void:
	owner_ship = ship
	if ship == null:
		state_id = CrewStateScript.OFFBOARD

func enter_rest() -> void:
	state_id = CrewStateScript.RESTING

func wake_up() -> void:
	state_id = CrewStateScript.ACTIVE

func leave_ship() -> void:
	owner_ship = null
	state_id = CrewStateScript.LEFT

func can_emit_abilities() -> bool:
	if state_id == CrewStateScript.ACTIVE:
		return true
	if state_id == CrewStateScript.RESTING and definition is CrewDefScript:
		return definition.rest_keeps_passive_effects
	return false

