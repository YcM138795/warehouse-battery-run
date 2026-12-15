@tool
extends Area2D

signal collected(points: int)

@export var points := 100


func _on_body_entered(body: Node2D) -> void:
	if visible and body is WarehousePlayer:
		hide()
		collected.emit(points)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 39, Color("49f6b216"))
	draw_rect(Rect2(-9, -31, 18, 8), Color("bafcef"))
	draw_rect(Rect2(-21, -25, 42, 54), Color("102b32"))
	draw_rect(Rect2(-18, -22, 36, 48), Color("abffe2"))
	draw_rect(Rect2(-14, -18, 28, 40), Color("156554"))
	for y in [-14, -2, 10]:
		draw_rect(Rect2(-11, y, 22, 9), Color("61f6b6"))
	draw_rect(Rect2(-11, -14, 5, 33), Color("ffffff44"))
