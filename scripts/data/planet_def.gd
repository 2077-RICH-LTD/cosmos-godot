extends Resource
class_name PlanetDef

## Static configuration for a planet used during map generation.
## Stored as a Resource; not a runtime entity.
## Both land and monster spawners use weighted arrays so designers can
## define multiple spawn possibilities with independent probabilities.

## Weighted pool of terrain/land features to place on each cell.
@export var land_spawner: Array[SpawnerDef] = []
## Probability (0-100) that a land feature is placed on any given cell.
@export var land_weight: int
## Weighted pool of monster/feature definitions to spawn on each cell.
@export var monster_spawner: Array[SpawnerDef] = []
## Probability (0-100) that a monster feature is placed on any given cell.
@export var monster_weight: int


## Adds [param spawner] to the land pool at runtime (no-op if already present).
func add_land_spawner(spawner: SpawnerDef) -> void:
	if not land_spawner.has(spawner):
		land_spawner.append(spawner)


## Removes [param spawner] from the land pool at runtime.
func remove_land_spawner(spawner: SpawnerDef) -> void:
	land_spawner.erase(spawner)


## Adds [param spawner] to the monster pool at runtime (no-op if already present).
func add_monster_spawner(spawner: SpawnerDef) -> void:
	if not monster_spawner.has(spawner):
		monster_spawner.append(spawner)


## Removes [param spawner] from the monster pool at runtime.
func remove_monster_spawner(spawner: SpawnerDef) -> void:
	monster_spawner.erase(spawner)
