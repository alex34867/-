extends Node2D
## 玩家交互提示图标。
## 普通：米色对话气泡；隐藏线索可触发：紫色菱形“秘密”符号。
## 只用 draw_* 绘制，无纹理。

var _is_secret := false


func set_secret(value: bool) -> void:
	if _is_secret == value:
		return
	_is_secret = value
	queue_redraw()


func is_secret_prompt() -> bool:
	return _is_secret


func _draw() -> void:
	if _is_secret:
		draw_circle(Vector2.ZERO, 16.0, Color(0.72, 0.52, 0.9, 0.1))
		var diamond := PackedVector2Array([
			Vector2(0, -11), Vector2(9, 0), Vector2(0, 11), Vector2(-9, 0)
		])
		draw_colored_polygon(diamond, Color("6d4f8e"))
		var outline := PackedVector2Array([
			Vector2(0, -11), Vector2(9, 0), Vector2(0, 11), Vector2(-9, 0), Vector2(0, -11)
		])
		draw_polyline(outline, Color("d9c2f0"), 1.5)
		draw_rect(Rect2(-1.0, -6.0, 2.0, 6.0), Color("f1ddff"))
		draw_rect(Rect2(-1.0, 2.0, 2.0, 2.0), Color("f1ddff"))
		draw_rect(Rect2(-15.0, -1.0, 3.0, 2.0), Color("c9a8e8"))
		draw_rect(Rect2(12.0, -1.0, 3.0, 2.0), Color("c9a8e8"))
		return

	# 对话气泡
	draw_rect(Rect2(-11.0, -9.0, 22.0, 14.0), Color("322824"))
	draw_rect(Rect2(-10.0, -8.0, 20.0, 12.0), Color("efe1bd"))
	var tail := PackedVector2Array([
		Vector2(-4, 3), Vector2(2, 3), Vector2(-1, 8)
	])
	draw_colored_polygon(tail, Color("efe1bd"))
	draw_rect(Rect2(-6.0, -4.0, 2.0, 2.0), Color("5b4940"))
	draw_rect(Rect2(-1.0, -4.0, 2.0, 2.0), Color("5b4940"))
	draw_rect(Rect2(4.0, -4.0, 2.0, 2.0), Color("5b4940"))
