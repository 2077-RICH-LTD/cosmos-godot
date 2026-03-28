# Cosmos 当前实现架构与使用文档

本文档描述当前代码的实现架构、关键类职责、执行流程与使用示例。

## 1. 架构目标

- 静态数据与运行时实体分离。
- 能力系统与动作系统解耦。
- 地图统一坐标接口，支持 3x3 与 5x5 小地图。
- 兼容旧文件路径，逐步迁移到新骨架。

## 2. 分层架构

### 2.1 Core Base（核心抽象层）

目录：`scripts/core/base/`

主要职责：定义整个项目的最上层抽象。

关键类：
- `EntityDefBase`：所有静态定义的根类，包含 `definition_id`、`display_name`、`tags`、`base_stats`、`ability_defs`。
- `GameEntityBase`：所有运行时实体根类，持有状态、运行时属性与能力控制器。
- `CombatEntityBase`：战斗实体根类，提供生命、护盾、受伤等接口。
- `GameActionBase`：动作根类，统一 `validate -> execute -> resolve` 流程。
- `AbilityDefBase` / `AbilityRuntimeBase` / `AbilityController`：能力定义、能力运行时与能力聚合。
- `Modifier` / `EffectContext` / `StatBlock`：修饰器、结算上下文、属性块。

### 2.2 Domain（领域层）

目录：`scripts/domain/`

按业务拆分子域：
- `ship/`：飞船与船员。
- `grid/`：地块与地块特征。
- `combat/`：怪物与 Boss。
- `game/`：地图与回合状态。

关键类：
- `ShipEntity`、`CrewEntity`、`CrewState`。
- `GridCell`、`TerrainDef`、`GridFeatureEntity`、`ResourceNodeEntity`。
- `MonsterEntity`、`BossEntity`。
- `PlanetMap`、`RoundState`。

### 2.3 Gameplay（编排层）

目录：`scripts/gameplay/`

主要职责：将动作与系统编排为可执行玩法。

关键类：
- `CollectAction`：采集动作。
- `AttackAction`：进攻动作。
- `ActionSystem`：动作执行入口，提供坐标驱动 API。
- `AbilitySystem`：能力访问入口。

### 2.4 Autoload（全局入口）

目录：`scripts/autoload/`

关键类：
- `GameGlobal`：全局对象容器，当前持有 `warship`、`planet`、`round`、`action_system`、`ability_system`。

## 3. 关键设计说明

### 3.1 定义与实体分离

- Definition（Def）只负责静态配置，不承载运行时变化。
- Entity 负责当前状态、当前属性、能力生效与动作响应。

### 3.2 能力系统挂载点

- `EntityDefBase.ability_defs` 保存能力定义资源。
- `GameEntityBase.setup_from_def` 时构建 `AbilityController`。
- 动作结算通过 `actor.collect_modifiers(trigger_id, target, payload)` 注入能力影响。

### 3.3 动作统一流程

动作继承 `GameActionBase` 后遵循：
- `validate`：校验可执行性。
- `build_context`：构造上下文。
- `resolve`：真正执行并返回结果。

## 4. 小地图实现（3x3 / 5x5）

`PlanetMap` 已内置小图能力：

- 预设构建：
  - `build_from_preset(PlanetMap.PRESET_3X3)`
  - `build_from_preset(PlanetMap.PRESET_5X5)`
- 快捷构建：
  - `build_small_map_3x3()`
  - `build_small_map_5x5()`
- 查询：
  - `get_cell(x, y)`
  - `get_neighbors(x, y, include_diagonal)`
  - `get_cells_in_range(center_x, center_y, radius, include_center)`（曼哈顿距离）
  - `for_each_cell(processor)`

## 5. 坐标驱动动作实现

当前动作系统已经支持坐标驱动，不需要手工传 target 对象。

### 5.1 坐标驱动采集

入口：`ActionSystem.execute_collect_at(actor, map, target_x, target_y, extra_payload)`

内部行为：
- `CollectAction` 会从 `payload.map + payload.target_x + payload.target_y` 定位目标格。
- 若 `cell.feature` 是 `ResourceNodeEntity`，执行采集。
- 采集前应用 `before_collect` 修饰器。

### 5.2 坐标驱动攻击

入口：`ActionSystem.execute_attack_at(actor, map, target_x, target_y, extra_payload)`

内部行为：
- `AttackAction` 会从坐标定位目标格。
- 目标优先级：
  - `cell.feature` 本身是战斗实体。
  - `cell.feature.get_combat_target()` 返回战斗实体。
- 攻击前应用 `before_attack` 修饰器。

## 6. 使用示例

### 6.1 初始化 5x5 地图

```gdscript
var map := PlanetMap.new()
var ok := map.build_from_preset(PlanetMap.PRESET_5X5)
if not ok:
	push_error("map preset build failed")
```

### 6.2 坐标采集

```gdscript
var action_system := ActionSystem.new()
var result := action_system.execute_collect_at(ship_entity, map, 1, 2)
if result.success:
	print("collect success: ", result.amount, " at ", result.target_x, ",", result.target_y)
else:
	print("collect failed: ", result.reason)
```

### 6.3 坐标攻击

```gdscript
var action_system := ActionSystem.new()
var result := action_system.execute_attack_at(ship_entity, map, 3, 1)
if result.success:
	print("damage=", result.damage, " target_alive=", result.target_alive)
else:
	print("attack failed: ", result.reason)
```

### 6.4 邻居与范围

```gdscript
var n4 := map.get_neighbors(2, 2)
var n8 := map.get_neighbors(2, 2, true)
var in_range := map.get_cells_in_range(2, 2, 2)
```

## 7. 当前返回值约定

### 7.1 CollectAction

成功返回：
- `success`
- `resource_type`
- `amount`
- `target_x`
- `target_y`
- `context`

失败常见 `reason`：
- `validation_failed`
- `invalid_collect_target`
- `empty_node`

### 7.2 AttackAction

成功返回：
- `success`
- `damage`
- `target_alive`
- `target_x`
- `target_y`
- `context`

失败常见 `reason`：
- `validation_failed`
- `invalid_attack_target`

## 8. 兼容层与迁移建议

旧路径文件中已加入 `LEGACY_UNUSED` 标记，用于后续集中清理。

建议迁移顺序：
- 新功能只写在 `core/base` + `domain` + `gameplay`。
- 旧文件仅保留兼容，不再扩展逻辑。
- 完成资源迁移后，按 `LEGACY_UNUSED` 搜索统一删除兼容层。

## 9. 程序开发约定（建议）

- 动作调用统一走 `ActionSystem`。
- 禁止在 UI 层直接改实体属性，必须通过动作或系统入口。
- 地图边界判断统一走 `PlanetMap`，不要在业务代码里重复坐标校验。
- 新能力统一通过 `AbilityDefBase` 与修饰器实现，不在动作里写硬编码职业判断。

## 10. 相关文档

- `docs/architecture/LEGACY_UNUSED_FILES.md`
- `docs/architecture/SMALL_GRID_3X3_5X5.md`
