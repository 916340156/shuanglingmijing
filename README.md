# 双灵秘境 · Elemental Duo

《双灵秘境》的后续开发统一在 [916340156/shuanglingmijing](https://github.com/916340156/shuanglingmijing) 仓库进行。主分支为 `main`，仓库根目录就是 Godot 项目根目录。请在这里修改源码、运行测试和提交变更。

森林遗迹是第一章。两位玩家在同一屏幕上配合，或者由一人轮流操作两位精灵。游戏可离线运行。Windows 玩家解压独立版，双击 ElementalDuo.exe。操作速查见 tools/build/README.txt。

## 打开工程

用 Godot 4.7.2 stable 标准版导入 project.godot，等待首次资源导入后按 F5。主场景在运行时生成森林、角色和 UI，运行时可通过远程场景树查看结构。关卡可直接编辑 resources/levels/*.json。各玩法模块见 docs/TECHNICAL_DESIGN.md。
建议按 docs/LEVEL_DESIGN.md 先过一遍普通路线，再挑战全部水晶。按 H 或 L1 可查当前关提示。

## 重新导出

安装同版本的官方 Export Templates，在编辑器的「管理导出模板」中下载或从官方 TPZ 安装。使用 Python 3.9+ 的标准库，命令行中保证 godot 可执行，或把环境变量 GODOT 设为编辑器可执行文件绝对路径。Windows 下可指定 Godot 的 console 版本以便记录日志。

从工程根目录执行以下命令。测试选项会先跑物理、输入、机关、全收集和菜单测试。

```sh
python tools/build/build.py --test
```

产物在 build/windows。分发整个文件夹。也可直接通过编辑器的 Windows Desktop 导出预设生成 EXE 与 PCK，再加入说明与许可。引擎使用 Windows release x86_64 模板，游戏不依赖 Python、编辑器或外部资源目录。

## 独立测试

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/prototype.gd
godot --headless --fixed-fps 60 --script tests/circuits.gd
godot --headless --fixed-fps 60 --script tests/routes.gd
godot --headless --fixed-fps 60 --script tests/routes.gd -- --all-gems
godot --headless --fixed-fps 60 --script tests/flow.gd -- --test-profile
godot --rendering-method gl_compatibility --script tests/benchmark.gd -- --test-profile
```

图形回归可将 DUO_CAPTURE 设为一个已存在目录，执行 godot --script tests/render.gd -- --test-profile。正常存档和流程测试存档隔离。构建不需要重生成音乐。可选音频生成器使用 Python 3.12、NumPy 2.3.5、SciPy 1.17.0 与 FFmpeg 7.1.5。

游戏问题与设备验证情况分别见 docs/KNOWN_ISSUES.md 和 docs/TEST_REPORT.md。
