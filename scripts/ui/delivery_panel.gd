extends ModalPanel
## 投递选择面板。
##
## NPC 交互时若身上有该 NPC 可接收的信件，会先打开此面板。
## 玩家通过方向键 + E/空格选择收信人分支，不同收信人对应不同 branch。
## 选择后由 NPC 播放玩家分支剧情，再调用 StoryDB.deliver_letter() 写存档。

@onready var _root: Control = $Root
@onready var _title_label: Label = $Root/Panel/Margin/VBox/Header/Title
@onready var _options: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Options

var _npc_id := ""
var _npc_name := ""
var _on_selected := Callable()
var _on_chat := Callable()


func _ready() -> void:
	set_process_unhandled_input(true)
	_root.visible = false


func open(
	npc_id: String,
	npc_name: String,
	deliveries: Array,
	on_selected: Callable,
	on_chat: Callable
) -> void:
	if deliveries.is_empty() or not open_modal():
		return

	_npc_id = npc_id
	_npc_name = npc_name
	_on_selected = on_selected
	_on_chat = on_chat
	_title_label.text = "把信交给 %s" % npc_name
	_populate(deliveries)
	call_deferred("_focus_first_button")


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return

	if event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		_close_without_callback()
		return

	if event.is_action_pressed("interact"):
		var focused := get_viewport().gui_get_focus_owner()
		if focused is BaseButton:
			get_viewport().set_input_as_handled()
			(focused as BaseButton).emit_signal("pressed")


func _populate(deliveries: Array) -> void:
	for child in _options.get_children():
		child.free()

	for entry in deliveries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var letter: Dictionary = entry.get("letter", {})
		var branch: Dictionary = entry.get("branch", {})
		var letter_id := str(letter.get("id", ""))
		if letter_id.is_empty():
			continue

		var button := Button.new()
		button.text = "%s  ·  %s" % [
			str(letter.get("title", "")),
			str(branch.get("tone_label", ""))
		]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0.0, 25.0)
		button.pressed.connect(_choose_letter.bind(letter_id))
		_options.add_child(button)

		var description := Label.new()
		description.text = "%s\n分支基调：%s" % [
			str(letter.get("summary", "")),
			str(branch.get("tone_label", ""))
		]
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		description.add_theme_font_size_override("font_size", 8)
		description.add_theme_color_override("font_color", Color("9a9081"))
		_options.add_child(description)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 4.0)
	_options.add_child(spacer)

	var chat_button := Button.new()
	chat_button.text = "先不投递，聊一聊"
	chat_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	chat_button.custom_minimum_size = Vector2(0.0, 25.0)
	chat_button.pressed.connect(_choose_chat)
	_options.add_child(chat_button)


func _choose_letter(letter_id: String) -> void:
	var callback := _on_selected
	_clear_callbacks()
	close_modal()
	if callback.is_valid():
		callback.call(letter_id)


func _choose_chat() -> void:
	var callback := _on_chat
	_clear_callbacks()
	close_modal()
	if callback.is_valid():
		callback.call()


func _close_without_callback() -> void:
	_clear_callbacks()
	close_modal()


func _clear_callbacks() -> void:
	_on_selected = Callable()
	_on_chat = Callable()


func _focus_first_button() -> void:
	for child in _options.get_children():
		if child is Button:
			(child as Button).grab_focus()
			return
