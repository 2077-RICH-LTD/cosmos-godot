# Cosmos 架构可视化

## 整体分层视图

```
┌──────────────────────────────────────────────────┐
│                   UI Layer                        │
│  HeroChoicePanel  GridElement  PageContainer     │
│                                                   │
│  ❌ 问题：引用已删除的 HeroDatabase               │
└────────────────┬─────────────────────────────────┘
                 │
┌────────────────▼─────────────────────────────────┐
│            Gameplay System Layer                  │
│  ActionSystem (execute_collect_at, ...)           │
│  AbilitySystem (collect_modifiers)                │
│  Actions: CollectAction, AttackAction             │
└────────────────┬─────────────────────────────────┘
                 │
┌────────────────▼─────────────────────────────────┐
│              Domain Layer                         │
│                                                   │
│  ┌─ Ship Subdomain         ┌─ Combat            │
│  │  ShipEntity, ShipDef     │  MonsterEntity     │
│  │  CrewEntity, CrewDef     │  BossEntity        │
│  │  CrewState               │  MonsterUnitDef    │
│  │                                               │
│  ├─ Game Subdomain          ┌─ Grid Subdomain   │
│  │  PlanetMap, RoundState   │  GridCell          │
│  │  (无 Def，纯 Runtime)     │  ResourceNodeEntity│
│  │                          │  TerrainDef        │
│  │                          │  GridFeatureEntity │
└────────────────┬─────────────────────────────────┘
                 │
┌────────────────▼─────────────────────────────────┐
│            Core Base Layer                        │
│                                                   │
│  ┌─ Entity Class Tree                            │
│  │  EntityDefBase ◄─── Resource                 │
│  │  ├─ CombatEntityDefBase                       │
│  │  │  ├─ ShipDef                                │
│  │  │  ├─ MonsterUnitDef                         │
│  │  │  └─ (GameEntityDefBase)                    │
│  │  ├─ GridFeatureDefBase                        │
│  │  │  ├─ TerrainDef                             │
│  │  │  └─ ResourceNodeDef                        │
│  │  │                                             │
│  │  GameEntityBase ◄─── RefCounted              │
│  │  ├─ CombatEntityBase                          │
│  │  │  ├─ ShipEntity                             │
│  │  │  ├─ MonsterEntity                          │
│  │  │  └─ BossEntity                             │
│  │  └─ GridFeatureEntity                         │
│  │     ├─ ResourceNodeEntity                     │
│  │     └─ TerrainEntity                          │
│  │                                                │
│  ├─ Ability System                               │
│  │  AbilityDefBase                               │
│  │  ├─ AbilityRuntimeBase                        │
│  │  ├─ AbilityController                         │
│  │  └─ (produces) Modifier[]                     │
│  │                                                │
│  ├─ Property System                              │
│  │  StatBlock (base + flat + percent)            │
│  │  └─ Modifier (flat/percent mode)              │
│  │                                                │
│  ├─ Action Foundation                            │
│  │  GameActionBase (validate/resolve)            │
│  │  └─ Context/Payload pattern                   │
│  │                                                │
│  └─ Utility                                      │
│     EffectContext                                │
└──────────────────────────────────────────────────┘
           ▲            ▲
           │            │
           │            │
    ┌──────┴───┐   ┌────┴──────┐
    │ Autoload │   │   Data    │
    │          │   │   Layer   │
    ├──────────┤   ├───────────┤
    │EventBus  │   │PlanetDef  │
    │GameGlobal│   │SpawnerDef │
    └──────────┘   └───────────┘
```

## 创建实体的完整流程

```
1. 定义阶段（编辑器）
   ┌─────────────────────┐
   │ 创建 ShipDef.tres   │
   ├─────────────────────┤
   │ @export crew_cap=5  │
   │ @export cargo_cap... │
   │ @export ability_defs│
   │ @export base_stats  │
   └──────────┬──────────┘
              │
              ▼
2. 运行时加载
   ┌──────────────────────────┐
   │ var def = load(".tres")  │
   ├──────────────────────────┤
   │ 反序列化为 ShipDef 对象  │
   └──────────────┬───────────┘
                  │
                  ▼
3. 创建实体
   ┌────────────────────────────┐
   │ var ship = ShipEntity.new()│
   ├────────────────────────────┤
   │ ship.setup_from_ship_def() │
   │   │                        │
   │   ├─ definition ← def      │
   │   ├─ tags ← copy def.tags  │
   │   ├─ stat_block ← load     │
   │   │   base_values ← def... │
   │   │                        │
   │   └─ ability_controller... │
   │       build_from_defs()    │
   │       ├─ for each def      │
   │       │   AbilityDef→      │
   │       │   AbilityRuntime   │
   │       └─ sort by priority  │
   └────────────────────────────┘
              │
              ▼
4. 使用实体
   ┌────────────────────┐       ┌─────────────────┐
   │ ship.stat_block    │◄──────│ 查询属性        │
   │ .get_value("hp")   │       │ → 计算结果      │
   └────────────────────┘       └─────────────────┘

   ┌────────────────────┐       ┌─────────────────┐
   │ ship.collect_mods()│◄──────│ 查询修饰符      │
   │ ("before_attack")  │       │ → Modifier[]    │
   └────────────────────┘       └─────────────────┘
```

## 属性计算管道

```
触发 rebuild_runtime_stats()
        │
        ▼
从 Def 重新加载 base_values
        │
        ▼
collect_modifiers("rebuild", self)
        │
        ├─ for each AbilityRuntime
        │   ├─ is_active(context)?
        │   └─ collect_modifiers()
        │       └─ for each modifier_config
        │           create Modifier(stat_key, mode, value)
        │
        └─ return Modifier[]
        │
        ▼
for each Modifier in result:
    modifier.apply_to(stat_block)
        │
        ├─ if MODE_FLAT
        │   stat_block.add_flat(stat_key, value)
        │
        └─ if MODE_PERCENT
           stat_block.add_percent(stat_key, value)
        │
        ▼
get_value(stat_key) 计算
    base = base_values[key] = 100
    flat = flat_bonuses[key] = 20
    percent = percent_bonuses[key] = 0.5
    result = (100 + 20) * (1 + 0.5) = 180
```

## 行动执行流程

```
execute_collect_at(ship, map, x, y)
    │
    ├─ 构建行动对象
    │  CollectAction.new("collect", ship, null, payload)
    │
    ├─ 调用 validate()
    │  ├─ ship != null?
    │  ├─ ship.add_resource exists?
    │  └─ 目标节点存在?
    │
    ├─ 调用 execute()
    │  └─ resolve(context)
    │      │
    │      ├─ 查询 ship.collect_modifiers("before_collect", node, payload)
    │      │  ├─ AbilityController.collect_modifiers()
    │      │  │  └─ for Each runtime if is_active()
    │      │  │      └─ for each modifier_config
    │      │  │          return Modifier[]
    │      │  │
    │      │  └─ 返回已排序的修饰符
    │      │
    │      ├─ 计算最终采集量
    │      │  amount = 20 (基础)
    │      │  for mod in modifiers:
    │      │    if mod.stat_key == "collect_amount"
    │      │      if percent: amount *= 1 + mod.value  = 20 * 1.5 = 30
    │      │      if flat: amount += mod.value
    │      │
    │      ├─ 应用效果
    │      │  ship.add_resource("wood", 30)
    │      │  node.current_amount = 0
    │      │
    │      └─ 返回结果
    │         {"success": true, "amount": 30, "resource_type": "wood"}
    │
    └─ 返回结果给调用者
```

## 网格遍历算法

```
get_cells_in_range(center_x, center_y, radius=2)

遍历范围：
    for y from (center_y - 2) to (center_y + 2):
        for x from (center_x - 2) to (center_x + 2):
            
    曼哈顿距离过滤：
            distance = abs(x - cx) + abs(y - cy)
            if distance > radius:
                skip
            if distance == 0 and not include_center:
                skip
    
    效果图（radius=2, 中心★）:
    
         0 1 2 3 4
        ┌─────────┐
      0 │ . . . . │
      1 │ . ◆ ◆ . │
      2 │ ◆ ★ ◆ . │
      3 │ . ◆ ◆ . │
      4 │ . . . . │
        └─────────┘
    
    ◆ = 距离 ≤ 2 的单元格
    ★ = 中心（include_center=true 时包含）
```

## 能力系统优先级排序

```
ship.ability_controller 维护:
    runtimes: Array = [
        runtime_A (priority=100),
        runtime_B (priority=50),
        runtime_C (priority=0),
    ]

collect_modifiers(context):
    result = []
    for runtime in runtimes (已按优先级排序):
        if runtime.is_active(context):
            result += runtime.collect_modifiers(context)
    
    最终 result 中的修饰符按 priority 降序排列
    ← 高优先能力的修饰符先应用
```

## 类型安全问题

```
❌ 不安全（当前）:
def setup_from_def(p_definition, p_entity_id := ""):
    # p_definition 可以是任何东西！
    definition = p_definition

调用：
    var monster = MonsterEntity.new()
    monster.setup_from_def(ship_def)  ← ✘ 错误不会被编译器发现！

✅ 安全（推荐）:
def setup_from_def(p_definition: EntityDefBase, p_entity_id := ""):
    # 编译期类型检查
    definition = p_definition

调用：
    var monster = MonsterEntity.new()
    monster.setup_from_def(ship_def)  ← ✓ 编译期错误！
```

