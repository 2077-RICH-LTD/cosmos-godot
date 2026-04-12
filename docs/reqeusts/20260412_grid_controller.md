# Tiles Controller Code Gens 自动代码生成需求（优化版）

## Summary

需要实现一个 `Tile` 管理类（controller 脚本），用于在指定 node 下按网格规则批量生成并管理 tile。

## Content

1. 该 script 需要挂载（attach）在一个 node 上。
2. 基于该 node，script 负责生成 tile。
3. 管理类需要支持配置 tile 之间的 offset，以及生成数量（`n row`、`m col`），并在生成时完成基础初始化（例如设置坐标）。
4. 管理类需要支持 tile 的生成、销毁，以及运行时动态变化。
5. tile 的布局形式为 `N x M`。

7. tile controller 目前的生成需要提供不同的 tile 生成方法，node 作为生成 tiles 的基准点，可以是左上，或者中间
6. tile controller 可以接受一个 node 为参数，基于这个 node 生成下面的子 tile，以这个node 为中心生成 tile 网格

## Debug 模式

## Conclusion

目标是交付一个可挂载在 node 上的 Tile 管理脚本，能够按 `N x M` 网格生成 tile，支持 offset 配置、基础初始化、销毁与动态更新能力。

## 追加结论

该需求已经具备可执行实现路径：通过一个可挂载的 TileController 脚本统一管理网格参数（行列、尺寸、offset）和生命周期（生成、销毁、重建）。
在实现层面，建议保持与现有 Tile、GridTileData、TileType 的数据结构对齐，以确保初始化逻辑清晰、扩展成本可控，并支持后续运行时动态调整。

## 相关改动描述

1. 新增 Tile 管理脚本：`scripts/domain/grid/tile_controller.gd`。
2. 支持挂载到 node 后自动生成 tile（可通过 `auto_generate_on_ready` 控制开关）。
3. 支持按 `rows x cols`（`N x M`）批量生成 tile，并完成基础初始化（`x`、`y`、`width`、`height`、`tile_type`、`resource_amount`）。
4. 支持 tile 间距配置：通过 `tile_offset` 在网格基础坐标上叠加偏移。
5. 支持生命周期管理：提供 `generate_tiles`、`clear_tiles`、`regenerate_tiles`，用于生成、销毁和重建。
6. 支持动态变化：提供 `set_grid_size`、`set_tile_offset`，可在运行时调整并按需重建。
7. 提供访问接口：`get_tiles` 用于获取当前生成的 tile 列表副本。
8. 已完成基础错误检查：当前新增脚本无语法错误。
9. 新增生成基准点模式：支持 `top_left` 与 `center` 两种布局锚点。
10. 新增参考 node 机制：可通过 `reference_node_path` 或运行时传入 node 作为 tile 网格生成原点。
11. 新增运行时入口：`regenerate_tiles_from_node(reference_node)`，可基于指定 node 进行重建生成。
