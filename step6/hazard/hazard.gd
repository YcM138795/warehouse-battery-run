# @tool 允许在编辑器里直接看到代码绘制的漏电陷阱
@tool
extends Area2D

signal damage_requested(amount: int)

var _phase := 0.0


# 引擎内置回调：每帧快速推进相位，驱动电弧抖动重绘
func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta * 18.0, TAU)
	queue_redraw()


# 在场景中与 Area2D 的 body_entered 信号相连：机器人踏入时请求扣血
func _on_body_entered(body: Node2D) -> void:
	if body is WarehousePlayer:
		damage_requested.emit(1)


# 引擎内置回调：用代码绘制底座、电极柱和双层跳动电弧折线
func _draw() -> void:
	draw_rect(Rect2(-34, 2, 68, 9), Color("ff674f"))
	for x in [-30, 20]:
		draw_rect(Rect2(x, -13, 10, 16), Color("ffac5c"))
	# 用正弦波上下微调折线中点，模拟电弧闪烁跳动
	var lift := sin(_phase) * 4.0
	var arc := PackedVector2Array([Vector2(-24, -8), Vector2(-6, -20 + lift),
		Vector2(-10, -6), Vector2(9, -15 - lift), Vector2(6, -4), Vector2(24, -10)])
	draw_polyline(arc, Color("ff634566"), 10)
	draw_polyline(arc, Color("fff1ae"), 4)
