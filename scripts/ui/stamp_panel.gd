extends ModalPanel
## 邮票图鉴：展示全部邮票槽位，区分普通与隐藏信件专属。
## 已获得的邮票显示名称/描述；未获得的仅显示占位。
## 所有邮票数据来自 data/story/stamps.json。

@onready var _root: Control = $Root
@onready var _summary_label: Label = $Root/Panel/Margin/VBox/Summary
@onready var _content: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Content


func _ready() -> void:
	set_process_unhandled_input(true)
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_stamps"):
		get_viewport().set_input_as_handled()
		if is_open():
			close_panel()
		else:
			open_panel()
		return

	if is_open() and event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		close_panel()


func open_panel() -> void:
	if not _is_gameplay_scene():
		return
	if not open_modal():
		return
	_populate()


func _is_gameplay_scene() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.is_in_group("gameplay_world")


func close_panel() -> void:
	close_modal()


func _populate() -> void:
	for child in _content.get_children():
		child.free()

	var album := StoryDB.get_stamp_album()
	var unlocked_count := 0
	for stamp in album:
		if bool(stamp.get("unlocked", false)):
			unlocked_count += 1
	_summary_label.text = "已收集 %d / %d" % [unlocked_count, album.size()]

	_add_section("普通邮票")
	_add_stamp_group(album, "normal")
	_add_section("隐藏信件专属")
	_add_stamp_group(album, "hidden_exclusive")


func _add_stamp_group(album: Array, stamp_type: String) -> void:
	var found := false
	for stamp in album:
		if str(stamp.get("type", "")) != stamp_type:
			continue
		found = true
		var unlocked := bool(stamp.get("unlocked", false))
		var accent := Color.from_string(str(stamp.get("accent_color", "")), Color("c9b28a"))
		var name_text := str(stamp.get("name", "")) if unlocked else "？？？"
		_add_item(name_text, accent if unlocked else Color("6f675d"))
		if unlocked:
			_add_body(str(stamp.get("description", "")), Color("d8d0bd"))
		else:
			_add_body("尚未获得。完成对应信件后自动收入图鉴。", Color("7d756a"))

	if not found:
		_add_body("暂无此类邮票。", Color("7d756a"))


func _add_section(text: String) -> void:
	var separator := HSeparator.new()
	_content.add_child(separator)

	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("e0b861"))
	_content.add_child(label)


func _add_item(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", color)
	_content.add_child(label)


func _add_body(text: String, color: Color) -> void:
	if text.strip_edges().is_empty():
		return
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", color)
	_content.add_child(label)
