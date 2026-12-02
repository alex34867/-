extends Area2D
## 场景切换节点：玩家站进门口区域后按 interact 前往目标场景。
##
## 在 Inspector 里设置 target_scene 与 target_spawn；
## target_spawn 对应目标场景 SpawnPoint 节点的 spawn_id。

@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn: String = "default"
@export var prompt_text: String = "E  进入"

@onready var _prompt: Label = $Prompt

var _player_inside := false
var _transitioning := false


func _ready() -> void:
	_prompt.text = prompt_text
	_prompt.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	set_process_unhandled_input(true)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _player_inside or _transitioning:
		return
	if not event.is_action_pressed("interact"):
		return
	if DialogueBox.is_open():
		return
	if target_scene.is_empty():
		push_warning("场景传送门没有配置 target_scene：%s" % get_path())
		return

	_transitioning = true
	_prompt.visible = false
	get_viewport().set_input_as_handled()
	SceneManager.change_scene(target_scene, target_spawn)


func _draw() -> void:
	# 代码绘制的占位门框，之后可直接替换成 Sprite2D。
	draw_rect(Rect2(-13.0, -30.0, 26.0, 30.0), Color("4a352d"))
	draw_rect(Rect2(-10.0, -27.0, 20.0, 27.0), Color("a87952"))
	draw_rect(Rect2(-10.0, -27.0, 20.0, 2.0), Color("d6b079"))
	draw_circle(Vector2(6.0, -14.0), 1.6, Color("f3dfa8"))


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = true
	if not _transitioning:
		_prompt.visible = true


func _on_body_exited(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = false
	_prompt.visible = false
