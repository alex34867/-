extends Control
## 标题页与结局画廊。
##
## 标题页读取已解锁的结局，允许玩家回看结局文本、查看尚未解锁的槽位。
## 画廊数据来自 endings.json + 存档 ending_progress；不联网。

@onready var _main_panel: Control = $MainPanel
@onready var _gallery_root: Control = $GalleryRoot
@onready var _save_summary: Label = $MainPanel/Margin/VBox/SaveSummary
@onready var _gallery_summary: Label = $GalleryRoot/GalleryPanel/Margin/VBox/Summary
@onready var _ending_list: VBoxContainer = $GalleryRoot/GalleryPanel/Margin/VBox/Content/Scroll/EndingList
@onready var _detail_label: Label = $GalleryRoot/GalleryPanel/Margin/VBox/Content/DetailBox/Detail
@onready var _start_button: Button = $MainPanel/Margin/VBox/Buttons/StartButton
@onready var _gallery_button: Button = $MainPanel/Margin/VBox/Buttons/GalleryButton
@onready var _close_button: Button = $GalleryRoot/GalleryPanel/Margin/VBox/CloseButton


func _ready() -> void:
	HUD.set_hud_visible(false)
	AudioManager.play_ambience("bookstore_quiet")
	_gallery_root.visible = false
	_main_panel.visible = true
	_refresh_save_summary()
	_start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not _gallery_root.visible:
		return
	if event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		_close_gallery()


func _refresh_save_summary() -> void:
	var has_save := GameState.has_save_file()
	if has_save:
		_save_summary.text = "旅程记录    信件 %d    邮票 %d    结局 %d" % [
			GameState.get_completed_letter_count(),
			GameState.get_stamp_count(),
			GameState.get_unlocked_ending_count()
		]
	else:
		_save_summary.text = "尚无旅程记录"


func _on_start_pressed() -> void:
	HUD.set_hud_visible(true)
	SceneManager.change_scene("res://scenes/world/town.tscn")


func _on_gallery_pressed() -> void:
	_main_panel.visible = false
	_gallery_root.visible = true
	_populate_gallery()
	call_deferred("_focus_first_ending")


func _focus_first_ending() -> void:
	for child in _ending_list.get_children():
		if child is Button:
			(child as Button).grab_focus()
			return
	_close_button.grab_focus()


func _close_gallery() -> void:
	_gallery_root.visible = false
	_main_panel.visible = true
	_gallery_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _populate_gallery() -> void:
	for child in _ending_list.get_children():
		child.free()

	var endings := StoryDB.get_all_endings()
	var unlocked_count := 0
	for ending in endings:
		var ending_id := str(ending.get("id", ""))
		var unlocked := GameState.is_ending_unlocked(ending_id)
		if unlocked:
			unlocked_count += 1

		var tone := str(ending.get("tone", ""))
		var is_hidden := bool(ending.get("hidden", false))
		var label: String
		if unlocked:
			label = "✓ %s  ·  %s" % [str(ending.get("title", "")), tone]
		else:
			label = "？ 未解锁  ·  %s" % ("隐藏结局" if is_hidden else tone)

		var button := Button.new()
		button.text = label
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 28)
		button.pressed.connect(_show_ending_detail.bind(ending, unlocked))
		_ending_list.add_child(button)

	_gallery_summary.text = "已解锁 %d / %d    选择一项查看" % [unlocked_count, endings.size()]
	_detail_label.text = "从左侧选择一项结局。"


func _show_ending_detail(ending: Dictionary, unlocked: bool) -> void:
	if unlocked:
		_detail_label.text = "%s\n基调 · %s\n\n%s" % [
			str(ending.get("title", "")),
			str(ending.get("tone", "")),
			str(ending.get("description", ""))
		]
	else:
		_detail_label.text = "尚未解锁\n\n不同的收信人选择、普通/隐藏线索与隐藏信件会改变最终结局。"
