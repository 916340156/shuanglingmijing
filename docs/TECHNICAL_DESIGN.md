# 实现与验证入口

- Godot 4.7.2.stable.official.ed1daf0bf，GDScript，GodotPhysics3D，60 Hz 固定物理步。1920 × 1080 设计尺寸，默认 1280 × 720 窗口。Forward+ 为首选，OpenGL.cmd 强制兼容渲染。
- Main.tscn 挂载 core/game.gd。主控持有输入、存档和声音模块。切关时旧场景从树移除并排队释放。所有关卡控制指令由物理帧统一分发，菜单时停止推进关卡逻辑。音乐与装饰动画可延续。
- resources/levels/N.json 的 ground 条目为左右边界、顶高、类型及可选参数，gems 为角色序号与 XY，exit 为两个 X 和共享高度。devices 用 id 关联。any 为或，all 为且，range 给出冰面端点，end 为载台终点。机关在 mechanisms/circuit.gd 中依次采样、计算，再驱动门和载台。石门闭合前保留 0.88 单位防夹空间。冰桥碰撞与岸齐平。
- CharacterBody3D 的脚底是原点。最高速 5.6，起跳速度 9.65，重力 24，约 0.105 秒离地宽容与 0.13 秒跳跃缓冲。X 加速，松开跳跃键提前截断上升。Z 每步归零。静态层 1，角色层 2，单向浮台层 4。Area3D 采样池面、水晶和踏板。AnimatableBody3D 承载木筏与升降台。共享正交相机平滑跟随水平中点与距离。
- InputManager 对键盘分区使用 InputMap，两个 PlayerInput 分别缓存摇杆、按住和按下。-1 表示空位，-2 与 -3 表示两个键盘区。非负编号严格按事件 device 分配。单人只读取首槽。配置包括单人偏好、死区、手柄重映射、图标、震动、声音和显示。热插拔后重新认领，避免保存易变的系统设备编号。菜单跨设备相同命令有 85 毫秒过滤，入队间隔为 120 毫秒。不能保证识别所有第三方虚拟设备。
- 美术以 art/mesh_kit.gd 和 forest.gd 程序化建模，SurfaceTool 生成异形轮廓，材质和网格缓存，静态同材质批量绘制。远景用低细分及无投影植被，低画质隐藏部分远景，内部渲染比例为 75%。高画质可启用 SSAO。avatar.gd 用 AnimationPlayer 和 AnimationTree 管理九个姿态，附加手脚、眼睛、弹性形变及粒子。形变不影响胶囊碰撞。着色器见 assets/shaders。
- 菜单和 HUD 由 Control 绘制，键盘、手柄和鼠标共享菜单索引。语言目前仅简中，配置预留 language。扩写文案应更新 Noto 子集。音频分两路循环和十个效果声道，空间音效定位于角色，短时间重复事件限流。
- SteamService 为未接入的适配器，所有在线操作返回不可用。无 AppID、SDK、第三方遥测或联网需求。存档使用 ConfigFile，位于 user://forest.cfg。
