extends Node
## 全局昼夜状态。
##
## 线索条件中的 time_of_day 会实时读取这里；NPC 的 schedule 也由这里驱动。
## 原型阶段用 T 键切换，接入正式昼夜循环时直接调用 set_time_of_day() 即可。

signal time_changed(period: String)

const DAY := "day"
const NIGHT := "night"

var time_of_day: String = DAY


func _ready() -> void:
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("toggle_time"):
		return
	var scene := get_tree().current_scene
	if scene == null or not scene.is_in_group("gameplay_world"):
		return
	toggle_time()
	get_viewport().set_input_as_handled()


func set_time_of_day(period: String) -> void:
	if period != DAY and period != NIGHT:
		push_error("未知昼夜标签：%s（只允许 day / night）" % period)
		return
	if time_of_day == period:
		return

	time_of_day = period
	time_changed.emit(time_of_day)


func toggle_time() -> void:
	set_time_of_day(NIGHT if time_of_day == DAY else DAY)


func is_day() -> bool:
	return time_of_day == DAY


func is_night() -> bool:
	return time_of_day == NIGHT


func get_period_label() -> String:
	return "白天" if is_day() else "夜晚"
