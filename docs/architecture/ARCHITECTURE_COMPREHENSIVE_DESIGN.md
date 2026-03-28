# Cosmos 项目架构设计完整指南

## 目录
1. [架构总览](#架构总览)
2. [分层设计](#分层设计)
3. [核心层详解](#核心层详解)
4. [领域层详解](#领域层详解)
5. [游玩系统层](#游玩系统层)
6. [UI 层](#ui-层)
7. [全局入口](#全局入口)
8. [设计合理性评估](#设计合理性评估)
9. [常见用法示例](#常见用法示例)
10. [当前问题与改进建议](#当前问题与改进建议)

---

## 架构总览

### 整体分层图

```
┌─────────────────────────────────────────────┐
│         UI 层 (scripts/ui/)                 │
│    Panel / Widget / Button Controllers      │
└──────────────┬──────────────────────────────┘
               │
┌──────────────┴──────────────────────────────┐
│   游玩系统层 (scripts/gameplay/)            │
│  Actions、Systems (Action、Ability)        │
└──────────────┬──────────────────────────────┘
               │
┌──────────────┴──────────────────────────────┐
│      领域层 (scripts/domain/)               │
│ Ship、Combat、Grid、Game 业务实体           │
│ 包含 Entity（运行时）和 Def（静态定义）    │
└──────────────┬──────────────────────────────┘
               │
┌──────────────┴──────────────────────────────┐
│      核心层 (scripts/core/base/)            │
│  抽象基类、通用组件、系统接口               │
│  EntityDefBase → EntityDef               │
│  GameEntityBase → CombatEntityBase → XxxEntity  │
│  Ability系统（Def→Runtime→Modifier）       │
│  StatBlock（属性计算）、Modifier（修饰符）  │
└─────────────────────────────────────────────┘
               ↑
    ┌──────────┴────────────┐
    │                       │
┌───┴────────┐   ┌─────────┴──────┐
│ Autoload   │   │  Data 定义     │
│ 全局入口   │   │ (scripts/data/)│
└────────────┘   └────────────────┘
```

### 42 个文件分类统计

| 层级 | 目录 | 数量 | 职责 |
|------|------|------|------|
| 核心 | scripts/core/base/ | 12 | 抽象、基类、通用组件 |
| 领域 | scripts/domain/ | 20 | 业务实体、定义 |
| 游玩 | scripts/gameplay/ | 5 | 行动系统、能力系统 |
| 全局 | scripts/autoload/ | 2 | 事件总线、全局管理 |
| UI | scripts/ui/ | 6 | 用户界面、交互 |
| 数据 | scripts/data/ | 2 | 资源定义（行星、生成器） |
| 遗留 | scripts/ | 1 | event_bus.gd（已移至autoload） |
| **总计** | **42** | **48** | |

---

## 分层设计

### 1. 核心层 (Core Base Layer)

位置：`scripts/core/base/`

**职责**：
- 定义所有系统的抽象接口与基类
- 提供通用的组件与算法
- 建立 Def ↔ Entity 的标准模式
- 实现属性系统与修饰符系统

#### 文件清单

| 文件 | 作用 | 关键方法/属性 |
|------|------|-----------|
| **entity_def_base.gd** | 所有静态定义的根类（Resource） | `get_ability_defs()`, `get_stat()`, `has_tag()` |
| **game_entity_base.gd** | 所有运行时实体的根类（RefCounted） | `setup_from_def()`, `collect_modifiers()`, `rebuild_runtime_stats()` |
| **ability_def_base.gd** | 能力静态定义 | `build_runtime()` |
| **ability_runtime_base.gd** | 能力运行时代表 | `is_active()`, `collect_modifiers()` |
| **ability_controller.gd** | 管理实体的所有能力 | `build_from_defs()`, `collect_modifiers()` |
| **stat_block.gd** | 属性计算（基础+浮点+百分比） | `get_value()`, `add_flat()`, `add_percent()` |
| **modifier.gd** | 单个属性修饰符 | `apply_to()` |
| **effect_context.gd** | 效果触发上下文 | 记录触发ID、触发者、目标、载荷 |
| **combat_entity_base.gd** | 战斗单位基类 | `setup_from_combat_def()`, `receive_damage()`, `is_alive()` |
| **combat_entity_def_base.gd** | 战斗单位定义基类 | 包含生命、护盾、防御等基础战斗属性 |
| **game_action_base.gd** | 游戏行动基类 | `validate()`, `execute()`, `resolve()` |

#### 关键设计

**Def ↔ Entity 生命周期**:

```
EntityDefBase (Resource, 静态蓝图)
    ↓ 序列化存储于 .tres 文件
    ↓ 游戏运行时加载
    ↓ setup_from_def(def_instance)
GameEntityBase (RefCounted, 运行时实体)
    ├─ 复制 def 中的 tags、base_stats
    ├─ 构建 StatBlock（属性计算器）
    ├─ 构建 AbilityController（能力管理）
    └─ 保持对 definition 的引用
```

**属性计算管道**:

```
StatBlock 维护三层数据：
  1. base_values ← 从 Def.base_stats 加载
  2. flat_bonuses ← Modifier 添加绝对值
  3. percent_bonuses ← Modifier 添加百分比

get_value(stat_key):
    base = base_values[stat_key]
    flat = flat_bonuses.get(stat_key, 0)
    percent = percent_bonuses.get(stat_key, 0)
    return (base + flat) * (1 + percent)
```

**能力系统管道**:

```
AbilityDefBase[] (定义数组，存在 Def 中)
    ↓ 游戏加载后 setup_from_def()
AbilityRuntimeBase[] (运行时能力，存在 Entity.ability_controller 中)
    ↓ 当 context 触发时 collect_modifiers(context)
Modifier[] (生成的修饰符)
    ↓ 应用到 StatBlock
StatBlock 中的属性被重新计算
```

---

### 2. 领域层 (Domain Layer)

位置：`scripts/domain/`

**职责**：
- 实现具体的业务逻辑与实体
- 依赖核心层提供的基类与接口
- 分为 4 个子域：Ship（飞船）、Combat（战斗）、Game（游戏主体）、Grid（网格）

#### 2.1 飞船子域 (Ship)

**文件**：

| 文件 | 作用 |
|------|------|
| **ship_def.gd** | 飞船蓝图（扩展 CombatEntityDefBase） |
| **ship_entity.gd** | 飞船运行时实体（扩展 CombatEntityBase） |
| **crew_def.gd** | 船员蓝图（扩展 EntityDefBase） |
| **crew_entity.gd** | 船员运行时实体（扩展 GameEntityBase） |
| **crew_state.gd** | 船员状态（独立状态机） |

**职责关系**：

```
ShipDef (Def)
  @export var crew_capacity: int
  @export var cargo_capacity: int
  @export var gather_range: int
  @export var attack_range: int
    ↓ Extends CombatEntityDefBase
    ├─ max_health
    ├─ shield
    ├─ ability_defs[]
    └─ base_stats{}

ShipEntity (Entity)
  var crew_members: Array  ← 加载的船员实例
  var cargo: Dictionary    ← 收集的资源
  func add_crew(crew) → 回收池模式
  func add_resource(type, amount)
```

#### 2.2 战斗子域 (Combat)

**文件**：

| 文件 | 作用 |
|------|------|
| **monster_unit_def.gd** | 怪物蓝图（扩展 CombatEntityDefBase） |
| **monster_entity.gd** | 怪物运行时实体（扩展 CombatEntityBase） |
| **boss_entity.gd** | 首领实体（可能扩展 MonsterEntity） |

**职责**：简单的战斗单位，无船员/资源管理

#### 2.3 游戏主体子域 (Game)

**文件**：

| 文件 | 作用 |
|------|------|
| **planet_map.gd** | 行星地图（无 Def，纯运行时数据结构） |
| **round_state.gd** | 回合状态（无 Def，纯运行时状态机） |

**职责**：

```
PlanetMap
  - 维护网络地图的几何形状（3x3、5x5）
  - 提供寻路 API：get_cell(), get_neighbors(), get_cells_in_range()
  - 用于查询和修改地图

RoundState
  - 维护游戏的时间轴（当前回合数、阶段）
  - 响应 advance_round()、advance_phase() 事件
  - 存储于 GameGlobal.round_state
```

#### 2.4 网格子域 (Grid)

**文件**：

| 文件 | 作用 |
|------|------|
| **grid_cell.gd** | 单个网格单元格 |
| **terrain_def.gd** | 地形蓝图（扩展 EntityDefBase） |
| **grid_feature_entity.gd** | 网格特征的基类（扩展 GameEntityBase） |
| **grid_feature_def_base.gd** | 网格特征的 Def 基类 |
| **resource_node_def.gd** | 资源节点蓝图（如木头节点、水节点） |
| **resource_node_entity.gd** | 资源节点实体（扩展 GridFeatureEntity） |

**职责**：

```
GridCell
  var x, y          ← 坐标
  var terrain_def   ← 地形类型（可选）
  var feature       ← 该格子上的特征（资源节点、障碍等）

ResourceNodeEntity
  var resource_type: String  ← "wood" / "water" / "oil"
  var current_amount: float  ← 可收集量
  ↙ 地形 / 资源为无生命物体，继承 GridFeatureEntity
    而不是 CombatEntityBase（因为无战斗属性）
```

---

### 3. 游玩系统层 (Gameplay Layer)

位置：`scripts/gameplay/`

**职责**：
- 协调领域层的各个实体
- 实现游戏的高层流程（行动执行、能力触发、资源采集）
- 充当逻辑系统与表现层的桥梁

#### 3.1 系统 (Systems)

**文件**：

| 文件 | 作用 |
|------|------|
| **action_system.gd** | 行动执行引擎 |
| **ability_system.gd** | 能力查询系统（通常与能力控制器一起使用） |

**职责**：

```
ActionSystem
  - 接收游戏行动请求
  - 构建行动对象
  - 执行并返回结果
  
示例：
  action_system.execute_collect_at(ship, planet_map, x, y)
  返回: {"success": true, "resource_type": "wood", "amount": 10}

AbilitySystem
  - 查询实体的所有能力修饰符
  - 在特定触发条件下收集修饰符
  
示例：
  ability_system.collect_entity_modifiers(ship, "before_attack", target)
  返回: [Modifier, Modifier, ...] 按优先级排序
```

#### 3.2 行动 (Actions)

**文件**：

| 文件 | 作用 |
|------|------|
| **collect_action.gd** | 采集行动（扩展 GameActionBase） |
| **attack_action.gd** | 攻击行动（扩展 GameActionBase） |

**职责**：

```
CollectAction
  validate():
    ✓ actor 拥有 add_resource() 方法
    ✓ 目标位置存在资源节点
    ✓ 资源节点尚未枯竭
  
  resolve(context):
    1. 查询行动者的修饰符 ("before_collect")
    2. 计算最终采集量 = base * (1 + 修饰符百分比) + 修饰符平值
    3. 将资源添加到行动者
    4. 扣除资源节点
    5. 返回成功结果

示例流程：
  ship.能力_采集加成 = Modifier("collect_amount", "percent", 0.5)
                       ↓ 采集20个果实 → 30个
```

---

### 4. 全局入口 (Autoload & Global)

位置：`scripts/autoload/` 和 `scripts/`

**文件**：

| 文件 | 作用 |
|------|------|
| **game_global.gd** | 全局游戏管理器（Autoload Node） |
| **event_bus.gd** | 全局事件总线（Autoload Node） |

#### GameGlobal

```gdscript
extends Node

var warship: ShipEntity          ← 玩家飞船实例
var planet_map: PlanetMap       ← 当前地图
var round_state: RoundState     ← 回合管理
var action_system := ActionSystem.new()
var ability_system := AbilitySystem.new()

func _ready():
  warship = ShipEntity.new()
  planet_map = PlanetMap.new()
  round_state = RoundState.new()
  # 初始化完成，游戏逻辑可以开始
```

#### EventBus

```gdscript
extends Node

signal start_new_game
signal hero_choice_finished
# 更多信号待补充
```

---

### 5. 数据定义层 (Data)

位置：`scripts/data/`

**文件**：

| 文件 | 作用 |
|------|------|
| **planet_def.gd** | 行星配置（资源生成配置） |
| **spawner_def.gd** | 生成器配置（通用生成配置） |

```gdscript
class_name PlanetDef
extends Resource

@export var land_spawner: Array[SpawnerDef]  ← 地形生成配置
@export var land_weight: int                 ← 权重
@export var monster_spawner: SpawnerDef      ← 怪物生成配置
@export var monster_weight: int
```

---

### 6. UI 层

位置：`scripts/ui/`

**文件**：

| 文件 | 作用 |
|------|------|
| **hero_choice_panel.gd** | 英雄选择面板 |
| **hero_choice.gd** | 单个英雄选择项 |
| **grid_element.gd** | 网格单元格的表现 |
| **grid_refresh.gd** | 网格视图刷新逻辑 |
| **page_container.gd** | 页面容器 |
| **button_siangal.gd** | 按钮信号管理 |

**关键问题**：`hero_choice_panel.gd` 还在引用已删除的 `HeroDatabase` 类（见问题分析）

---

## 核心层详解

### Def Base 类族

```
EntityDefBase (Resource)
│
├─ CombatEntityDefBase
│  ├─ ShipDef
│  └─ MonsterUnitDef
│
└─ GridFeatureDefBase
   ├─ TerrainDef
   └─ ResourceNodeDef
```

### Entity Base 类族

```
GameEntityBase (RefCounted)
│
├─ CombatEntityBase
│  ├─ ShipEntity
│  └─ MonsterEntity
│
└─ GridFeatureEntity
   ├─ ResourceNodeEntity
   └─ TerrainEntity
```

### 通用构建模式

所有 Entity 都使用 `setup_from_def()`:

```gdscript
# EntityDefBase 中的定义
@export var definition_id: String
@export var display_name: String
@export var tags: PackedStringArray
@export var base_stats: Dictionary
@export var ability_defs: Array[Resource]

# GameEntityBase 中的加载
func setup_from_def(p_definition, p_entity_id := ""):
    definition = p_definition
    entity_id = p_entity_id
    tags = p_definition.tags.duplicate()  ← 复制标签
    stat_block.load_from_dictionary(p_definition.base_stats)  ← 加载属性
    ability_controller.build_from_defs(p_definition.get_ability_defs())  ← 构建能力
```

---

## 常见用法示例

### 示例 1：创建并初始化飞船

```gdscript
# 1. 加载飞船蓝图（.tres 资源）
var ship_def = load("res://assets/data/hero/ship_standard.tres")

# 2. 创建运行时实体
var ship = ShipEntity.new()
ship.setup_from_ship_def(ship_def, "ship_001")

# 3. 查询飞船属性
var max_hp = ship.stat_block.get_value("max_health")
var crew_cap = ship.crew_capacity
```

### 示例 2：应用能力修饰符

```gdscript
# 飞船拥有一个"采集加成"能力
# 该能力定义了 modifier:
#   stat_key: "collect_amount"
#   mode: "percent"
#   value: 0.5

# 执行采集时：
var result = GameGlobal.action_system.execute_collect_at(
    ship,
    GameGlobal.planet_map,
    3, 4,
    {}
)

# 内部过程：
# 1. CollectAction 收集修饰符：
#    modifiers = ship.collect_modifiers("before_collect", target, {})
# 2. 应用修饰符：
#    final_amount = 20 * (1 + 0.5) = 30
# 3. 返回结果
print(result)  # {"success": true, "amount": 30}
```

### 示例 3：属性计算

```gdscript
# 飞船基础属性
ship.stat_block.base_values = {"max_health": 100, "defense": 5}

# 添加平值修饰符：+20 HP
ship.stat_block.add_flat("max_health", 20)

# 添加百分比修饰符：+10%
ship.stat_block.add_percent("max_health", 0.1)

# 最终计算：
var final_hp = ship.stat_block.get_value("max_health")
# = (100 + 20) * (1 + 0.1) = 132
```

### 示例 4：网格操作

```gdscript
var map = PlanetMap.new()
map.build_from_preset(PlanetMap.PRESET_5X5)

# 获取单个单元格
var cell = map.get_cell(2, 3)

# 获取邻近单元格
var neighbors = map.get_neighbors(2, 3, include_diagonal=true)

# 获取范围内单元格（X形）
var range_cells = map.get_cells_in_range(2, 3, radius=2, include_center=false)

# 遍历所有单元格
map.for_each_cell(func(cell):
    if cell.feature != null:
        # 处理该单元格的特征
        pass
)
```

### 示例 5：行动与决议

```gdscript
# 创建行动
var action = CollectAction.new("collect", ship, null, {
    "map": GameGlobal.planet_map,
    "target_x": 2,
    "target_y": 3
})

# 验证
if not action.validate():
    print("行动无效")
    return

# 执行
var result = action.execute()
if result["success"]:
    print("采集成功，获得", result["amount"], result["resource_type"])
else:
    print("采集失败：", result["reason"])
```

### 示例 6：使用 GameSessionDef 启动一局游戏

```gdscript
# 1. 创建一个 GameSessionDef 资源并配置：
#    - ship_def
#    - map_preset = "5x5"
#    - start_round_index = 1

# 2. 启动一局新游戏
var session_def = preload("res://assets/data/game/default_session.tres")
GameGlobal.start_new_game(session_def)

# 3. 访问当前会话中的对象
var ship = GameGlobal.get_warship()
var map = GameGlobal.get_planet_map()
var round_state = GameGlobal.get_round_state()

# 4. 推进回合
GameGlobal.start_new_round()
print(GameGlobal.get_round_state().index)
```

这套模式的意义是：`GameGlobal` 只负责应用级入口，而一局游戏里的运行时对象都由 `GameSession` 管理。

---

## 设计合理性评估

### ✅ 优点

#### 1. **清晰的分层架构**
- **核心层**提供抽象与重用机制
- **领域层**实现具体业务逻辑
- **系统层**协调高层流程
- **UI 层**与逻辑解耦

**评分：9/10** - 层级划分明确，依赖方向单向（上层依赖下层）

#### 2. **通用的 Def ↔ Entity 模式**
- 所有数据实体遵循相同生命周期
- 蓝图和运行时分离，便于序列化与版控
- 支持热重载与配置管理

**评分：9/10** - 模式一致，易于理解和扩展

#### 3. **属性系统的可配置性**
- StatBlock 支持多层修饰符（平值、百分比）
- 修饰符优先级排序，结果可预测
- 支持动态属性增删

**评分：8/10** - 足够灵活，但缺少条件修饰符（示例：气温 < 0 时才生效）

#### 4. **能力系统的可扩展性**
- AbilityDef 只定义配置，runtime 负责计算
- 支持多个能力叠加
- 触发条件灵活（基于 context.trigger_id）

**评分：8/10** - 设计良好，但缺少撤销/冲突检查机制

#### 5. **行动系统的开闭原则**
- GameActionBase 为新行动提供扩展点
- validate() → execute() → resolve() 的管道清晰
- payload 支持任意上下文传递

**评分：9/10** - 易于扩展新行动类型

### ⚠️ 当前问题

#### 问题 1：UI 层与逻辑层耦合
**现象**：`hero_choice_panel.gd` 引用已删除的 `HeroDatabase`

```gdscript
@export var hero_database: HeroDatabase  ← ❌ HeroDatabase 不复存在
var hero = hero_database.heros.pick_random()
```

**影响**：编译错误，功能立即崩溃

**建议修复**：
1. 创建新的 Hero 数据结构或使用 Def 系统
2. 将数据查询移至 domain 层
3. UI 层只负责展示

---

#### 问题 2：Event Bus 信号未使用
**现象**：

```gdscript
# scripts/autoload/event_bus.gd
signal start_new_game   ← 声明但未发射/监听
signal hero_choice_finished
```

**编译警告**：`UNUSED_SIGNAL`

**建议**：
1. 补充信号发射点
2. 或删除未使用的信号

---

#### 问题 3：游戏主体对象缺失 Def
**现象**：`PlanetMap` 和 `RoundState` 没有对应的 Def

```gdscript
class_name PlanetMap  # 纯运行时
extends RefCounted

# 无 Def 配置，硬编码 3x3/5x5
```

**问题**：
- 无法序列化保存/加载游戏状态
- 无法在编辑器中配置

**建议**：
1. 为 `PlanetMap` 创建 `PlanetMapState` 存档结构
2. 为 `RoundState` 创建对应的保存机制

---

#### 问题 4：缺少类型检查机制
**现象**：`setup_from_def()` 接受无类型参数

```gdscript
func setup_from_def(p_definition, p_entity_id := "") -> void:
    # p_definition 可以是任何类型，无编译期检查
    definition = p_definition
```

**风险**：传错 Def 类型导致运行时错误

**建议**：使用参数类型约束

```gdscript
func setup_from_def(p_definition: EntityDefBase, p_entity_id := "") -> void:
    # 编译期检查
```

---

#### 问题 5：遗留的 event_bus.gd 文件
**现象**：`scripts/event_bus.gd` 与 `scripts/autoload/event_bus.gd` 两个文件

**建议**：已在收尾清理中删除

---

### 📊 总体评分

| 维度 | 评分 | 备注 |
|------|------|------|
| **架构层次感** | 9/10 | 分层清晰，依赖明确 |
| **扩展性** | 8/10 | 核心层抽象好，但缺少某些机制 |
| **类型安全** | 6/10 | 缺少参数类型约束（GDScript 弱类型） |
| **文档完整性** | 5/10 | 示例与注释不足 |
| **状态管理** | 6/10 | 缺少序列化/存档机制 |
| **总体** | **7.2/10** | 可用，需要改进 |

---

## 当前问题与改进建议

### 高优先级

#### 1. 修复 UI 层 HeroDatabase 引用

**文件**：[scripts/ui/hero_choice_panel.gd](../../scripts/ui/hero_choice_panel.gd)

**修复方案**：
```gdscript
# 旧（错误）
@export var hero_database: HeroDatabase
var hero = hero_database.heros.pick_random()

# 新（推荐）
@export var hero_defs: Array[Resource]  ← 直接导入 Hero Def 数组

func load_choices():
    for i in range(choice_num):
        var choice = choice_widget.instantiate()
        var hero_def = hero_defs.pick_random()
        choice.set_hero(hero_def)
        hcontainer.add_child(choice)
```

#### 2. 补充 Event Bus 信号使用

**文件**：[scripts/autoload/event_bus.gd](../../scripts/autoload/event_bus.gd)

**修复方案**：
```gdscript
extends Node

signal start_new_game
signal hero_choice_finished
signal round_advanced(round_number: int)
signal resource_collected(resource_type: String, amount: float)

func emit_start_new_game():
    start_new_game.emit()

func emit_hero_choice_finished():
    hero_choice_finished.emit()
```

---

### 中优先级

#### 3. 为游戏主体对象添加 Def

**建议创建**：`scripts/data/planet_map_state.gd`

```gdscript
extends Resource
class_name PlanetMapState

@export var width: int = 5
@export var height: int = 5
@export var default_terrain: String = "grass"

func create_runtime() -> PlanetMap:
    var map = PlanetMap.new()
    map.build_empty_map(width, height)
    return map
```

使用：
```gdscript
var map_state = load("res://assets/data/map/level_1.tres")
GameGlobal.planet_map = map_state.create_runtime()
```

#### 4. 添加参数类型约束

**修改**：所有 `setup_from_def()` 方法

```gdscript
# 之前
func setup_from_def(p_definition, p_entity_id := ""):

# 之后（启用 GDScript strict 模式）
func setup_from_def(p_definition: EntityDefBase, p_entity_id := "") -> void:
```

---

### 低优先级

#### 5. 添加序列化支持

**建议创建**：`scripts/core/save/serializer.gd`

```gdscript
extends RefCounted
class_name GameSerializer

func save_game(path: String) -> bool:
    var save_data = {
        "round": GameGlobal.round_state.index,
        "ship": serialize_entity(GameGlobal.warship),
        "map": serialize_map(GameGlobal.planet_map),
    }
    var result = ResourceSaver.save(save_data, path)
    return result == OK

func load_game(path: String) -> bool:
    var save_data = ResourceLoader.load(path)
    # 恢复数据...
    return true
```

#### 6. 补充更多 UI 绑定示例

**建议**：在每个 UI 文件的注释中添加使用示例

```gdscript
# scripts/ui/hero_choice_panel.gd
# 示例：
#   func _on_hero_selected(hero_def: EntityDefBase):
#       EventBus.hero_choice_finished.emit()
#       GameGlobal.warship.selected_hero = hero_def
```

---

## 总结

### Cosmos 项目的架构核心特点

| 特性 | 体现 |
|------|------|
| **泛型性** | Def/Entity 模式适用所有业务对象 |
| **组合性** | 能力、修饰符、属性完全独立 |
| **可配置性** | 所有游戏逻辑参数化为 Resource |
| **可追踪性** | Context、Modifier、Event 便于调试 |

### 设计评价

✅ **架构思想**: 采用分层 + 领域驱动设计，符合现代游戏开发范式

✅ **代码风格**: 遵循 Godot 4 最佳实践，类型明确、方法清晰

✅ **扩展潜力**: 新增功能模块（如任务系统、成就系统）可低成本集成

⚠️ **当前状态**: 部分 UI 层引用已删除的类，需要立即修复

⚠️ **完整性**: 缺少序列化、存档、编辑器工具支持

### 建议优化顺序

1. **即刻**：修复 `hero_choice_panel.gd` 引用错误
2. **本周**：补充 EventBus 信号使用、添加参数类型约束
3. **下周**：设计序列化系统、为 PlanetMap/RoundState 添加 Def
4. **后续**：编写单元测试、补充编辑器扩展

