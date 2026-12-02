extends Area2D
## 玩家脚边的交互探测区域。
##
## NPC 是物理层 2 上的 StaticBody2D。玩家靠近后按 interact，取最近的可交互对象。
## 使用 _unhandled_input 而不是轮询按键，可以避免关闭对话的那一次按键
## 在下一物理帧里立刻再次触发对话。

signal target_changed(target: Node)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if DialogueBox.is_open():
		return

	var target := _nearest_target()
	if target == null or not target.has_method("interact"):
		return

	target.interact()
	get_viewport().set_input_as_handled()


func has_target() -> bool:
	return _nearest_target() != null


func get_current_target() -> Node:
	return _nearest_target()


func _nearest_target() -> Node:
	var nearest: Node = null
	var nearest_distance := INF

	for body in get_overlapping_bodies():
		if not body.has_method("interact"):
			continue
		var distance := global_position.distance_squared_to((body as Node2D).global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = body

	return nearest


func _on_body_entered(body: Node) -> void:
	if body.has_method("interact"):
		target_changed.emit(body)


func _on_body_exited(body: Node) -> void:
	if body.has_method("interact"):
		target_changed.emit(_nearest_target())
