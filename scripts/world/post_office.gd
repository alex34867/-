extends Node2D
## 邮局室内场景的纯代码占位背景。
## 所有颜色块都只是框架阶段的可视占位，不包含美术资源。

const WORLD_SIZE := Vector2(640.0, 360.0)

const FLOOR_COLOR := Color("8d6f50")
const FLOOR_DARK := Color("755a40")
const WALL_COLOR := Color("b8a887")
const WALL_TRIM := Color("6b5441")
const SHELF_COLOR := Color("5a4435")
const COUNTER_COLOR := Color("8c5e3d")
const RUG_COLOR := Color("6f4b4a")
const RUG_INNER := Color("8f6360")
const WINDOW_COLOR := Color("a7c5c9")


func _draw() -> void:
	# 木地板
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), FLOOR_COLOR)
	for y in range(48, 360, 24):
		draw_rect(Rect2(0.0, float(y), 640.0, 1.0), FLOOR_DARK)

	# 上方墙面与踢脚线
	draw_rect(Rect2(0.0, 0.0, 640.0, 44.0), WALL_COLOR)
	draw_rect(Rect2(0.0, 44.0, 640.0, 5.0), WALL_TRIM)

	# 窗
	draw_rect(Rect2(66.0, 66.0, 86.0, 54.0), WALL_TRIM)
	draw_rect(Rect2(72.0, 72.0, 74.0, 42.0), WINDOW_COLOR)
	draw_rect(Rect2(108.0, 72.0, 3.0, 42.0), WALL_TRIM)
	draw_rect(Rect2(72.0, 91.0, 74.0, 3.0), WALL_TRIM)

	# 后墙邮袋架
	draw_rect(Rect2(462.0, 64.0, 112.0, 66.0), SHELF_COLOR)
	for shelf_y in [86.0, 108.0]:
		draw_rect(Rect2(468.0, shelf_y, 100.0, 3.0), Color("d0b98c"))
	for x in [480.0, 504.0, 528.0, 552.0]:
		draw_rect(Rect2(x, 68.0, 16.0, 14.0), Color("c9b083"))

	# 柜台
	draw_rect(Rect2(382.0, 126.0, 140.0, 22.0), COUNTER_COLOR)
	draw_rect(Rect2(388.0, 132.0, 128.0, 3.0), Color("cba778"))

	# 地毯
	draw_rect(Rect2(210.0, 214.0, 220.0, 92.0), RUG_COLOR)
	draw_rect(Rect2(220.0, 222.0, 200.0, 76.0), RUG_INNER)
	draw_rect(Rect2(230.0, 230.0, 180.0, 60.0), RUG_COLOR)

	# 墙上的公告板
	draw_rect(Rect2(240.0, 72.0, 100.0, 58.0), WALL_TRIM)
	draw_rect(Rect2(246.0, 78.0, 88.0, 46.0), Color("cdb98e"))
	for line_y in [87.0, 96.0, 105.0, 114.0]:
		draw_rect(Rect2(252.0, line_y, 76.0, 2.0), Color("7f6b53"))

	# 门口暖灯
	draw_circle(Vector2(320.0, 92.0), 16.0, Color(0.96, 0.82, 0.47, 0.10))
	draw_circle(Vector2(320.0, 92.0), 5.0, Color("f0d88a"))
