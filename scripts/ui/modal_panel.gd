extends CanvasLayer
## 模态面板基类：负责暂停世界、显示/隐藏 Root 与互斥检查。
##
## 各面板根节点的 process_mode 必须为 ALWAYS，才能在世界暂停时处理关闭输入。
## 打开前会检查 SceneTree.paused，保证同一时间只有一个模态面板。

class_name ModalPanel

var _is_open := false


func is_open() -> bool:
	return _is_open


func open_modal() -> bool:
	if _is_open or get_tree().paused:
		return false

	var root := get_node_or_null("Root") as Control
	if root == null:
		push_error("ModalPanel 缺少 Root Control：%s" % get_path())
		return false

	_is_open = true
	root.visible = true
	get_tree().paused = true
	return true


func close_modal() -> void:
	if not _is_open:
		return

	_is_open = false
	var root := get_node_or_null("Root") as Control
	if root != null:
		root.visible = false
	get_tree().paused = false
