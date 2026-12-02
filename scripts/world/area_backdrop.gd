extends Node2D
## 新区域的纯色 tile 占位背景。
## 不引用任何图片：用 32px 色块、简单矩形和少量圆形组成可替换的占位场景。
## 正式美术阶段可删除本脚本，替换为 TileMapLayer + 色块图集或手绘 tile。

const TILE := 32

@export_enum("alley", "bookstore", "dock", "ferry") var style: String = "alley"


func _draw() -> void:
	match style:
		"alley":
			_draw_alley()
		"bookstore":
			_draw_bookstore()
		"dock":
			_draw_dock()
		"ferry":
			_draw_ferry()


func _draw_alley() -> void:
	_draw_tiles(Rect2(0, 0, 640, 360), Color("7b8567"), Color("727c60"))
	_draw_tiles(Rect2(0, 0, 152, 360), Color("54778a"), Color("4c6f82"))
	for y in range(24, 340, 54):
		draw_rect(Rect2(18.0 + float(y % 4) * 4.0, float(y), 104.0, 2.0), Color(0.72, 0.85, 0.86, 0.24))

	# 河岸石沿
	draw_rect(Rect2(146, 0, 12, 360), Color("9a8f75"))
	draw_rect(Rect2(158, 0, 8, 360), Color("676f5c"))

	# 纵向石板路与两条出口
	_draw_tiles(Rect2(270, 0, 100, 360), Color("b4a27f"), Color("aa9877"))
	_draw_tiles(Rect2(0, 155, 640, 76), Color("b4a27f"), Color("aa9877"))

	# 旧书店立面
	draw_rect(Rect2(470, 55, 150, 140), Color("8f6a4e"))
	draw_rect(Rect2(464, 40, 162, 22), Color("5e4134"))
	draw_rect(Rect2(482, 82, 126, 78), Color("a18160"))
	draw_rect(Rect2(498, 92, 50, 32), Color("d7c391"))
	draw_rect(Rect2(520, 92, 3, 32), Color("6e533d"))
	draw_rect(Rect2(562, 92, 30, 32), Color("d7c391"))
	draw_rect(Rect2(535, 145, 22, 50), Color("523b31"))
	# 店铺招牌底板
	draw_rect(Rect2(492, 62, 106, 18), Color("e0c98f"))
	draw_rect(Rect2(494, 64, 102, 14), Color("8b704f"))

	_draw_lantern(Vector2(230, 170))
	_draw_lantern(Vector2(390, 260))
	_draw_reeds(Vector2(90, 280))
	_draw_reeds(Vector2(70, 190))


func _draw_bookstore() -> void:
	_draw_tiles(Rect2(0, 0, 640, 360), Color("806246"), Color("75583e"))
	# 墙与窗
	draw_rect(Rect2(0, 0, 640, 60), Color("b6a27d"))
	draw_rect(Rect2(0, 54, 640, 6), Color("5d4635"))
	draw_rect(Rect2(72, 78, 110, 52), Color("5b4634"))
	draw_rect(Rect2(78, 84, 98, 40), Color("b9c4a8"))
	draw_rect(Rect2(126, 84, 3, 40), Color("5b4634"))
	draw_rect(Rect2(78, 102, 98, 3), Color("5b4634"))

	# 书架
	draw_rect(Rect2(470, 80, 130, 150), Color("533b2c"))
	for shelf_y in [112.0, 148.0, 184.0, 220.0]:
		draw_rect(Rect2(478, shelf_y, 114, 4), Color("d3b582"))
	for x in [486.0, 510.0, 534.0, 558.0, 582.0]:
		for y in [88.0, 124.0, 160.0, 196.0]:
			draw_rect(Rect2(x, y, 18, 22), Color("8d6b4a"))
			draw_rect(Rect2(x + 2, y + 2, 14, 18), Color("c6a473"))

	# 柜台与地毯
	draw_rect(Rect2(330, 122, 150, 22), Color("7c593c"))
	draw_rect(Rect2(338, 128, 134, 4), Color("c6a473"))
	draw_rect(Rect2(170, 220, 230, 86), Color("6d4c48"))
	draw_rect(Rect2(182, 230, 206, 66), Color("8a6260"))
	draw_rect(Rect2(195, 242, 180, 42), Color("6d4c48"))
	_draw_lantern(Vector2(320, 94))


func _draw_dock() -> void:
	_draw_tiles(Rect2(0, 0, 640, 360), Color("496e7e"), Color("416676"))
	# 中央木桥
	_draw_tiles(Rect2(278, 0, 84, 108), Color("8a6b4b"), Color("7d6043"))
	draw_rect(Rect2(274, 98, 92, 8), Color("4c372b"))
	# 码头木面
	_draw_tiles(Rect2(0, 100, 640, 202), Color("8a6b4b"), Color("7e6044"))
	draw_rect(Rect2(0, 100, 640, 8), Color("5a4030"))
	draw_rect(Rect2(0, 294, 640, 8), Color("5a4030"))
	for x in range(40, 620, 76):
		draw_rect(Rect2(float(x), 108.0, 3.0, 184.0), Color("6e523a"))

	# 水面波纹
	for y in range(16, 84, 24):
		draw_rect(Rect2(30.0 + float(y % 5) * 6.0, float(y), 210.0, 2.0), Color(0.68, 0.82, 0.85, 0.25))
		draw_rect(Rect2(390.0 + float(y % 7) * 4.0, float(y), 190.0, 2.0), Color(0.68, 0.82, 0.85, 0.25))
	for y in range(316, 354, 18):
		draw_rect(Rect2(24.0 + float(y % 8) * 3.0, float(y), 560.0, 2.0), Color(0.68, 0.82, 0.85, 0.22))

	# 货箱与缆桩
	draw_rect(Rect2(90, 160, 42, 32), Color("6c5138"))
	draw_rect(Rect2(94, 164, 34, 5), Color("b08b5e"))
	draw_rect(Rect2(500, 250, 50, 30), Color("6c5138"))
	draw_rect(Rect2(506, 256, 38, 5), Color("b08b5e"))
	for x in [60.0, 580.0]:
		draw_rect(Rect2(x, 206, 12, 26), Color("4f3b2e"))
		draw_circle(Vector2(x + 6.0, 208.0), 7.0, Color("6b5138"))
	_draw_lantern(Vector2(340, 176))


func _draw_ferry() -> void:
	_draw_tiles(Rect2(0, 0, 640, 360), Color("33445a"), Color("2d3d51"))
	for y in range(22, 340, 34):
		draw_rect(Rect2(24.0 + float(y % 9) * 6.0, float(y), 590.0, 2.0), Color(0.55, 0.7, 0.82, 0.16))

	# 旧木码头与船
	draw_rect(Rect2(0, 222, 270, 138), Color("5b4635"))
	for x in range(0, 270, 32):
		draw_rect(Rect2(float(x), 222.0, 2.0, 138.0), Color("453225"))
	draw_rect(Rect2(210, 190, 190, 44), Color("674b34"))
	draw_rect(Rect2(226, 174, 22, 20), Color("513929"))
	draw_rect(Rect2(350, 158, 8, 38), Color("4b3526"))
	draw_rect(Rect2(340, 150, 28, 9), Color("5d4430"))
	draw_circle(Vector2(354, 144), 20.0, Color(0.95, 0.78, 0.43, 0.08))
	draw_circle(Vector2(354, 144), 6.0, Color("efd58b"))

	# 芦苇与夜灯
	_draw_reeds(Vector2(92, 200))
	_draw_reeds(Vector2(130, 214))
	_draw_reeds(Vector2(560, 270))
	draw_rect(Rect2(420, 94, 6, 44), Color("4f3a2c"))
	draw_circle(Vector2(423, 90), 6.0, Color("efd58b"))
	draw_circle(Vector2(423, 90), 28.0, Color(0.95, 0.8, 0.47, 0.06))


func _draw_tiles(rect: Rect2, color_a: Color, color_b: Color) -> void:
	var start_x := int(floor(rect.position.x / TILE)) * TILE
	var start_y := int(floor(rect.position.y / TILE)) * TILE
	for y in range(start_y, int(rect.end.y), TILE):
		for x in range(start_x, int(rect.end.x), TILE):
			var checker := ((x / TILE) + (y / TILE)) % 2 == 0
			draw_rect(Rect2(x, y, TILE, TILE), color_a if checker else color_b)


func _draw_lantern(position: Vector2) -> void:
	draw_rect(Rect2(position.x - 2.0, position.y - 18.0, 4.0, 20.0), Color("4b372b"))
	draw_rect(Rect2(position.x - 7.0, position.y - 30.0, 14.0, 14.0), Color("6b4b33"))
	draw_rect(Rect2(position.x - 5.0, position.y - 28.0, 10.0, 10.0), Color("efd58b"))
	draw_circle(position + Vector2(0, -23), 22.0, Color(0.95, 0.82, 0.5, 0.08))


func _draw_reeds(position: Vector2) -> void:
	draw_rect(Rect2(position.x - 8.0, position.y - 24.0, 2.0, 24.0), Color("5d6f4e"))
	draw_rect(Rect2(position.x, position.y - 30.0, 2.0, 30.0), Color("6d7f59"))
	draw_rect(Rect2(position.x + 8.0, position.y - 20.0, 2.0, 20.0), Color("56684a"))
