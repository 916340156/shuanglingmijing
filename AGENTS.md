# 维护提示

《双灵秘境》的后续开发统一在 [916340156/shuanglingmijing](https://github.com/916340156/shuanglingmijing) 仓库进行。主分支为 `main`，仓库根目录就是 Godot 项目根目录。请在这里修改源码、运行测试和提交变更。

使用 Godot 4.7.2 官方稳定版和 GDScript。Main.tscn 是入口，场景资源由脚本在运行时实例化。素材与代码保留原始许可。
修改移动或碰撞后，请在项目根运行 python tools/build/build.py --test 或 README 中的独立测试。普通路线与全收集路线都需要检查。
不要提交 .godot 缓存、签名凭据、存档或导出目录。保持离线可玩。真实手柄和 Steam 状态以实际记录为准。
