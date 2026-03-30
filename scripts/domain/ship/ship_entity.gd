extends "res://scripts/core/base/combat_entity_base.gd"
class_name ShipEntity

var crew_capacity: int = 0
var cargo_capacity: int = 0
var crew_members: Array = []
var cargo: Dictionary = {}

func setup_from_ship_def(p_definition, p_entity_id := "") -> void:
	entity_type = "ship"
	setup_from_combat_def(p_definition, p_entity_id)

func _on_definition_applied(p_definition) -> void:
	super._on_definition_applied(p_definition)
	entity_type = "ship"
	if p_definition == null:
		return
	crew_capacity = int(p_definition.get("crew_capacity", crew_capacity))
	cargo_capacity = int(p_definition.get("cargo_capacity", cargo_capacity))

func add_crew(crew) -> bool:
	if crew == null:
		return false
	if crew_members.size() >= crew_capacity:
		return false
	if crew_members.has(crew):
		return true
	crew_members.append(crew)
	crew.assign_to_ship(self)
	return true

func remove_crew(crew, mark_left := false) -> bool:
	if not crew_members.has(crew):
		return false
	crew_members.erase(crew)
	if mark_left:
		crew.leave_ship()
	else:
		crew.assign_to_ship(null)
	return true

func set_crew_resting(crew, resting: bool) -> bool:
	if not crew_members.has(crew):
		return false
	if resting:
		crew.enter_rest()
	else:
		crew.wake_up()
	return true

func get_active_crew() -> Array:
	return crew_members.filter(func(member): return member != null and member.can_emit_abilities())

func add_resource(resource_key: String, amount: float) -> void:
	cargo[resource_key] = float(cargo.get(resource_key, 0.0)) + amount

