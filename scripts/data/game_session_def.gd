extends Resource
class_name GameSessionDef

@export var ship_def: ShipDef
@export var ship_entity_id: String = "player_ship"
@export var planet_def: PlanetDef
@export var default_terrain: TerrainDef
@export_enum("3x3", "5x5") var map_preset: String = "3x3"
@export var map_width: int = 0
@export var map_height: int = 0
@export var random_seed: int = 0
@export var start_round_index: int = 1
@export var start_phase: String = "prepare"
