# 仓库取电

《仓库取电》是一个用 Godot 4.7.2 和 GDScript 制作的 2D 横版平台跳跃练习项目。目标是通过一个简单的小游戏，把场景、角色控制、碰撞、信号、界面和导出串起来。

## 运行方式

每个阶段都是独立工程。复制整个阶段目录，在 Godot 项目管理器中导入该目录的 `project.godot`，按 **F5** 运行。场景与脚本按功能放在一起，`assets/` 保存本阶段所需素材，`evidence/` 保存已有验收图片。

| 阶段 | 工程入口 | 学习记录 |
| --- | --- | --- |
| 1 · 仓库预览 | [step1/project.godot](step1/project.godot) | [场景与节点](step1/README.md) |
| 2 · 机器人控制 | [step2/project.godot](step2/project.godot) | [移动、跳跃与帧率](step2/README.md) |
| 3 · 仓库取电 | [step3/project.godot](step3/project.godot) | [碰撞、信号与玩法闭环](step3/README.md) |
| 4 · 仓库取电 Demo | [step4/project.godot](step4/project.godot) | [游戏体验与场景组织](step4/README.md) |
| 6 · 仓库取电工程化 | [step6/project.godot](step6/project.godot) | [阶段验收](step6/README.md) · [游玩 README](step6/play/README.md) |

## 计划玩法（初步）

操控小机器人在仓库里移动和跳跃，躲开危险区，集齐电池后从出口离开。最终计划做两个短房间，复用同一套角色、道具和规则。

## 当前进度

- 26-12-10：构建简易展示场景，机器人与背景。
- 26-12-11：加入角色控制、掉落重生与帧率对照。
- 26-12-14：完成第三阶段单关，加入货箱楼梯、电池、漏电区和通电出口。
- 阶段 4 Demo 已完成主菜单、暂停与结算、原创像素图、动画和分轨音频。玩法与验收记录见 [step4/README.md](step4/README.md)。
- 阶段 6 完成两处重构，并导出 Windows 和 macOS 版本。两个平台的 12 项手工实测均通过。 [阶段 6 记录](step6/README.md)
