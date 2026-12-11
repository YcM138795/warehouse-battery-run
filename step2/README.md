# 阶段 2 · GDScript 与角色控制

练习项目为《仓库取电》。本阶段为机器人加入输入、移动、跳跃和掉落重生，并用 HUD 对照渲染帧率和物理步频率。 [学习验收手册](https://hcrobots.feishu.cn/docx/JkUCdTgtYo9OCHxuauDc7Hh3nPf)

在 Godot 按 **F5** 运行项目，或打开[第二阶段练习关卡](../scenes/warehouse_stage2.tscn)后按 **F6**。等机器人在出生点跳两下，落地后开始操作。

| 按键 | 动作 | 可以观察什么 |
| --- | --- | --- |
| A / D、← / → | 左右移动 | 方向输入为 -1、0、1，到房间边缘时被墙挡住。 |
| 空格 | 跳跃 | 接地时才能起跳，松开方向键会原地跳。 |
| R | 回到起点 | 恢复出生位置并清零速度。 |
| F | 切换 30 FPS 对照 | 比较画面更新频率和物理步频率。 |

## 验收项与通过标准

| 验收项 | 通过标准 |
| --- | --- |
| 角色控制 | 可以左右移动、跳跃、落地，角色受地面和边界约束，掉落后回到起点。 |
| 代码理解 | 能解释 delta、速度、碰撞检测、物理帧与渲染帧的区别。 |
| 数据与逻辑 | 用数组或字典管理至少一类游戏数据，并能遍历和修改。 |
| 错误排查 | 独立修复至少 2 个真实报错，记录原因与解决方法。 |

## 现阶段答案与证据

### 1. 角色控制

[机器人场景](../scenes/player.tscn)以 `CharacterBody2D` 为根节点，`Sprite` 显示图片，`Hitbox` 定义碰撞形状。[关卡场景](../scenes/warehouse_stage2.tscn)的 `StartFloor`、`FarFloor` 提供两段地面，`RoomBounds` 下的 `LeftWall`、`RightWall` 提供左右边界。地面之间留有一个可跳过的缺口。

[项目设置](../project.godot)给 `move_left`、`move_right`、`jump` 和 `reset_position` 绑定按键。[角色脚本](../scripts/player.gd)用 `Input.get_axis()` 读取方向并计算 `velocity.x`，用 `Input.is_action_just_pressed()` 捕捉起跳和重置。只有 `is_on_floor()` 为真时才能按空格起跳。

走进缺口后，机器人会继续下落。`move_and_slide()` 移动完成后，脚本检查 `global_position.y >= fall_limit_y`。达到 `y = 780` 时，掉落计数加一，`_return_to_spawn()` 把机器人放回出生点并清零速度。按 **R** 也会调用同一个重置函数。

#### 实际运行结果

Godot **4.7.2** 调试窗口以 **1152 × 648** 运行关卡。截图中机器人处于空中，HUD 显示渲染 **165 FPS**、物理 **60 步/秒**，对应的 `delta` 分别为 **6.1 ms** 和 **16.7 ms**。截图时输出面板显示 **0 个错误、0 个警告**。

![第二阶段在 Godot 调试窗口中运行，左侧为关卡场景树，右侧显示空中的机器人和帧率 HUD](scene-run.png)

### 2. 代码理解

- **`delta` 和速度。** 速度以 px/s 计，`delta` 以秒计。重力 `1250 px/s²` 在每个 60 Hz 物理步给 `velocity.y` 增加约 `20.8 px/s`。无遮挡时，`270 px/s` 的水平速度在一步内约移动 `4.5 px`。
- **落地和碰墙。** `move_and_slide()` 按速度移动碰撞框。落到水平地面时会停止继续向下移动，撞到竖直墙面时会停止朝墙移动。`is_on_floor()` 和 `is_on_wall()` 读取最近一次移动的接触结果，分别用于起跳判断和 HUD 的「碰墙」提示。
- **物理帧和渲染帧。** `_physics_process(delta)` 负责重力、速度和碰撞。HUD 在 `_process(delta)` 中刷新，[读数脚本](../scripts/stage2_hud.gd)每隔约 `500 ms` 用同一段真实时间分别统计画面更新数和物理步数。按 **F** 限制渲染帧率时，独立项目副本中的无界面验证测得约 **30 FPS** 和 **60 个物理步/秒**。再按一次 **F** 恢复原设置。

### 3. 数据与逻辑

角色脚本用 `Array[float]` 保存两次入场跳跃的起跳速度 `300.0` 和 `360.0`。`_ready()` 保存出生点，用 `for` 遍历配置，将大于零的速度用 `append()` 放进入场队列。`_physics_process(delta)` 在角色接地时用 `pop_front()` 取出并移除队首速度。两次起跳结束、机器人再次落地后，控制交给玩家。

### 4. 错误排查

两项报错均由学习者主动复现并独立修复。下表记录报错现象、原因和修复方法。

| 报错 | 排查原因 | 修复方法 |
| --- | --- | --- |
| 将 `move_speed` 写成 `move_spped` 后，脚本解析时报未声明标识符。 | 对照水平速度计算行和脚本开头的变量声明，发现使用处拼写错误。 | 改回 `move_speed`，重新运行并检查 A / D 移动。 |
| 将 `$Sprite` 写成 `$RobotSprite` 后，运行时找不到节点。 | 对照报错位置和 `Player` 场景树，确认子节点实际名为 `Sprite`。 | 改回 `$Sprite`，重新运行并检查左右移动时的朝向切换。 |

## 阶段产出

| 产出 | 记录 |
| --- | --- |
| 可运行关卡和可复用机器人 | [关卡场景](../scenes/warehouse_stage2.tscn) · [机器人场景](../scenes/player.tscn) |
| 完整输入、移动和读数脚本 | [输入配置](../project.godot) · [角色脚本](../scripts/player.gd) · [HUD 脚本](../scripts/stage2_hud.gd) |
| 实际运行截图和两次排错记录 | [Godot 调试窗口截图](scene-run.png) · 本页「错误排查」 |

参考文档 [逐帧处理和物理处理](https://docs.godotengine.org/en/stable/tutorials/scripting/idle_and_physics_processing.html) · [CharacterBody2D](https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html)
