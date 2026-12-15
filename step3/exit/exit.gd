@tool
extends Area2D

signal reached

var powered := false


func update_power(count: int, total: int) -> void:
	powered = count == total
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body is WarehousePlayer:
		reached.emit()


func _draw() -> void:
	var light := Color("67f6be") if powered else Color("ff9a58")
	draw_rect(Rect2(-74, -120, 148, 210), Color("13212c"))
	draw_rect(Rect2(-68, -114, 136, 204), Color("526470"))
	draw_rect(Rect2(-54, -86, 108, 176), Color("0c1922"))
	draw_rect(Rect2(-48, -106, 96, 10), light)
	if not powered:
		for y in range(-84, 90, 16):
			draw_rect(Rect2(-51, y, 102, 13), Color("354552"))
	draw_rect(Rect2(-26, -6, 44, 12), light)
	draw_polyline(PackedVector2Array([Vector2(4, -22), Vector2(26, 0), Vector2(4, 22)]), light, 10)
	for x in [-66, 58]:
		draw_rect(Rect2(x, 38, 8, 52), light)
