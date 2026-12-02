extends CanvasLayer
## 极简 HUD：显示存档进度摘要、操作提示与存档/读档反馈。
## 全部由代码/主题绘制，不需要美术资源。

@onready var _root: Control = $Root
@onready var _status_label: Label = $Root/Status
@onready var _help_label: Label = $Root/Help
@onready var _toast_label: Label = $Root/Toast
@onready var _toast_timer: Timer = $ToastTimer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.state_changed.connect(_refresh)
	GameState.game_saved.connect(_on_game_saved)
	GameState.game_loaded.connect(_on_game_loaded)
	GameState.save_failed.connect(_on_save_failed)
	GameState.load_failed.connect(_on_load_failed)
	WorldClock.time_changed.connect(_on_time_changed)

	_help_label.text = "WASD 移动   E 互动   B 背包   C 邮票   T 昼夜   F5/F9 存读档"
	_toast_label.visible = false
	_toast_timer.timeout.connect(_on_toast_timeout)
	_refresh()


func show_notice(message: String) -> void:
	_show_toast(message)


func set_hud_visible(value: bool) -> void:
	_root.visible = value


func _refresh() -> void:
	_status_label.text = "时辰 %s    邮票 %d    信件 %d    结局 %d    线索 %d    选择 %d" % [
		WorldClock.get_period_label(),
		GameState.get_stamp_count(),
		GameState.get_completed_letter_count(),
		GameState.get_unlocked_ending_count(),
		GameState.get_hidden_clue_count(),
		GameState.get_choice_count()
	]


func _on_time_changed(_period: String) -> void:
	_refresh()


func _show_toast(message: String) -> void:
	_toast_label.text = message
	_toast_label.visible = true
	_toast_timer.start(2.2)


func _on_toast_timeout() -> void:
	_toast_label.visible = false


func _on_game_saved(_save_path: String) -> void:
	_show_toast("已保存到 user://saves/savegame.json")
	_refresh()


func _on_game_loaded(_save_path: String) -> void:
	_show_toast("已读取本地存档")
	_refresh()


func _on_save_failed(message: String) -> void:
	_show_toast(message)


func _on_load_failed(message: String) -> void:
	_show_toast(message)
