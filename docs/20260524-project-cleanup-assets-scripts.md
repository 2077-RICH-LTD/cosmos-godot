# Summary
本次清理覆盖 `assets/*` 与 `scripts/*` 全目录，目标是删除孤儿资源/文件并去除 gameplay-specific 内容。已将项目入口从 `battle_main` 切换到抽象网格场景，确保保留内容可复用且引用闭环。清理后目录聚焦在 `assets/domain/grid`、`assets/raw/icon`、`scripts/core/base`、`scripts/domain/grid`。

# Analysis
| 结论 | 证据 | 处理 |
| --- | --- | --- |
| `assets/gameplay` 与 `scripts/domain/deck` 等为 gameplay-specific | `project.godot` 原入口指向 `assets/gameplay/battle_main.tscn`，并串联 deck/ship/agent 玩法链路 | 删除 gameplay 与 deck/ship/movement 相关资源与脚本 |
| `assets/scene`、`assets/ui/shader`、`scripts/tools` 为孤儿或一次性产物 | 清理前目录含大量未被当前主链路引用的生成文件（含 atlas/source 目录与工具脚本） | 删除 `assets/scene/*`、`assets/ui/shader/*`、`scripts/tools/*` 及相关未跟踪文件 |
| 需要保留可复制的抽象网格能力 | `assets/domain/grid/*.tscn` + `scripts/domain/grid/*.gd` + `scripts/core/base/grid_generator_base.gd` 构成通用网格生成/实例化能力 | 保留上述抽象模块，并将入口切换到 `assets/domain/grid/tile_controller.tscn` |
| 存在失效入口与 autoload 配置 | `project.godot` 原 `run/main_scene=uid://uthfu82aitsd`（已删除场景）且 autoload UID 无对应资源 | 更新 `run/main_scene=uid://c1a13y0uahlre`，移除无效 `[autoload]` |

# Summary
清理后，`assets` 与 `scripts` 仅保留抽象、可复用的网格基础能力，已移除 gameplay-specific 与孤儿内容并修复入口配置。当前项目结构更轻量，后续可直接基于网格域扩展新玩法，而不受旧业务资产干扰。

- 反思：本次“孤儿”判定主要基于当前主入口与静态引用链，若存在仅运行时动态加载的路径，后续需要补充白名单策略。
- 反思：清理策略偏“模板化收敛”，适合沉淀基础骨架；若要保留演示素材，建议另建 `examples/` 或 `sandbox/` 分层目录。
- 反思：后续可在 CI 增加资源引用检查脚本，避免再次积累大体量未使用资源。
