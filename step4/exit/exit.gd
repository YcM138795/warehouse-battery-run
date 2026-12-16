# @tool 允许在编辑器里实时预览代码绘制的出口大门
@tool
extends Area2D

signal reached

var powered := false
var _opening: Tween
# 属性 setter：每当代码或 Tween 改动卷帘门高度 _shutter_lift 时，自动触发重绘
var _shutter_lift := 0.0:
	set(value):
		_shutter_lift = value
		queue_redraw()


# 由关卡的 batteries_changed 信号触发，检查电池是否集齐并控制大门升降
func update_power(count: int, total: int) -> void:
	var ready_to_open := count == total
	if powered == ready_to_open:
		return
	powered = ready_to_open
	if _opening and _opening.is_valid():
		_opening.kill()
	if powered:
		# 通电后用缓出曲线（先快后慢）花 0.65 秒把卷帘门升起 176 像素
		_opening = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_opening.tween_property(self, "_shutter_lift", 176.0, 0.65)
	else:
		# 重开恢复锁定时立刻放下卷帘门
		_shutter_lift = 0.0
	queue_redraw()


# 在场景中与 Area2D 的 body_entered 信号相连：机器人到达出口时上报关卡
func _on_body_entered(body: Node2D) -> void:
	if body is WarehousePlayer:
		reached.emit()


# 引擎内置回调：绘制门框、通电状态灯（绿/橙）和随 _shutter_lift 升起的卷帘门板
func _draw() -> void:
	var light := Color("67f6be") if powered else Color("ff9a58")
	draw_rect(Rect2(-74, -120, 148, 210), Color("13212c"))
	draw_rect(Rect2(-68, -114, 136, 204), Color("526470"))
	draw_rect(Rect2(-54, -86, 108, 176), Color("0c1922"))
	draw_rect(Rect2(-48, -106, 96, 10), light)
	for y in range(-84, 90, 16):
		var shutter_y := float(y) - _shutter_lift
		var visible_top := maxf(shutter_y, -84.0)
		var visible_height := shutter_y + 13.0 - visible_top
		if visible_height > 0.0:
			draw_rect(Rect2(-51, visible_top, 102, visible_height), Color("354552"))
	draw_rect(Rect2(-26, -6, 44, 12), light)
	draw_polyline(PackedVector2Array([Vector2(4, -22), Vector2(26, 0), Vector2(4, 22)]), light, 10)
	for x in [-66, 58]:
		draw_rect(Rect2(x, 38, 8, 52), light)
