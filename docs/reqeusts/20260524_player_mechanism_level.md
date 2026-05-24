# Summary

实现一个可控的 Player 机制，并提供一个仅用于开发测试（dev only）的关卡，用于验证 Player Character 的基础行为。

# Content

## 目标

1. 创建一个 Player，能够通过输入系统直接控制。
2. 创建一个 dev only 的测试关卡，用于 Player Character 的开发与调试。

## 功能要求

1. Player 支持使用 WASD 在场景内移动。
2. Player 绑定 2D 跟随相机，镜头以 Player 为中心。
3. 测试场景为 2D isometric 视角。
4. 测试场景初始可视范围约为一屏宽度（左右方向）。
5. 场景加载时，Player 出生在地图中心点。
6. 场景需要基于 tilemap 进行实现，包括 isometric 的机制
7. 场景需要有 collision，即 将玩家限制在 level 的范围内

# Conclusion

交付结果应包含：一个可被输入控制且带相机跟随的 Player，以及一个 2D isometric 的 dev only 测试关卡，启动后玩家位于地图中心并可直接进行移动测试。
