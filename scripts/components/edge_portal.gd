extends Area2D
## 边缘传送门：玩家走进区域后自动切换场景。
##
## target_scene / target_spawn 对应 SceneManager 的目标场景与出生点。
## required_area_id 非空时，该传送门默认不可见、不可触发；
## 当已完成信件通过 unlocks_areas 声明解锁该区域后，才显示并启用。

@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn: String = "default"
@export var required_area_id: String = ""
@export var edge_label: String = "继续前行"

var _active := true
var _switching := false

@onready var _label: Label = $Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	GameState.state_changed.connect(_refresh_activation)
	StoryDB.database_reloaded.connect(_refresh_activation)
	_label.text = edge_label
	_apply_activation(_should_be_active(), true)
	queue_redraw()


func _should_be_active() -> bool:
	if required_area_id.strip_edges().is_empty():
		return true
	return StoryDB.is_area_unlocked(required_area_id)


func _refresh_activation() -> void:
	_apply_activation(_should_be_active(), false)


func _apply_activation(active: bool, initial: bool) -> void:
	var was_active := _active
	_active = active
	visible = active
	monitoring = active
	_label.visible = active
	queue_redraw()

	if active and not was_active and not initial:
		HUD.show_notice("新的道路已开启")


func _on_body_entered(body: Node) -> void:
	if not _active or _switching:
		return
	if not body.is_in_group("player"):
		return
	if SceneManager.is_changing_scene():
		return
	if target_scene.is_empty():
		push_warning("边缘传送门没有配置 target_scene：%s" % get_path())
		return

	_switching = true
	SceneManager.change_scene(target_scene, target_spawn)


func _draw() -> void:
	# 纯色边缘指示条，正式美术阶段可替换成路牌或箭头 Sprite。
	var rect := Rect2(-50.0, -12.0, 100.0, 24.0)
	draw_rect(rect, Color(0.16, 0.13, 0.12, 0.88))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 2.0)), Color("d6b36a"))
	draw_rect(Rect2(rect.position + Vector2(0.0, 22.0), Vector2(rect.size.x, 2.0)), Color("543f31"))
	draw_rect(Rect2(-3.0, -6.0, 6.0, 10.0), Color("e7c77c"))
	draw_rect(Rect2(-1.0, -13.0, 2.0, 8.0), Color("e7c77c"))
