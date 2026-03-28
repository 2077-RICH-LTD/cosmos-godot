# Small Grid Guide (3x3 / 5x5)

This project now has built-in small-grid helpers in `PlanetMap`.

## Preset APIs

Use one of these:

```gdscript
var map := PlanetMap.new()
map.build_from_preset(PlanetMap.PRESET_3X3)
# or
map.build_from_preset(PlanetMap.PRESET_5X5)
```

Or use direct helpers:

```gdscript
map.build_small_map_3x3()
map.build_small_map_5x5()
```

## Neighbor Query

Cardinal neighbors (up, right, down, left):

```gdscript
var neighbors = map.get_neighbors(1, 1)
```

8-direction neighbors (includes diagonals):

```gdscript
var neighbors_8 = map.get_neighbors(1, 1, true)
```

## Range Query

Manhattan range (diamond area):

```gdscript
# radius=2, excludes center by default
var cells = map.get_cells_in_range(2, 2, 2)

# include center
var cells_with_center = map.get_cells_in_range(2, 2, 2, true)
```

## Full Map Iteration

```gdscript
map.for_each_cell(func(cell):
	# your logic here
	pass
)
```

## Coordinate-Driven Actions

Use `ActionSystem` directly with coordinates instead of passing target objects.

```gdscript
var action_system := ActionSystem.new()

# Collect from map cell (x=1, y=2)
var collect_result = action_system.execute_collect_at(ship_entity, map, 1, 2)

# Attack map cell (x=3, y=1)
var attack_result = action_system.execute_attack_at(ship_entity, map, 3, 1)
```

Expected payload keys used internally:
- `map`
- `target_x`
- `target_y`

## Notes

- 3x3 and 5x5 are small enough for full-map iteration each turn.
- Prefer clear logic over premature performance optimization.
- Keep boundary logic inside `PlanetMap` APIs rather than in action scripts.
