extends Node2D
## 主小镇场景的纯代码占位背景。
##
## 当前没有任何 PNG / 图集 / TileMap 资源，建筑、路面、树木都由色块绘出。
## 美术阶段可以直接删除 _draw()，改用 TileMapLayer、Sprite2D 与真实碰撞体；
## 子节点（玩家、NPC、传送门、出生点）的位置与逻辑不需要改动。

const WORLD_SIZE := Vector2(640.0, 360.0)

const GRASS_COLOR := Color("7f8b62")
const GRASS_DARK := Color("6d7854")
const PATH_COLOR := Color("c9b28a")
const PATH_EDGE := Color("ad9671")
const WALL_WARM := Color("b57c58")
const WALL_BLUE := Color("748f92")
const WALL_PALE := Color("a89778")
const ROOF_COLOR := Color("674338")
const ROOF_DARK := Color("51342c")
const SIGN_COLOR := Color("e8d6aa")
const WINDOW_COLOR := Color("efd58b")
const DOOR_COLOR := Color("513a30")
const TREE_COLOR := Color("536b47")
const TREE_DARK := Color("42573a")


func _draw() -> void:
	# 草地底色与轻微深浅斑块
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), GRASS_COLOR)
	for patch in [
		Rect2(24.0, 42.0, 90.0, 30.0),
		Rect2(250.0, 300.0, 120.0, 28.0),
		Rect2(390.0, 58.0, 20.0, 70.0),
		Rect2(600.0, 80.0, 20.0, 80.0)
	]:
		draw_rect(patch, GRASS_DARK)

	# 横向巷弄 + 纵向小路 + 两个门前支路
	draw_rect(Rect2(0.0, 178.0, 640.0, 74.0), PATH_COLOR)
	draw_rect(Rect2(284.0, 0.0, 72.0, 360.0), PATH_COLOR)
	draw_rect(Rect2(135.0, 145.0, 24.0, 56.0), PATH_COLOR)
	draw_rect(Rect2(486.0, 145.0, 28.0, 56.0), PATH_COLOR)

	# 路面边缘线
	draw_rect(Rect2(0.0, 178.0, 640.0, 3.0), PATH_EDGE)
	draw_rect(Rect2(0.0, 249.0, 640.0, 3.0), PATH_EDGE)
	draw_rect(Rect2(284.0, 0.0, 3.0, 360.0), PATH_EDGE)
	draw_rect(Rect2(353.0, 0.0, 3.0, 360.0), PATH_EDGE)

	_draw_house(Rect2(60.0, 45.0, 170.0, 105.0), WALL_WARM)
	_draw_house(Rect2(420.0, 40.0, 160.0, 110.0), WALL_BLUE)
	_draw_house(Rect2(35.0, 258.0, 105.0, 70.0), WALL_PALE)
	_draw_house(Rect2(500.0, 258.0, 105.0, 70.0), WALL_PALE)

	# 招牌底板，文字由场景里的 Label 叠加（便于以后替换字体或本地化）。
	draw_rect(Rect2(116.0, 72.0, 58.0, 16.0), SIGN_COLOR)
	draw_rect(Rect2(466.0, 70.0, 68.0, 16.0), SIGN_COLOR)

	_draw_tree(Vector2(247.0, 56.0))
	_draw_tree(Vector2(613.0, 226.0))
	_draw_tree(Vector2(20.0, 222.0))

	# 几粒小花，纯装饰。
	for point in [
		Vector2(75.0, 195.0), Vector2(220.0, 238.0), Vector2(310.0, 120.0),
		Vector2(392.0, 286.0), Vector2(566.0, 186.0), Vector2(270.0, 66.0)
	]:
		draw_rect(Rect2(point, Vector2(2.0, 2.0)), Color("e5c36a"))


func _draw_house(rect: Rect2, wall_color: Color) -> void:
	# 投影
	draw_rect(Rect2(rect.position + Vector2(4.0, 6.0), rect.size), Color(0.08, 0.07, 0.06, 0.16))

	# 墙体
	draw_rect(rect, wall_color)
	draw_rect(Rect2(rect.position + Vector2(0.0, rect.size.y - 8.0), Vector2(rect.size.x, 8.0)), wall_color.darkened(0.12))

	# 屋顶
	draw_rect(Rect2(rect.position + Vector2(-4.0, -12.0), Vector2(rect.size.x + 8.0, 16.0)), ROOF_COLOR)
	draw_rect(Rect2(rect.position + Vector2(-4.0, -2.0), Vector2(rect.size.x + 8.0, 4.0)), ROOF_DARK)

	# 门
	var door_rect := Rect2(
		rect.position.x + rect.size.x * 0.5 - 8.0,
		rect.end.y - 24.0,
		16.0,
		24.0
	)
	draw_rect(door_rect, DOOR_COLOR)
	draw_rect(Rect2(door_rect.position + Vector2(2.0, 2.0), door_rect.size - Vector2(4.0, 0.0)), Color("876346"))

	# 两扇窗
	for window_x in [rect.position.x + 20.0, rect.end.x - 40.0]:
		draw_rect(Rect2(window_x, rect.position.y + 32.0, 20.0, 16.0), ROOF_DARK)
		draw_rect(Rect2(window_x + 2.0, rect.position.y + 34.0, 16.0, 12.0), WINDOW_COLOR)


func _draw_tree(position: Vector2) -> void:
	draw_rect(Rect2(position.x - 2.0, position.y - 8.0, 4.0, 10.0), Color("5d4533"))
	draw_rect(Rect2(position.x - 12.0, position.y - 24.0, 24.0, 18.0), TREE_DARK)
	draw_rect(Rect2(position.x - 8.0, position.y - 31.0, 16.0, 12.0), TREE_COLOR)
	draw_rect(Rect2(position.x - 4.0, position.y - 34.0, 8.0, 6.0), TREE_COLOR)
