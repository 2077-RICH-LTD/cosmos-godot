# Scripts 目录结构分析

**日期：** 2026-04-20  
**范围：** `scripts/` 下一级目录职责划分

---

## 目录总览

`scripts/` 下共 7 个一级目录：

```
scripts/
  autoload/
  core/
  data/
  domain/
  gameplay/
  systems/
  ui/
```

---

## 各目录职责

### `core/`
**定位：** 跨域通用基础设施。

放置内容：
- 抽象基类
- 通用工具类
- 框架级接口

**判定标准：** 能被多个不相关的 domain 复用，无具体游戏概念依赖。

示例：`grid_generator_base.gd`（抽象网格生成器，被 `TileController` 和 `DeckController` 共同继承）

---

### `domain/`
**定位：** 游戏具体领域模型，按子领域分子目录。

放置内容：
- 领域实体（`Node2D` 子类，如 `Tile`、`Agent`）
- 领域控制器（如 `TileController`、`DeckController`）
- 领域数据对象（DTO，如 `GridTileData`）
- 领域枚举与静态工具（如 `TileType`、`AgentType`）

**判定标准：** 包含具体游戏业务概念，有领域术语命名，供本领域内部使用。

> **与 `data/` 的区别：** `domain/` 内的数据类（如 `tile_data.gd`）是领域内部 DTO；`data/` 面向全局共享的资产数据（不含行为逻辑）。

---

### `data/`
**定位：** 跨领域纯数据定义。

放置内容：
- 游戏配置数据脚本
- 静态数据表
- 不可变参数结构（对应 `assets/data/` 中的资产数据，如 ship、planet、hero 属性）

**判定标准：** 不含行为逻辑，供多个领域共享读取。

---

### `autoload/`
**定位：** Godot 全局单例（AutoLoad）。

放置内容：
- 游戏管理器
- 全局事件总线
- 全局状态容器

**判定标准：** 脚本需在整个游戏生命周期内以单例形式存在，须在 `project.godot` 中注册。

---

### `systems/`
**定位：** 独立运行的横切系统服务。

放置内容：
- 资源系统（`resource/`）
- 回合系统（`round/`）
- 策略系统（`strategy/`）

**判定标准：** 跨领域的流程调度与服务，无强领域归属。

> **与 `gameplay/` 的区别：** `systems/` 偏向引擎级服务（资源管理、回合调度）；`gameplay/` 贴近玩家感知的规则层。

---

### `gameplay/`
**定位：** 游戏玩法行为逻辑。

放置内容：
- 玩法动作（Action）
- 玩法规则
- 玩家交互逻辑

对应 `assets/gameplay/actions/` 和 `assets/gameplay/systems/`。

---

### `ui/`
**定位：** 界面逻辑脚本。

放置内容：
- UI 控件脚本
- 面板逻辑（`panel/`）
- HUD 控制器（`widget/`）

**判定标准：** 只做数据展示与用户输入处理，不包含游戏核心逻辑。

---

## 分层依赖方向

```
autoload  （全局横跨所有层）
    ↓
core      （基础设施，无业务依赖）
    ↓
domain / data   （领域模型与数据）
    ↓
systems / gameplay  （系统服务与玩法逻辑）
    ↓
ui        （界面层）
```

依赖应单向向下，禁止下层依赖上层。

---

## Reflection

- `data/` 与 `domain/` 内部数据类的边界尚未被现有代码完全验证（`data/` 当前为空）
- `gameplay/` 与 `systems/` 的区分依赖后续填充内容，存在混淆风险，建议逐步补充具体约束
- 若出现跨领域 DTO（如 `SaveData`），需明确归属 `data/` 还是新建 `core/data/`
