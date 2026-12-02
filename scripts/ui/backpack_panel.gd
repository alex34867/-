extends ModalPanel
## 信使背包：只读面板。
## 展示当前可投递的信件、每封信的描述/合法收信人，以及已解锁线索。
## 所有内容实时来自 StoryDB + 存档，不写死剧情。

@onready var _root: Control = $Root
@onready var _summary_label: Label = $Root/Panel/Margin/VBox/Summary
@onready var _content: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Content


func _ready() -> void:
	set_process_unhandled_input(true)
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_backpack"):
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

	var pending := StoryDB.get_pending_letters()
	var clues := StoryDB.get_unlocked_clues()
	_summary_label.text = "待投递 %d    已解锁线索 %d" % [pending.size(), clues.size()]

	_add_section("待投递信件")
	if pending.is_empty():
		_add_body("暂时没有待投递的信件。", Color("8b8172"))
	else:
		for letter in pending:
			var hidden_prefix := "【隐藏】" if bool(letter.get("is_hidden", false)) else ""
			_add_item("%s%s" % [hidden_prefix, str(letter.get("title", ""))], Color("efd38c"))
			_add_body(str(letter.get("summary", "")), Color("d8d0bd"))
			_add_body("可交给：%s" % _recipient_text(letter), Color("9fc3a6"))

	_add_section("已解锁线索")
	if clues.is_empty():
		_add_body("尚未发现任何线索。\n与居民交谈，或留意不同时段。", Color("8b8172"))
	else:
		for clue in clues:
			var title := str(clue.get("title", ""))
			var letter_title := str(clue.get("letter_title", ""))
			var type_label := "隐藏" if str(clue.get("clue_type", "")) == "hidden" else "普通"
			_add_item("◆ [%s线索] %s  ·  %s" % [type_label, title, letter_title], Color("d8b6e8"))
			_add_body(str(clue.get("description", "")), Color("d8d0bd"))


func _recipient_text(letter: Dictionary) -> String:
	var parts: PackedStringArray = []
	var recipients: Variant = letter.get("recipients", [])
	if typeof(recipients) == TYPE_ARRAY:
		for branch in recipients:
			if typeof(branch) != TYPE_DICTIONARY:
				continue
			var npc := StoryDB.get_npc(str(branch.get("npc_id", "")))
			var npc_name := str(npc.get("name", branch.get("npc_id", "")))
			parts.append("%s（%s）" % [npc_name, str(branch.get("tone_label", ""))])
	return "、".join(parts) if not parts.is_empty() else "暂无"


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
