# Legacy Unused Files

The files below are intentionally kept only as compatibility wrappers or temporary migration shims.

Search keyword:
- `LEGACY_UNUSED`

Marked files:
- `scripts/common/resource_base.gd`
- `scripts/data/hero_def.gd`
- `scripts/data/land_def.gd`
- `scripts/data/monster_def.gd`
- `scripts/data/hero_database.gd`
- `scripts/data/land_database.gd`
- `scripts/data/monster_database.gd`
- `scripts/game/warship.gd`
- `scripts/game/planet.gd`
- `scripts/game/round.gd`
- `scripts/game/common/strategy_base.gd`
- `scripts/game/common/strategy_manager.gd`
- `scripts/game/common/strategy_config.gd`
- `scripts/game/common/strategy_config_resource.gd`
- `scripts/game/common/resource_data.gd`
- `scripts/game/common/collect_strategy.gd`
- `scripts/game/common/merge_strategy.gd`
- `scripts/game/common/transform_strategy.gd`

Replacement direction:
- Definition root: `scripts/core/base/entity_def_base.gd`
- Runtime root: `scripts/core/base/game_entity_base.gd`
- Combat runtime root: `scripts/core/base/combat_entity_base.gd`
- Action root: `scripts/core/base/game_action_base.gd`
- Ability root: `scripts/core/base/ability_runtime_base.gd`
- Ship domain: `scripts/domain/ship/`
- Grid domain: `scripts/domain/grid/`
- Combat domain: `scripts/domain/combat/`
- Runtime world state: `scripts/domain/game/`
- Gameplay orchestration: `scripts/gameplay/actions/` and `scripts/gameplay/systems/`