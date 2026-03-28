extends Node

var warship: ShipEntity
var planet_map: PlanetMap
var round_state: RoundState
var action_system := ActionSystem.new()
var ability_system := AbilitySystem.new()

var round_num: int

func _ready() -> void:
	round_num = 0
	warship = ShipEntity.new()
	planet_map = PlanetMap.new()
	round_state = RoundState.new()

func _process(_delta: float) -> void:
	pass

func start_new_round() -> void:
	round_state.advance_round()
	round_num = round_state.index
