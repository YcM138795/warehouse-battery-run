# 阶段 1 · 编辑器、场景与核心概念

练习项目为《仓库取电》。本阶段用一个静态仓库场景练习创建节点、安排父子关系、编辑属性、导入图片和运行场景。 [学习验收手册](https://hcrobots.feishu.cn/docx/JkUCdTgtYo9OCHxuauDc7Hh3nPf)

## 验收项与通过标准

| 验收项 | 通过标准 |
| --- | --- |
| 独立搭建场景 | 关闭教程，创建至少 5 个节点，父子层级正确，运行无异常。 |
| 解释核心概念 | 用 3 分钟说明场景与节点的区别、场景树的作用、脚本挂载的位置。 |
| 属性与资源 | 导入图片资源、设置纹理，保存并重新打开项目后资源仍可正常使用。 |
| 基础工程管理 | 项目目录清晰，建立 `.gitignore`，完成首次 Git 提交。 |

## 现阶段答案与证据

### 1. 独立搭建场景

[仓库预览场景](warehouse_preview.tscn)包含 **7 个节点**。根节点是 `WarehousePreview`，背景和机器人使用 `Sprite2D`，相机使用 `Camera2D`。地面 `Floor` 的两个子节点分别负责显示地面和定义碰撞范围。

![仓库预览场景的七个节点及其职责](evidence/scene-tree.png)

场景中把 `Floor` 放在 `(576, 568)`，将矩形碰撞形状放在它的局部原点。下面是场景文件中的对应配置节选。

```ini
[sub_resource type="RectangleShape2D" id="RectangleShape2D_floor"]
size = Vector2(1152, 160)

[node name="Floor" type="StaticBody2D" parent="."]
position = Vector2(576, 568)

[node name="Hitbox" type="CollisionShape2D" parent="Floor"]
shape = SubResource("RectangleShape2D_floor")
```

在 Godot 里打开该场景并按 **F6**，可以观察机器人、地面和背景的相对位置。调整 `Floor` 的 **Position Y**，`Surface` 和 `Hitbox` 会一起移动。正式验收时，以学习者关闭教程后独立复现为凭证。

### 2. 解释核心概念

- **节点与场景。** 节点负责一项功能，例如 `Robot` 显示图片，`Camera` 决定画面范围。把这些节点组织起来并保存成 `.tscn`，就得到一个可以打开、运行和复用的场景。
- **场景树。** 场景树表示节点的父子关系。例如 `Surface` 和 `Hitbox` 都挂在 `Floor` 下面。移动 `Floor` 一次，地面外观和碰撞范围就会一起移动。
- **脚本挂载。** 把脚本挂到负责该行为的节点上。例如后续可以把 `player.gd` 挂到机器人的 `CharacterBody2D` 根节点，由它读取输入、计算速度和处理跳跃。子节点 `Sprite2D` 负责显示。实际操作是在场景树中选中对应节点，再选择「附加脚本」。

### 3. 属性与资源

`Backdrop` 使用[仓库背景 PNG](assets/warehouse_backdrop.png)，`Robot` 使用[机器人 PNG](assets/warehouse_robot.png)。两张图片都通过 `Sprite2D` 的 **Texture** 属性引用。机器人原图为 **40 × 44** 像素，实例缩放为 **4 倍**。

在独立项目副本中，Godot 4.7.2 重新导入了这两张图片，随后以无界面模式加载保存的场景并运行 **12 帧**，正常退出。下图按场景中的图片、位置和尺寸合成，用于核对布局。

![机器人、地面和货架在相机画面中的布局预览](evidence/scene-preview.png)

#### 实际运行结果

`warehouse_preview.tscn` 在 Godot 调试窗口中以 **1152 × 648** 显示。机器人、地面和货架均正常显示，截图时输出面板显示 **0 个错误、0 个警告**。

![Godot 调试窗口中的仓库场景，左侧是场景树，底部输出面板显示零错误和零警告](evidence/scene-run.png)

### 4. 基础工程管理

阶段目录的 [`project.godot`](project.godot) 保存工程配置，[根目录 README](../README.md) 介绍游戏，`assets/` 存放场景用的图片，`step1/` 留存阶段验收记录。[配置文件 `.gitignore`](../.gitignore) 排除了 `.godot/` 的本地缓存。

## 阶段产出

| 产出 | 记录 |
| --- | --- |
| 一个基础场景 | [`warehouse_preview.tscn`](warehouse_preview.tscn) |
| 一张场景树说明图 | [`scene-tree.png`](evidence/scene-tree.png) |
| 首次 Git 提交记录 | [`045933c`](https://github.com/YcM138795/warehouse-battery-run/commit/045933c275f4eeec37a14cb749c5bc93b23d5e61) · `chore: 初始化 Godot 项目`。 |
