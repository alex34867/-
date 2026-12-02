extends ModalPanel
## 结局面板：展示 StoryDB.get_final_ending() 选出的结局。
## 文本来自 endings.json；面板只负责排版与关闭。

@onready var _root: Control = $Root
@onready var _accent: ColorRect = $Root/Panel/Margin/VBox/Accent
@onready var _hidden_badge: Label = $Root/Panel/Margin/VBox/HiddenBadge
@onready var _title_label: Label = $Root/Panel/Margin/VBox/Title
@onready var _tone_label: Label = $Root/Panel/Margin/VBox/Tone
@onready var _description_label: Label = $Root/Panel/Margin/VBox/Description
@onready var _stats_label: Label = $Root/Panel/Margin/VBox/Stats
@onready var _leave_button: Button = $Root/Panel/Margin/VBox/Actions/LeaveButton
@onready var _title_button: Button = $Root/Panel/Margin/VBox/Actions/TitleButton


func _ready() -> void:
	set_process_unhandled_input(true)
	_root.visible = false
	_leave_button.pressed.connect(_leave_game)
	_title_button.pressed.connect(_return_to_title)


func open_ending(ending: Dictionary) -> void:
	if ending.is_empty() or not open_modal():
		return

	var accent := Color.from_string(str(ending.get("accent_color", "")), Color("e0b861"))
	_accent.color = accent
	_title_label.text = str(ending.get("title", ""))
	_title_label.add_theme_color_override("font_color", accent)
	_tone_label.text = "基调 · %s" % str(ending.get("tone", ""))

	var is_hidden := bool(ending.get("hidden", false))
	_hidden_badge.visible = is_hidden
	_hidden_badge.text = "隐藏结局"
	_hidden_badge.add_theme_color_override("font_color", accent)

	_description_label.text = str(ending.get("description", ""))
	_stats_label.text = "隐藏线索 %d    隐藏信件 %d / %d    专属邮票 %d / %d" % [
		GameState.get_hidden_clue_count(),
		_count_completed_hidden_letters(),
		_count_hidden_letters(),
		_count_unlocked_hidden_stamps(),
		_count_hidden_stamps()
	]
	call_deferred("_focus_leave_button")


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return

	if event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		_leave_game()
		return

	if event.is_action_pressed("interact"):
		var focused := get_viewport().gui_get_focus_owner()
		if focused is BaseButton:
			get_viewport().set_input_as_handled()
			(focused as BaseButton).emit_signal("pressed")


func _focus_leave_button() -> void:
	_leave_button.grab_focus()


func _leave_game() -> void:
	close_modal()


func _return_to_title() -> void:
	close_modal()
	HUD.set_hud_visible(false)
	SceneManager.change_scene("res://scenes/ui/title_screen.tscn")


func _count_hidden_letters() -> int:
	var count := 0
	for letter in StoryDB.letters:
		if bool(letter.get("is_hidden", false)):
			count += 1
	return count


func _count_completed_hidden_letters() -> int:
	var count := 0
	for letter in StoryDB.letters:
		if bool(letter.get("is_hidden", false)) and GameState.is_letter_completed(str(letter.get("id", ""))):
			count += 1
	return count


func _count_hidden_stamps() -> int:
	var count := 0
	for stamp in StoryDB.stamps:
		if str(stamp.get("type", "")) == "hidden_exclusive":
			count += 1
	return count


func _count_unlocked_hidden_stamps() -> int:
	var count := 0
	for stamp in StoryDB.stamps:
		if str(stamp.get("type", "")) == "hidden_exclusive" and GameState.has_stamp(str(stamp.get("id", ""))):
			count += 1
	return count
