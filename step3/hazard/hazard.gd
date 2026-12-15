@tool
extends Area2D

signal damage_requested(amount: int)


func _on_body_entered(body: Node2D) -> void:
	if body is WarehousePlayer:
		damage_requested.emit(1)


func _draw() -> void:
	draw_rect(Rect2(-34, 2, 68, 9), Color("ff674f"))
	for x in [-30, 20]:
		draw_rect(Rect2(x, -13, 10, 16), Color("ffac5c"))
	var arc := PackedVector2Array([Vector2(-24, -8), Vector2(-6, -20),
		Vector2(-10, -6), Vector2(9, -15), Vector2(6, -4), Vector2(24, -10)])
	draw_polyline(arc, Color("ff634566"), 10)
	draw_polyline(arc, Color("fff1ae"), 4)
