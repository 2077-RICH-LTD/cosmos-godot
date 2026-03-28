# Cosmos 架构速查表

## 快速导航

### 按技能快查

| 我想... | 查看文件 | 关键类 |
|--------|--------|--------|
| 创建一个新的实体类型 | scripts/core/base/ | EntityDefBase → GameEntityBase |
| 添加属性修饰符 | scripts/core/base/modifier.gd | Modifier, StatBlock |
| 定义新的行动 | scripts/gameplay/actions/ | GameActionBase |
| 操作网格地图 | scripts/domain/grid/ | PlanetMap, GridCell |
| 管理游戏全局状态 | scripts/autoload/game_global.gd | GameGlobal |
| 编写 UI 界面 | scripts/ui/ | 继承 Control |

---

## 42 个文件一览

### 核心层 (12 files)
```
scripts/core/base/
├── entity_def_base.gd ........................ 所有 Def 的根
├── game_entity_base.gd ....................... 所有 Entity 的根
├── combat_entity_base.gd ..................... 战斗单位基类
├── combat_entity_def_base.gd ................. 战斗单位定义基类
├── ability_def_base.gd ....................... 能力定义
├── ability_runtime_base.gd ................... 能力运行时
├── ability_controller.gd ..................... 能力管理器
├── stat_block.gd ............................. 属性计算
├── modifier.gd ............................... 属性修饰符
├── effect_context.gd ......................... 效果上下文
├── game_action_base.gd ....................... 行动基类
└── (其他基础类)
```

### 领域层 (20 files)

#### 飞船子域 (5 files)
```
scripts/domain/ship/
├── ship_def.gd
├── ship_entity.gd
├── crew_def.gd
├── crew_entity.gd
└── crew_state.gd
```

#### 战斗子域 (3 files)
```
scripts/domain/combat/
├── monster_unit_def.gd
├── monster_entity.gd
└── boss_entity.gd
```

#### 游戏子域 (2 files)
```
scripts/domain/game/
├── planet_map.gd
└── round_state.gd
```

#### 网格子域 (6 files)
```
scripts/domain/grid/
├── grid_cell.gd
├── grid_feature_entity.gd
├── grid_feature_def_base.gd
├── terrain_def.gd
├── resource_node_def.gd
└── resource_node_entity.gd
```

### 游玩系统层 (5 files)
```
scripts/gameplay/
├── systems/
│   ├── action_system.gd ..................... 行动执行
│   └── ability_system.gd .................... 能力查询
└── actions/
    ├── collect_action.gd .................... 采集行动
    └── attack_action.gd ..................... 攻击行动
```

### 全局层 (2 files)
```
scripts/autoload/
├── game_global.gd ........................... 全局游戏管理器
└── event_bus.gd ............................. 事件总线
```

### UI 层 (6 files)
```
scripts/ui/
├── hero_choice_panel.gd ..................... ❌ 有问题（引用 HeroDatabase）
├── hero_choice.gd
├── grid_element.gd
├── grid_refresh.gd
├── page_container.gd
└── button_siangal.gd
```

### 数据层 (2 files)
```
scripts/data/
├── planet_def.gd ............................ 行星配置
└── spawner_def.gd ........................... 生成器配置
```

### 遗留 (1 file)
```
scripts/
└── event_bus.gd ............................. ⚠️ 已重复（应使用 autoload 版本）
```

---

## 常用调用模式

### 模式 A：创建并初始化实体

```gdscript
# 加载 Def
var def = load("res://path/to/entity.tres")

# 创建实体
var entity = XxxEntity.new()
entity.setup_from_xxx_def(def, "unique_id")

# 使用
entity.stat_block.get_value("stat_name")
```

### 模式 B：执行行动

```gdscript
var result = GameGlobal.action_system.execute_collect_at(
    GameGlobal.warship,
    GameGlobal.planet_map,
    x, y
)

if result["success"]:
    print("采集", result["amount"], result["resource_type"])
```

### 模式 C：查询属性修饰符

```gdscript
var context = build_effect_context("trigger_name", target, payload)
var modifiers = entity.collect_modifiers("trigger_name", target, payload)

for mod in modifiers:
    mod.apply_to(entity.stat_block)
```

### 模式 D：网格操作

```gdscript
var map = GameGlobal.planet_map

# 获取单元格
var cell = map.get_cell(x, y)

# 获取邻近
var neighbors = map.get_neighbors(x, y, include_diagonal=true)

# 范围查询
var targets = map.get_cells_in_range(x, y, radius=2)
```

---

## 设计原则

### 原则 1：Def ↔ Entity 分离
- **Def** = 静态蓝图（Resource，可序列化）
- **Entity** = 运行时实体（RefCounted，动态创建）
- 一个 Def 可以创建多个 Entity 实例

### 原则 2：单向依赖
```
UI Layer
  ↓ (依赖)
Gameplay Layer
  ↓ (依赖)
Domain Layer
  ↓ (依赖)
Core Base Layer
```

### 原则 3：上下文传播
- 所有行动/能力通过 Context 和 Payload 传递状态
- 避免全局变量污染

### 原则 4：修饰符合成
- 所有属性变化都通过 Modifier
- ModifierList 支持任意组合

---

## 常见错误

### ❌ 错误 1：跨越层界

```gdscript
# 错误：UI 直接访问 Entity
if Input.is_action_pressed("attack"):
    GameGlobal.warship.receive_damage(10)  ← 应该通过 AttackAction

# 正确：通过系统中间层
var result = GameGlobal.action_system.execute_attack_at(...)
```

### ❌ 错误 2：类型不匹配

```gdscript
# 错误：传错 Def 类型
var ship = ShipEntity.new()
ship.setup_from_xxx_def(monster_def)  ← 类型错误！

# 正确
ship.setup_from_ship_def(ship_def)
```

### ❌ 错误 3：忘记初始化

```gdscript
# 错误：未调用 setup_from_def
var ship = ShipEntity.new()
var hp = ship.stat_block.get_value("max_health")  ← 返回 0

# 正确
ship.setup_from_def(def)
var hp = ship.stat_block.get_value("max_health")  ← 返回真实值
```

---

## 即刻行动项

| 优先级 | 任务 | 文件 |
|--------|------|------|
| 🔴 高 | 修复 HeroDatabase 引用 | scripts/ui/hero_choice_panel.gd |
| 🔴 高 | 补充 EventBus 信号使用 | scripts/autoload/event_bus.gd |
| 🟠 中 | 为 PlanetMap 添加 Def | scripts/data/planet_map_state.gd (新建) |
| 🟠 中 | 删除遗留 event_bus.gd | scripts/event_bus.gd |
| 🟡 低 | 添加类型约束 | scripts/core/base/*.gd |

---

## 编辑器快捷导航

### 快速跳转（VS Code 中 Ctrl+P）

```
# 打开核心类
> game_entity_base.gd
> stat_block.gd
> ability_controller.gd

# 打开具体实现
> ship_entity.gd
> collect_action.gd
> planet_map.gd

# 打开系统
> action_system.gd
> ability_system.gd

# 打开全局
> game_global.gd
```

### 查找引用（Ctrl+Shift+F）

```
常见搜索：
- "class_name .*Entity" → 找所有实体类
- "extends .*DefBase" → 找所有 Def 类
- "GameActionBase" → 找所有行动
- "Modifier" → 找所有修饰符相关
```

