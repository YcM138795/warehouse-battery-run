@tool
extends StaticBody2D


func _draw() -> void:
	draw_rect(Rect2(-70, -36, 140, 72), Color("302e30"))
	draw_rect(Rect2(-67, -33, 134, 66), Color("9d572d"))
	draw_rect(Rect2(-67, -33, 134, 7), Color("ffce76"))
	draw_rect(Rect2(-67, 24, 134, 7), Color("d48842"))
	for x in [-63, 1]:
		draw_rect(Rect2(x, -23, 61, 44), Color("78412b"))
		draw_line(Vector2(x + 4, 17), Vector2(x + 56, -19), Color("b77237"), 7)
		draw_line(Vector2(x + 4, -19), Vector2(x + 56, 17), Color("e0a452"), 7)
	for x in [-67, -4, 59]:
		draw_rect(Rect2(x, -26, 8, 50), Color("d99548"))
		for y in [-22, 15]:
			draw_rect(Rect2(x + 2, y, 4, 4), Color("593f34"))
