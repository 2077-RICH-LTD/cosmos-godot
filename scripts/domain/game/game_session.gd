extends RefCounted
class_name GameSession

const GameSessionDefScript = preload("res://scripts/data/game_session_def.gd")
const TerrainDefScript = preload("res://scripts/domain/grid/terrain_def.gd")
const ResourceNodeDefScript = preload("res://scripts/domain/grid/resource_node_def.gd")
const GridFeatureDefBaseScript = preload("res://scripts/domain/grid/grid_feature_def_base.gd")

var warship: ShipEntity
var planet_map: PlanetMap
var round_state: RoundState
var action_system := ActionSystem.new()
var ability_system := AbilitySystem.new()
var rng := RandomNumberGenerator.new()

func bootstrap() -> void:
	rng.randomize()
	action_system = ActionSystem.new()
	ability_system = AbilitySystem.new()
	warship = ShipEntity.new()
	planet_map = PlanetMap.new()
	round_state = RoundState.new()
	_debug_print_map_summary("bootstrap")

func bootstrap_from_def(session_def: GameSessionDefScript) -> void:
	if session_def == null:
		bootstrap()
		return
	if session_def.random_seed != 0:
		rng.seed = int(session_def.random_seed)
	else:
		rng.randomize()

	action_system = ActionSystem.new()
	ability_system = AbilitySystem.new()
	round_state = RoundState.new()
	round_state.index = max(session_def.start_round_index, 1)
	round_state.phase = session_def.start_phase

	warship = ShipEntity.new()
	if session_def.ship_def != null:
		var built_ship = session_def.ship_def.instantiate_entity(session_def.ship_entity_id)
		if built_ship is ShipEntity:
			warship = built_ship
		else:
			warship.setup_from_ship_def(session_def.ship_def, session_def.ship_entity_id)

	planet_map = PlanetMap.new()
	var built_from_preset := false
	if not session_def.map_preset.is_empty():
		built_from_preset = planet_map.build_from_preset(session_def.map_preset, session_def.default_terrain)
	if not built_from_preset:
		var width: int = max(session_def.map_width, 1)
		var height: int = max(session_def.map_height, 1)
		planet_map.build_empty_map(width, height, session_def.default_terrain)

	_apply_planet_def(session_def.planet_def, session_def.default_terrain)
	_debug_print_map_summary("bootstrap_from_def")

## Iterates every cell of [member planet_map] and applies terrain and monster
## features according to the weighted spawner arrays in [param planet_def].
## [param fallback_terrain] is used when no land spawner wins the roll.
func _apply_planet_def(planet_def, fallback_terrain) -> void:
	if planet_map == null or planet_def == null:
		return

	planet_map.for_each_cell(func(cell):
		if cell == null:
			return

		# Pick a terrain from the weighted land pool; fall back to the default terrain.
		var terrain_def = _pick_weighted_resource(planet_def.land_spawner)
		if terrain_def != null and terrain_def is TerrainDefScript and _roll_percent(int(planet_def.land_weight)):
			cell.terrain_def = terrain_def
		elif fallback_terrain != null:
			cell.terrain_def = fallback_terrain

		# Pick a monster spawner from the weighted array (mirrors land_spawner logic).
		var monster_res = _pick_weighted_resource(planet_def.monster_spawner)
		if monster_res != null and _roll_percent(int(planet_def.monster_weight)):
			var feature = _build_feature_from_resource(
				monster_res,
				"cell_%d_%d" % [cell.x, cell.y]
			)
			if feature != null:
				cell.set_feature(feature)
	)

## Instantiates the correct entity type for [param definition] and assigns
## [param entity_id] to it.  Returns [code]null[/code] for unrecognised types.
func _build_feature_from_resource(definition, entity_id: String):
	if definition == null:
		return null
	if definition.has_method("instantiate_entity"):
		var instantiated = definition.instantiate_entity(entity_id)
		if instantiated != null:
			return instantiated

	if definition is ResourceNodeDefScript:
		push_warning("Using legacy ResourceNodeDef fallback instantiation for %s" % entity_id)
		var resource_node = ResourceNodeEntity.new()
		resource_node.setup_from_resource_def(definition, entity_id)
		return resource_node

	if definition is GridFeatureDefBaseScript:
		push_warning("Using legacy GridFeatureDef fallback instantiation for %s" % entity_id)
		var feature = GridFeatureEntity.new()
		feature.setup_from_def(definition, entity_id)
		return feature

	return null

## Performs a single weighted random draw over [param spawner_defs] and returns
## the winning [code]SpawnerDef.res[/code], or [code]null[/code] if the array is
## empty or all weights are zero.
func _pick_weighted_resource(spawner_defs: Array):
	if spawner_defs.is_empty():
		return null

	var total_weight: int = 0
	for spawner in spawner_defs:
		if spawner == null:
			continue
		var weight: int = int(spawner.weight)
		if weight > 0:
			total_weight += weight

	if total_weight <= 0:
		return null

	var roll: int = rng.randi_range(1, total_weight)
	var cursor: int = 0
	for spawner in spawner_defs:
		if spawner == null:
			continue
		var weight: int = int(spawner.weight)
		if weight <= 0:
			continue
		cursor += weight
		if roll <= cursor:
			return spawner.res

	return null

## Returns [code]true[/code] with probability equal to [param weight] percent
## (clamped: 0 always fails, 100 always succeeds).
func _roll_percent(weight: int) -> bool:
	if weight <= 0:
		return false
	if weight >= 100:
		return true
	return rng.randf_range(0.0, 100.0) < float(weight)

func _debug_print_map_summary(source: String) -> void:
	if planet_map == null:
		print("[GameSession] %s -> map is null" % source)
		return

	var terrain_counts := {}
	var feature_counts := {}
	var empty_feature_cells: int = 0
	var total_cells: int = 0

	for line in planet_map.cells:
		for cell in line:
			total_cells += 1
			if cell == null:
				continue

			var terrain_name := "none"
			if cell.terrain_def != null:
				if cell.terrain_def.has_method("get"):
					terrain_name = String(cell.terrain_def.get("display_name"))
				if terrain_name.is_empty():
					terrain_name = String(cell.terrain_def.get_class())
			terrain_counts[terrain_name] = int(terrain_counts.get(terrain_name, 0)) + 1

			if cell.feature == null:
				empty_feature_cells += 1
				continue

			var feature_name := String(cell.feature.get_class())
			if cell.feature.get("entity_type") != null:
				feature_name = String(cell.feature.get("entity_type"))
			feature_counts[feature_name] = int(feature_counts.get(feature_name, 0)) + 1

	print("[GameSession] %s -> map=%dx%d cells=%d" % [source, planet_map.width, planet_map.height, total_cells])
	print("[GameSession] terrain distribution: %s" % [str(terrain_counts)])
	print("[GameSession] feature distribution: %s, empty_feature_cells=%d" % [str(feature_counts), empty_feature_cells])

func start_new_round() -> int:
	if round_state == null:
		return 0
	round_state.advance_round()
	return round_state.index

func debug_upgrade_warship_definition(upgrades := {"base_stats": {"attack": 30.0, "max_health": 150.0}}) -> void:
	if warship == null:
		push_warning("[GameSession] debug_upgrade_warship_definition skipped: warship is null")
		return
	_debug_print_warship_state("before upgrade")
	warship.upgrade_definition(upgrades)
	_debug_print_warship_state("after upgrade")

func debug_replace_warship_definition(new_ship_def) -> void:
	if warship == null:
		push_warning("[GameSession] debug_replace_warship_definition skipped: warship is null")
		return
	if new_ship_def == null:
		push_warning("[GameSession] debug_replace_warship_definition skipped: new_ship_def is null")
		return
	_debug_print_warship_state("before replace")
	warship.replace_definition(new_ship_def, true)
	_debug_print_warship_state("after replace")

func debug_demo_warship_runtime_def_flow(replacement_ship_def = null) -> void:
	print("[GameSession] debug_demo_warship_runtime_def_flow started")
	debug_upgrade_warship_definition()
	if replacement_ship_def != null:
		debug_replace_warship_definition(replacement_ship_def)
	print("[GameSession] debug_demo_warship_runtime_def_flow finished")

func _debug_print_warship_state(label: String) -> void:
	if warship == null:
		print("[GameSession] warship %s -> null" % label)
		return
	var attack_value: float = warship.stat_block.get_value("attack", 0.0)
	var max_health_value: float = warship.stat_block.get_value("max_health", 0.0)
	var def_id := ""
	if warship.definition != null:
		def_id = String(warship.definition.get("definition_id"))
	print(
		"[GameSession] warship %s -> id=%s def=%s attack=%.2f max_health=%.2f hp=%.2f" %
		[label, warship.entity_id, def_id, attack_value, max_health_value, warship.current_health]
	)
