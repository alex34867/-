extends Node
## 全局场景切换器。
##
## 负责：淡入淡出遮罩、切换 .tscn、按 spawn_id 把玩家放到目标场景的出生点。
## 场景门口只需要调用：
##   SceneManager.change_scene("res://scenes/world/post_office.tscn", "from_town")

const FADE_DURATION := 0.22
const FADE_COLOR := Color(0.03, 0.025, 0.04, 1.0)

var _fade: ColorRect
var _is_changing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	var layer := CanvasLayer.new()
	layer.name = "SceneTransitionLayer"
	layer.layer = 100
	add_child(layer)

	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(FADE_COLOR.r, FADE_COLOR.g, FADE_COLOR.b, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.visible = false
	layer.add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func is_changing_scene() -> bool:
	return _is_changing


## 切换场景。spawn_id 为空时保留目标场景中玩家节点的默认位置。
func change_scene(scene_path: String, spawn_id: String = "") -> void:
	if _is_changing:
		return

	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_error("目标场景不存在：%s" % scene_path)
		return

	_is_changing = true
	await _fade_to_black()

	var change_error := get_tree().change_scene_to_file(scene_path)
	if change_error != OK:
		push_error("场景切换失败：%s（%s）" % [scene_path, error_string(change_error)])
		await _fade_from_black()
		_is_changing = false
		return

	# change_scene_to_file() 在帧末替换场景，等两帧让新场景完成 _ready 与布局。
	await get_tree().process_frame
	await get_tree().process_frame
	_place_player_at_spawn(spawn_id)

	await _fade_from_black()
	_is_changing = false


func _fade_to_black() -> void:
	_fade.visible = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_DURATION)
	await tween.finished


func _fade_from_black() -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, FADE_DURATION)
	await tween.finished
	_fade.visible = false


func _place_player_at_spawn(spawn_id: String) -> void:
	if spawn_id.is_empty():
		return

	var target_spawn: Node2D = null
	for node in get_tree().get_nodes_in_group("spawn_points"):
		if String(node.get("spawn_id")) == spawn_id:
			target_spawn = node as Node2D
			break

	if target_spawn == null:
		push_warning("没有找到出生点：%s" % spawn_id)
		return

	var player: Node2D = null
	for node in get_tree().get_nodes_in_group("player"):
		player = node as Node2D
		break

	if player == null:
		push_warning("当前场景没有位于 player 组的玩家节点。")
		return

	player.global_position = target_spawn.global_position
	var camera := player.get_node_or_null("Camera2D")
	if camera is Camera2D:
		(camera as Camera2D).reset_smoothing()
