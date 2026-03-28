extends Resource
class_name PlanetDef

# Planet map generation config kept as a resource and no longer acts as a runtime entity.
@export var land_spawner : Array[ SpawnerDef ]
@export var land_weight : int
@export var monster_spawner : SpawnerDef
@export var monster_weight : int
