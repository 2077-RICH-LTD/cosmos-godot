# 42 个脚本文件完整索引与改进计划

## 核心层 — 12 个文件

### 基础类定义

#### 1. `scripts/core/base/entity_def_base.gd` ⭐
**功能**：所有静态定义的根类（扩展 Resource）

```gdscript
class_name EntityDefBase
extends Resource

@export var definition_id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D
@export var tags: PackedStringArray = PackedStringArray()
@export var base_stats: Dictionary = {}
@export var ability_defs: Array[Resource] = []
```

**关键职责**：
- 存储游戏配置（tags、基础属性、能力定义）
- 提供方便的查询方法（get_stat、has_tag）
- 所有 XxxDef 必须直接或间接继承

**改进**：✅ 设计良好，无需改动

---

#### 2. `scripts/core/base/game_entity_base.gd` ⭐
**功能**：所有运行时实体的根类（扩展 RefCounted）

```gdscript
class_name GameEntityBase
extends RefCounted

var entity_id: String = ""
var definition = null  # ⚠️ 应该加类型：: EntityDefBase
var stat_block = StatBlockScript.new()
var ability_controller = AbilityControllerScript.new(self)

func setup_from_def(p_definition, p_entity_id := "") -> void:
    # ⚠️ p_definition 应该加类型约束
    definition = p_definition
    # ... 初始化逻辑
```

**关键职责**：
- 装配 Def 为运行时实体
- 管理属性系统和能力系统
- 支持属性查询和修饰符收集

**改进**：
```gdscript
# 改进：添加类型约束
func setup_from_def(p_definition: EntityDefBase, p_entity_id := "") -> void:
    # 现在编译器可以检查类型了
```

---

#### 3. `scripts/core/base/ability_def_base.gd`
**功能**：能力的静态定义

```gdscript
class_name AbilityDefBase
extends Resource

@export var ability_id: String = ""
@export var trigger_ids: PackedStringArray = PackedStringArray()
@export var active_states: PackedStringArray = PackedStringArray(["active"])
@export var priority: int = 0
@export var modifier_configs: Array[Dictionary] = []
```

**关键职责**：
- 定义能力的触发条件、优先级、修饰符配置
- build_runtime() 创建运行时代表

**改进**：✅ 设计良好

---

#### 4. `scripts/core/base/ability_runtime_base.gd`
**功能**：能力的运行时代表

```gdscript
class_name AbilityRuntimeBase
extends RefCounted

var definition = null
var owner = null

func is_active(context) -> bool:
    # 检查能力是否可以触发
    # 1. 源禁用?
    # 2. 触发条件不匹配?
    # 3. 实体状态不允许?
    return true

func collect_modifiers(context) -> Array:
    # 返回该能力生成的所有修饰符
```

**关键职责**：
- 检查能力的激活条件
- 生成该能力的修饰符列表

**改进**：✅ 设计良好

---

#### 5. `scripts/core/base/ability_controller.gd`
**功能**：管理单个实体的所有能力

```gdscript
class_name AbilityController
extends RefCounted

var runtimes: Array = []  # AbilityRuntimeBase[]

func build_from_defs(defs: Array) -> void:
    # 从 Def 数组构建运行时能力
    # 并按优先级排序

func collect_modifiers(context) -> Array:
    # 从所有活跃的能力收集修饰符
```

**关键职责**：
- 将 Def 转换为 Runtime
- 支持能力的优先级排序
- 集成修饰符收集

**改进**：✅ 设计良好

---

#### 6. `scripts/core/base/stat_block.gd` ⭐
**功能**：属性计算引擎

```gdscript
class_name StatBlock
extends RefCounted

var base_values: Dictionary = {}      # 基础值
var flat_bonuses: Dictionary = {}     # 平值修饰符
var percent_bonuses: Dictionary = {}  # 百分比修饰符

func get_value(stat_key: String) -> float:
    # 计算：(base + flat) * (1 + percent)
    return (base_value + flat_value) * (1.0 + percent_value)
```

**关键职责**：
- 维护三层数据
- 提供矛盾的计算公式

**改进**：✅ 设计良好，可考虑添加更复杂的计算模式

---

#### 7. `scripts/core/base/modifier.gd`
**功能**：单个属性修饰符

```gdscript
class_name Modifier
extends RefCounted

const MODE_FLAT := "flat"
const MODE_PERCENT := "percent"

var stat_key: String = ""
var mode: String = MODE_FLAT
var value: float = 0.0
var source_id: String = ""

func apply_to(stat_block) -> void:
    if mode == MODE_PERCENT:
        stat_block.add_percent(stat_key, value)
    else:
        stat_block.add_flat(stat_key, value)
```

**关键职责**：
- 表示单个属性变化
- 应用到 StatBlock

**改进**：
```gdscript
# 建议添加：
var condition: Callable = func(_context): return true  # 条件修饰符
var duration: float = -1.0  # -1 表示永久

# 例子：气温 < 0 时生效
modifier.condition = func(context): return context.temperature < 0
```

---

#### 8. `scripts/core/base/effect_context.gd`
**功能**：效果触发上下文

**预期结构**：
```gdscript
class_name EffectContext
extends RefCounted

var trigger_id: String = ""
var caster = null
var target = null
var payload: Dictionary = {}
```

**关键职责**：
- 传递触发上下文
- 支持任意载荷传递

**改进**：✅ 设计良好

---

#### 9. `scripts/core/base/combat_entity_base.gd`
**功能**：战斗单位的基类

```gdscript
class_name CombatEntityBase
extends "res://scripts/core/base/game_entity_base.gd"

var current_health: float = 0.0
var current_shield: float = 0.0

func receive_damage(amount: float) -> float:
    # 计算护盾吸收和伤害
    # 护盾优先吸收
    # 剩余伤害才进入生命值
```

**关键职责**：
- 添加战斗相关属性
- 实现伤害计算

**改进**：✅ 设计良好，可考虑添加伤害类型系统

---

#### 10. `scripts/core/base/combat_entity_def_base.gd`
**功能**：战斗单位的定义基类

**预期结构**：
```gdscript
class_name CombatEntityDefBase
extends "res://scripts/core/base/entity_def_base.gd"

@export var max_health: float = 100.0
@export var shield: float = 0.0
@export var defense: float = 0.0

func setup_default_combat_stats() -> void:
    # 确保基础战斗属性存在
```

**关键职责**：
- 添加战斗属性定义
- 初始化默认值

**改进**：✅ 设计良好

---

#### 11. `scripts/core/base/game_action_base.gd` ⭐
**功能**：所有游戏行动的基类

```gdscript
class_name GameActionBase
extends RefCounted

var action_id: String = ""
var actor = null
var target = null
var payload: Dictionary = {}

func validate() -> bool:
    return actor != null

func execute() -> Dictionary:
    if not validate():
        return {"success": false}
    return resolve(build_context())

func resolve(_context) -> Dictionary:
    return {"success": true}
```

**关键职责**：
- 定义行动执行管道：validate → execute → resolve
- 提供上下文构建

**改进**：
```gdscript
# 添加：
func can_undo() -> bool:
    return false

func undo() -> Dictionary:
    return {"success": false}

# 支持游戏的撤销系统
```

---

## 领域层 — 20 个文件

### 飞船子域（5 个文件）

#### 12. `scripts/domain/ship/ship_def.gd`
**功能**：飞船的静态定义

```gdscript
class_name ShipDef
extends "res://scripts/core/base/combat_entity_def_base.gd"

@export var crew_capacity: int = 3
@export var cargo_capacity: int = 100
@export var gather_range: int = 1
@export var attack_range: int = 1
```

**改进**：✅ 清晰简洁

---

#### 13. `scripts/domain/ship/ship_entity.gd` ⭐
**功能**：飞船的运行时实体

```gdscript
class_name ShipEntity
extends "res://scripts/core/base/combat_entity_base.gd"

var crew_members: Array = []
var cargo: Dictionary = {}

func add_crew(crew) -> bool:
    # 检查容量
    # 检查重复
    # 添加并触发关系回调

func add_resource(resource_key: String, amount: float) -> void:
    cargo[resource_key] = float(cargo.get(resource_key, 0.0)) + amount
```

**关键职责**：
- 管理船员列表
- 管理货物系统

**改进**：
```gdscript
# 添加事件触发
func add_crew(crew) -> bool:
    # ...
    EventBus.crew_added.emit(self, crew)
    return true
```

---

#### 14. `scripts/domain/ship/crew_def.gd`
**功能**：船员的静态定义

**改进**：继承 EntityDefBase，无特殊属性时，✅ 设计良好

---

#### 15. `scripts/domain/ship/crew_entity.gd`
**功能**：船员的运行时实体

**改进**：✅ 设计良好

---

#### 16. `scripts/domain/ship/crew_state.gd`
**功能**：船员的状态管理

**预期结构**：独立的状态机，不继承 GameEntityBase

**改进**：✅ 单一职责

---

### 战斗子域（3 个文件）

#### 17. `scripts/domain/combat/monster_unit_def.gd`
**功能**：怪物单位的定义

```gdscript
class_name MonsterUnitDef
extends "res://scripts/core/base/combat_entity_def_base.gd"

# 可扩展：掉落物、经验值等
```

**改进**：✅ 继承正确

---

#### 18. `scripts/domain/combat/monster_entity.gd`
**功能**：怪物单位的运行时实体

```gdscript
class_name MonsterEntity
extends "res://scripts/core/base/combat_entity_base.gd"

func setup_from_monster_def(p_definition, p_entity_id := ""):
    entity_type = "monster"
    setup_from_combat_def(p_definition, p_entity_id)
```

**改进**：✅ 清晰简洁

---

#### 19. `scripts/domain/combat/boss_entity.gd`
**功能**：首领实体

**改进**：可以扩展 MonsterEntity 并添加专有能力

---

### 游戏主体子域（2 个文件）

#### 20. `scripts/domain/game/planet_map.gd` ⭐
**功能**：行星地图

```gdscript
class_name PlanetMap
extends RefCounted

var width: int = 0
var height: int = 0
var cells: Array = []  # 2D 网格

func build_from_preset(preset: String) -> bool:
    match preset:
        PRESET_3X3:
            build_empty_map(3, 3)
            return true
        PRESET_5X5:
            build_empty_map(5, 5)
            return true
        _:
            return false

func get_neighbors(x: int, y: int, include_diagonal := false) -> Array:
    # 返回邻近单元格

func get_cells_in_range(center_x, center_y, radius) -> Array:
    # 返回范围内单元格（曼哈顿距离）
```

**关键职责**：
- 维护地图几何
- 提供寻路和范围查询

**改进**：
```gdscript
# 建议添加 Def：
class_name PlanetMapState
extends Resource

@export var width: int = 5
@export var height: int = 5
@export var default_terrain: String = "grass"

func create_runtime() -> PlanetMap:
    var map = PlanetMap.new()
    map.build_empty_map(width, height)
    return map
```

---

#### 21. `scripts/domain/game/round_state.gd`
**功能**：回合状态管理

```gdscript
class_name RoundState
extends RefCounted

var index: int = 1
var phase: String = "prepare"

func advance_phase(next_phase: String) -> void:
    phase = next_phase
    # 可以添加信号

func advance_round() -> void:
    index += 1
    phase = "prepare"
    # EventBus.round_advanced.emit(index)
```

**改进**：
```gdscript
# 1. 添加事件
func advance_round() -> void:
    index += 1
    phase = "prepare"
    EventBus.round_advanced.emit(index)

# 2. 创建对应的 Def（用于存档）
```

---

### 网格子域（6 个文件）

#### 22. `scripts/domain/grid/grid_cell.gd`
**功能**：单个网格单元格

```gdscript
class_name GridCell
extends RefCounted

var x: int = 0
var y: int = 0
var terrain_def = null
var feature = null  # GridFeatureEntity
```

**改进**：✅ 设计良好，简洁

---

#### 23. `scripts/domain/grid/grid_feature_entity.gd`
**功能**：网格特征的基类

```gdscript
class_name GridFeatureEntity
extends "res://scripts/core/base/game_entity_base.gd"

var cell = null

func bind_to_cell(p_cell) -> void:
    cell = p_cell
```

**改进**：✅ 清晰

---

#### 24. `scripts/domain/grid/grid_feature_def_base.gd`
**功能**：网格特征的定义基类

**改进**：✅ 继承 EntityDefBase

---

#### 25. `scripts/domain/grid/terrain_def.gd`
**功能**：地形定义

```gdscript
class_name TerrainDef
extends "res://scripts/core/base/entity_def_base.gd"

@export var movement_cost: float = 1.0
@export var is_passable: bool = true
```

**改进**：✅ 设计良好

---

#### 26. `scripts/domain/grid/resource_node_def.gd`
**功能**：资源节点的定义

```gdscript
class_name ResourceNodeDef
extends "res://scripts/core/base/entity_def_base.gd"

@export var resource_type: String = "wood"
@export var base_amount: float = 100.0
@export var regeneration_rate: float = 1.0
```

**改进**：✅ 设计良好

---

#### 27. `scripts/domain/grid/resource_node_entity.gd` ⭐
**功能**：资源节点的运行时实体

```gdscript
class_name ResourceNodeEntity
extends "res://scripts/domain/grid/grid_feature_entity.gd"

var resource_type: String = "resource"
var current_amount: float = 0.0

func setup_from_resource_def(p_definition, p_entity_id := ""):
    entity_type = "resource_node"
    setup_from_def(p_definition, p_entity_id)
    resource_type = p_definition.resource_type
    current_amount = p_definition.base_amount
```

**改进**：
```gdscript
# 添加事件
func deplete() -> void:
    current_amount = 0.0
    EventBus.resource_depleted.emit(self)
```

---

## 游玩系统层 — 5 个文件

#### 28. `scripts/gameplay/systems/action_system.gd` ⭐
**功能**：游戏行动执行引擎

```gdscript
class_name ActionSystem
extends RefCounted

func execute_action(action) -> Dictionary:
    if action == null:
        return {"success": false, "reason": "missing_action"}
    return action.execute()

func execute_collect_at(actor, map, target_x, target_y, extra_payload := {}):
    var payload = extra_payload.duplicate()
    payload["map"] = map
    payload["target_x"] = target_x
    payload["target_y"] = target_y
    var action = CollectActionScript.new("collect_at", actor, null, payload)
    return execute_action(action)
```

**关键职责**：
- 工厂模式创建行动
- 委托执行

**改进**：✅ 设计良好

---

#### 29. `scripts/gameplay/systems/ability_system.gd`
**功能**：能力查询系统

```gdscript
class_name AbilitySystem
extends RefCounted

func collect_entity_modifiers(entity, trigger_id, target = null, payload := {}):
    if entity == null:
        return []
    return entity.collect_modifiers(trigger_id, target, payload)
```

**改进**：✅ 简洁清晰

---

#### 30. `scripts/gameplay/actions/collect_action.gd` ⭐
**功能**：采集行动

```gdscript
class_name CollectAction
extends "res://scripts/core/base/game_action_base.gd"

func validate() -> bool:
    return actor != null and actor.has_method("add_resource") and _resolve_node() != null

func resolve(context) -> Dictionary:
    var node = _resolve_node()
    if node == null:
        return {"success": false, "reason": "invalid_target"}
    
    var amount = node.current_amount
    # 应用修饰符...
    # 转移资源...
    return {"success": true, "amount": amount}
```

**改进**：✅ 设计良好，示例完整

---

#### 31. `scripts/gameplay/actions/attack_action.gd`
**功能**：攻击行动

**改进**：可按 collect_action.gd 的模式补充完整实现

---

## 全局层 — 3 个文件

#### 32. `scripts/autoload/game_global.gd` ⭐
**功能**：全局游戏管理器

```gdscript
extends Node

var warship: ShipEntity
var planet_map: PlanetMap
var round_state: RoundState
var action_system := ActionSystem.new()
var ability_system := AbilitySystem.new()

func _ready():
    round_num = 0
    warship = ShipEntity.new()
    planet_map = PlanetMap.new()
    round_state = RoundState.new()

func start_new_round():
    round_state.advance_round()
    round_num = round_state.index
```

**改进**：✅ 已修复为新架构，设计清晰

---

#### 33. `scripts/autoload/event_bus.gd`
**功能**：全局事件总线

```gdscript
extends Node

signal start_new_game
signal hero_choice_finished
# ⚠️ 问题：这些信号已声明但未使用
```

**改进**（高优先级）：
```gdscript
# 1. 补充信号发射：
func emit_hero_choice_finished():
    hero_choice_finished.emit()

# 2. 添加更多信号：
signal round_advanced(round: int)
signal resource_collected(type: String, amount: float)
signal ship_damaged(amount: float)
```

---

#### 34. `scripts/event_bus.gd`（遗留）
**功能**：旧位置的事件总线

**状态**：❌ 应该删除（已有 scripts/autoload/event_bus.gd）

---

## UI 层 — 6 个文件

#### 35. `scripts/ui/hero_choice_panel.gd` 🔴
**功能**：英雄选择面板

```gdscript
@export var hero_database: HeroDatabase  # ❌ HeroDatabase 不存在！
@export var choice_widget: PackedScene
@export var choice_num: int

func load_choices():
    for i in range(choice_num):
        var choice = choice_widget.instantiate()
        var hero = hero_database.heros.pick_random()  # ❌ 编译错误
        choice.set_hero(hero)
```

**问题**：引用已删除的 HeroDatabase 类

**紧急修复**（高优先级）：
```gdscript
# 方案 A：使用资源数组
@export var hero_defs: Array[Resource]

func load_choices():
    for i in range(choice_num):
        var choice = choice_widget.instantiate()
        var hero_def = hero_defs.pick_random()
        choice.set_hero(hero_def)
        hcontainer.add_child(choice)
```

---

#### 36. `scripts/ui/hero_choice.gd`
**功能**：单个英雄选择项

**改进**：添加类型约束

```gdscript
func set_hero(p_hero_def: EntityDefBase):
    # 显示英雄信息
```

---

#### 37. `scripts/ui/grid_element.gd`
**功能**：网格单元格的表现

**改进**：与 GridCell 和 GridFeatureEntity 同步

---

#### 38. `scripts/ui/grid_refresh.gd`
**功能**：网格视图刷新逻辑

**改进**：添加事件监听来驱动刷新

```gdscript
func _ready():
    EventBus.round_advanced.connect(_on_round_advanced)
    EventBus.resource_collected.connect(_on_resource_collected)

func _on_round_advanced(round: int):
    refresh_grid_view()
```

---

#### 39. `scripts/ui/page_container.gd`
**功能**：页面容器

**改进**：✅ 通常是 Godot 节点树布局，无需大改

---

#### 40. `scripts/ui/button_siangal.gd`
**功能**：按钮信号管理

**改进**：✅ 清晰

---

## 数据定义层 — 2 个文件

#### 41. `scripts/data/planet_def.gd`
**功能**：行星生成配置

```gdscript
class_name PlanetDef
extends Resource

@export var land_spawner: Array[SpawnerDef]
@export var land_weight: int
@export var monster_spawner: SpawnerDef
@export var monster_weight: int
```

**改进**：✅ 设计清晰

---

#### 42. `scripts/data/spawner_def.gd`
**功能**：通用生成器配置

```gdscript
class_name SpawnerDef
extends Resource

@export var weight: int
@export var res: Resource
```

**改进**：✅ 通用设计良好

---

## 改进优先级总结

### 🔴 高优先级（本周内）

| # | 文件 | 问题 | 修复 |
|----|------|------|------|
| 1 | hero_choice_panel.gd | HeroDatabase 引用错误 | 改用资源数组 |
| 2 | event_bus.gd | 信号未使用 | 补充发射点 |
| 3 | game_entity_base.gd | 参数无类型约束 | 添加 `: EntityDefBase` |

### 🟠 中优先级（本月内）

| # | 文件 | 问题 | 修复 |
|----|------|------|------|
| 4 | planet_map.gd | 无 Def 配置 | 创建 PlanetMapState |
| 5 | modifier.gd | 缺少条件修饰符 | 添加 condition 字段 |
| 6 | game_action_base.gd | 缺少撤销支持 | 添加 undo() 方法 |

### 🟡 低优先级（长期）

| # | 文件 | 问题 | 修复 |
|----|------|------|------|
| 7 | (所有) | 缺少文档注释 | 添加 docstring |
| 8 | (所有) | 缺少单元测试 | 编写测试用例 |
| 9 | resource_node_entity.gd | 缺少事件 | 添加事件通知 |

---

## 设计总体评价

| 指标 | 评分 | 备注 |
|------|------|------|
| **架构清晰度** | 9/10 | 分层逻辑清晰，依赖方向单向 |
| **代码复用性** | 8/10 | Def/Entity 模式支持重用，但缺少策略模式 |
| **可扩展性** | 8/10 | 新增模块易集成，但需要更多设计指南 |
| **类型安全** | 6/10 | GDScript 弱类型，参数约束不足 |
| **完整性** | 7/10 | 核心系统完整，但缺少序列化/存档 |
| **当前稳定性** | 6/10 | UI 层有编译错误，需立即修复 |
| **文档质量** | 4/10 | 本指南后将提升 |

---

## 接下来的行动

### 第 1 天
- [ ] 修复 hero_choice_panel.gd 的 HeroDatabase 引用
- [ ] 补充 event_bus.gd 的信号发射

### 第 2-3 天
- [ ] 进行全量编译检查，验证无错误
- [ ] 添加参数类型约束

### 第 1 周
- [ ] 设计序列化系统
- [ ] 为 PlanetMap/RoundState 创建 Def

### 第 2 周
- [ ] 编写单元测试
- [ ] 编写更多文档示例

