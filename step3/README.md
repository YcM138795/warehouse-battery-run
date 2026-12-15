# 阶段 3 · 碰撞、信号与玩法闭环

导入本目录的 [project.godot](project.godot)，按 **F5** 运行。按 **Enter** 或点击「开始游戏」。用 **A / D** 或 **← / →** 移动，**空格** 跳跃，**R** 重开，**F** 切换 30 FPS。 [学习验收手册](https://hcrobots.feishu.cn/docx/JkUCdTgtYo9OCHxuauDc7Hh3nPf)

## 验收项与通过标准

| 验收项 | 通过标准 |
| --- | --- |
| 玩法闭环 | 能收集、得分、失败、通关并连续重开。 |
| 信号通信 | 使用至少 3 个自定义信号，说明发送方、接收方和参数。 |
| 碰撞配置 | 说明碰撞层和掩码的区别，复现并修复一次过滤错误。 |
| 状态重置 | 重开后血量、分数、位置、电池、出口和界面全部复位。 |

## 现阶段答案与证据

### 1. 玩法闭环

从左侧出发，收集起点、箱顶、货箱后方、缺口上方和右侧平台的 5 节电池。每节 100 分，集齐后进入亮绿灯的出口通关。货箱楼梯前、缺口前和出口前各有一处漏电陷阱。

初始血量为 3 点。碰到陷阱扣 1 点，在原地继续操作。机器人半透明期间有 2 秒无敌，结束时若仍站在陷阱上会再次扣血。血量归零或掉出地图直接失败，无敌期间掉落也会失败。左上角显示血量、电池和分数，右上角保留运动与帧率读数。

实际运行截图已记录在飞书手册的阶段 3。截图中剩余 2 点血量，已收集 5/5 节电池、取得 500 分，出口亮绿灯。

### 2. 信号通信

| 发送方 | 信号及参数 | 接收方与用途 |
| --- | --- | --- |
| [电池](battery/battery.gd) | `collected(points)` | 关卡累计电池数和分数。 |
| [漏电区](hazard/hazard.gd)、[机器人](player/player.gd) | `damage_requested(amount)`、`fell()` | 陷阱触发扣血，掉落直接触发失败结算。 |
| [关卡](warehouse_stage3.gd) | `health_changed(health)`、`score_changed(score)` | [HUD](hud/hud.gd) 收到新值时更新显示。 |
| 关卡 | `batteries_changed(count, total)` | HUD 显示进度，[出口](exit/exit.gd) 判断是否通电。 |
| 出口 | `reached()` | 关卡判断通关或提示缺少的电池数量。 |
| 关卡、HUD | `game_over(won)`、`start_requested()` | HUD 展示结算，开始按钮通知关卡重开。 |

[调试面板](hud/readout.gd) 每帧读取机器人的运动状态，每隔约 500 ms 统计帧率。

```mermaid
flowchart LR
    Battery["电池"] -->|"collected(points)"| Level["关卡"]
    Hazard["漏电区"] -->|"damage_requested(amount)"| Level
    Player["机器人"] -->|"fell()"| Level
    Level -->|"score_changed / health_changed"| HUD["HUD"]
    Level -->|"batteries_changed(count, total)"| Exit["出口"]
    Exit -->|"reached()"| Level
    Level -->|"game_over(won)"| HUD
```

### 3. 碰撞配置

Layer 表示物体所属的层，Mask 指定它检测的层。[货箱](terrain/crate.tscn)和地面属于第 1 层，机器人属于第 2 层并检测第 1 层。电池、陷阱、出口分别属于第 3、4、5 层，均检测第 2 层。每个节点下的 `CollisionShape2D` 定义接触范围。

在独立副本中把第一节电池的 Mask 改成第 1 层，机器人进入后电池仍可见，分数为 0。让机器人离开，恢复 Mask 为第 2 层再进入，电池消失并加 100 分。

### 4. 状态重置

按 **R** 或在结算后点击重新开始，关卡恢复 3 点血量、0 分、0/5 电池、0 次掉落和出生位置，结束无敌，恢复所有电池并锁定出口。

## 阶段产出

[可运行关卡](warehouse_stage3.tscn) · [关卡脚本](warehouse_stage3.gd) · [机器人](player/player.tscn) · [电池](battery/battery.tscn) · [漏电区](hazard/hazard.tscn) · [出口](exit/exit.tscn) · [界面](hud/hud.tscn)

Godot 4.7.2 无界面验证覆盖满血通关、陷阱扣血、无敌时间、掉落失败和重开。
