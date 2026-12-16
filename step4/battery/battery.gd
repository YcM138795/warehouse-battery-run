# @tool 让脚本在编辑器画布里也会执行，便于直接预览代码绘制的电池外观
@tool
extends Area2D

signal collected(points: int)

@export var points := 100
var _phase := 0.0


# 引擎内置回调：每帧推进浮动相位并请求重绘
func _process(delta: float) -> void:
	if visible:
		# fposmod(..., TAU) 让角度在 0 ~ 2π 间循环，避免数值无限增大
		_phase = fposmod(_phase + delta * 3.5, TAU)
		# 通知引擎下一帧重新调用 _draw()
		queue_redraw()


# 在场景中与 Area2D 的 body_entered 信号相连：有刚体进入检测区时触发
func _on_body_entered(body: Node2D) -> void:
	if visible and body is WarehousePlayer:
		hide()
		collected.emit(points)


# 引擎内置回调：用代码直接绘制电池图形和光晕
func _draw() -> void:
	# 只偏移绘制坐标系，不改动节点位置，确保收集碰撞区域保持静止
	draw_set_transform(Vector2(0, sin(_phase) * 5.0))
	draw_circle(Vector2.ZERO, 39, Color(0.29, 1.0, 0.7, 0.12 + sin(_phase) * 0.05))
	draw_rect(Rect2(-9, -31, 18, 8), Color("bafcef"))
	draw_rect(Rect2(-21, -25, 42, 54), Color("102b32"))
	draw_rect(Rect2(-18, -22, 36, 48), Color("abffe2"))
	draw_rect(Rect2(-14, -18, 28, 40), Color("156554"))
	for y in [-14, -2, 10]:
		draw_rect(Rect2(-11, y, 22, 9), Color("61f6b6"))
	draw_rect(Rect2(-11, -14, 5, 33), Color("ffffff44"))
