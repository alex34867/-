extends Area2D
## 主线终点：巷尾旧信箱。
##
## 所有主线信件完成后，玩家靠近按 E，使用 StoryDB.get_final_ending()
## 计算当前存档下最高优先级的结局，写入存档并打开结局面板。

@export var prompt_text: String = "E  收束今日的邮路"

@onready var _prompt: Label = $Prompt

var _player_inside := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	GameState.state_changed.connect(_refresh_prompt)
	set_process_unhandled_input(true)
	_prompt.text = prompt_text
	_prompt.visible = false
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _player_inside or not StoryDB.is_mainline_ready():
		return
	if not event.is_action_pressed("interact"):
		return

	get_viewport().set_input_as_handled()
	_trigger_ending()


func _trigger_ending() -> void:
	var ending := StoryDB.get_final_ending()
	if ending.is_empty():
		push_warning("主线已完成，但没有任何结局条件成立。")
		return

	GameState.unlock_ending(str(ending.get("id", "")))
	GameState.autosave("ending")
	EndingPanel.open_ending(ending)


func _refresh_prompt() -> void:
	_prompt.visible = _player_inside and StoryDB.is_mainline_ready()


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = true
	_refresh_prompt()


func _on_body_exited(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = false
	_prompt.visible = false


func _draw() -> void:
	# 巷尾旧信箱的纯色块占位。
	draw_rect(Rect2(-2.0, -16.0, 4.0, 16.0), Color("4b3930"))
	draw_rect(Rect2(-13.0, -34.0, 26.0, 20.0), Color("53636a"))
	draw_rect(Rect2(-13.0, -38.0, 26.0, 5.0), Color("6f8389"))
	draw_rect(Rect2(-9.0, -29.0, 18.0, 3.0), Color("1f2528"))
	draw_rect(Rect2(9.0, -44.0, 8.0, 9.0), Color("b45b45"))
	draw_rect(Rect2(10.0, -42.0, 3.0, 4.0), Color("e7c77c"))
