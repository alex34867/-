extends Node
## 全局游戏状态 / 本地存档。
##
## 存档文件：user://saves/savegame.json
## 记录内容与需求一一对应：
## - stamps:            已收集邮票 id
## - completed_letters: 已完成信件 id
## - choices:           关键选择标记（key -> value）
## - mainline_flags:    全局主线变量（key -> value），用于结局判定
## - ending_progress:   结局进度（ending_id -> 0..100）
## - hidden_clues:      已解锁隐藏线索 id
## - dialogue_history:  已完成的对话 id 顺序（供"对话顺序"条件判定）
##
## 这是"进度存档"：不记录当前场景和玩家坐标，读档后仍由场景与出生点决定站位。
## 所有写操作只修改内存，随后由 save_game() 一次性写入本地 JSON。

const SAVE_VERSION := 2
const SAVE_PATH := "user://saves/savegame.json"

signal state_changed
signal game_saved(save_path: String)
signal autosaved(save_path: String, reason: String)
signal game_loaded(save_path: String)
signal save_failed(message: String)
signal load_failed(message: String)

var data: Dictionary = {}
var _autosave_queued := false


func _ready() -> void:
	# 即使对话暂停了场景树，F5 / F9 仍然要可用。
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_unhandled_input(true)
	data = _default_data()

	# 有存档时自动接续；没有存档则从全新状态开始。
	if has_save_file():
		load_game()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quick_save"):
		save_game()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("quick_load"):
		load_game()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------------
# 进度读写 API
# ---------------------------------------------------------------------------

func new_game() -> void:
	data = _default_data()
	state_changed.emit()


func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func unlock_stamp(stamp_id: String) -> bool:
	var id := stamp_id.strip_edges()
	if id.is_empty():
		return false

	var stamps: Array = data["stamps"]
	if stamps.has(id):
		return false

	stamps.append(id)
	stamps.sort()
	data["stamps"] = stamps
	_touch()
	return true


func has_stamp(stamp_id: String) -> bool:
	var stamps: Array = data["stamps"]
	return stamps.has(stamp_id)


func complete_letter(letter_id: String) -> bool:
	var id := letter_id.strip_edges()
	if id.is_empty():
		return false

	var completed: Array = data["completed_letters"]
	if completed.has(id):
		return false

	completed.append(id)
	completed.sort()
	data["completed_letters"] = completed
	_touch()
	return true


func is_letter_completed(letter_id: String) -> bool:
	var completed: Array = data["completed_letters"]
	return completed.has(letter_id)


## 记录关键选择。例如：
## record_choice("letter_01", "baker")
func record_choice(choice_key: String, value: Variant) -> void:
	var key := choice_key.strip_edges()
	if key.is_empty():
		return

	var choices: Dictionary = data["choices"]
	if choices.has(key) and choices[key] == value:
		return

	choices[key] = value
	data["choices"] = choices
	_touch()


func get_choice(choice_key: String, fallback: Variant = null) -> Variant:
	var choices: Dictionary = data["choices"]
	return choices.get(choice_key, fallback)


## 写入一条全局主线变量。条件表达式和最终结局都读取这里。
func set_mainline_flag(flag_id: String, value: Variant = true) -> void:
	var key := flag_id.strip_edges()
	if key.is_empty():
		return

	var flags: Dictionary = data["mainline_flags"]
	if flags.has(key) and flags[key] == value:
		return

	flags[key] = value
	data["mainline_flags"] = flags
	_touch()


func get_mainline_flag(flag_id: String, fallback: Variant = null) -> Variant:
	var flags: Dictionary = data["mainline_flags"]
	return flags.get(flag_id, fallback)


func has_mainline_flag(flag_id: String) -> bool:
	return bool(get_mainline_flag(flag_id, false))


## 记录一条已完成对话。保留顺序与重复次数，用于 dialogue_order 条件。
func record_dialogue(dialogue_id: String) -> void:
	var id := dialogue_id.strip_edges()
	if id.is_empty():
		return

	var history: Array = data["dialogue_history"]
	history.append(id)
	while history.size() > 256:
		history.remove_at(0)
	data["dialogue_history"] = history
	_touch()


func get_dialogue_history() -> Array:
	var history: Array = data["dialogue_history"]
	return history.duplicate()


func has_dialogue(dialogue_id: String) -> bool:
	var history: Array = data["dialogue_history"]
	return history.has(dialogue_id)


## 应用 JSON 中的通用 effects。支持字段：
## choices / mainline_flags / complete_letters / award_stamps /
## ending_progress / ending_progress_add / unlock_clues
func apply_effects(effects: Dictionary) -> void:
	if effects.is_empty():
		return

	var choice_map: Variant = effects.get("choices", {})
	if typeof(choice_map) == TYPE_DICTIONARY:
		for key in (choice_map as Dictionary).keys():
			record_choice(str(key), (choice_map as Dictionary)[key])

	var flag_map: Variant = effects.get("mainline_flags", {})
	if typeof(flag_map) == TYPE_DICTIONARY:
		for key in (flag_map as Dictionary).keys():
			set_mainline_flag(str(key), (flag_map as Dictionary)[key])

	var completed: Variant = effects.get("complete_letters", [])
	if typeof(completed) == TYPE_ARRAY:
		for letter_id in completed:
			complete_letter(str(letter_id))

	var stamps: Variant = effects.get("award_stamps", [])
	if typeof(stamps) == TYPE_ARRAY:
		for stamp_id in stamps:
			unlock_stamp(str(stamp_id))

	var progress_map: Variant = effects.get("ending_progress", {})
	if typeof(progress_map) == TYPE_DICTIONARY:
		for ending_id in (progress_map as Dictionary).keys():
			var progress: Variant = (progress_map as Dictionary)[ending_id]
			if typeof(progress) == TYPE_INT or typeof(progress) == TYPE_FLOAT:
				set_ending_progress(str(ending_id), int(progress))

	var progress_add_map: Variant = effects.get("ending_progress_add", {})
	if typeof(progress_add_map) == TYPE_DICTIONARY:
		for ending_id in (progress_add_map as Dictionary).keys():
			var delta: Variant = (progress_add_map as Dictionary)[ending_id]
			if typeof(delta) == TYPE_INT or typeof(delta) == TYPE_FLOAT:
				var current := get_ending_progress(str(ending_id))
				set_ending_progress(str(ending_id), current + int(delta))

	var clues: Variant = effects.get("unlock_clues", [])
	if typeof(clues) == TYPE_ARRAY:
		for clue_id in clues:
			unlock_hidden_clue(str(clue_id))


## 结局进度使用 0..100，方便表现"渐渐接近结局"。
func set_ending_progress(ending_id: String, progress: int) -> void:
	var id := ending_id.strip_edges()
	if id.is_empty():
		return

	var clamped := clampi(progress, 0, 100)
	var progress_map: Dictionary = data["ending_progress"]
	if progress_map.get(id, -1) == clamped:
		return

	progress_map[id] = clamped
	data["ending_progress"] = progress_map
	_touch()


func get_ending_progress(ending_id: String) -> int:
	var progress_map: Dictionary = data["ending_progress"]
	return int(progress_map.get(ending_id, 0))


func unlock_ending(ending_id: String) -> void:
	set_ending_progress(ending_id, 100)


func is_ending_unlocked(ending_id: String) -> bool:
	return get_ending_progress(ending_id) >= 100


func unlock_hidden_clue(clue_id: String) -> bool:
	var id := clue_id.strip_edges()
	if id.is_empty():
		return false

	var clues: Array = data["hidden_clues"]
	if clues.has(id):
		return false

	clues.append(id)
	clues.sort()
	data["hidden_clues"] = clues
	_touch()
	return true


func has_hidden_clue(clue_id: String) -> bool:
	var clues: Array = data["hidden_clues"]
	return clues.has(clue_id)


# ---------------------------------------------------------------------------
# 读取 / 写入本地 JSON
# ---------------------------------------------------------------------------

## 手动存档（F5）。仍会显示 HUD 的“已保存”提示。
func save_game() -> bool:
	if not _write_save_file():
		return false
	game_saved.emit(SAVE_PATH)
	return true


## 自动存档。同一帧内的多次请求会合并为一次写入，避免对话收尾与投递完成重复写盘。
func autosave(reason: String) -> void:
	if _autosave_queued:
		return
	_autosave_queued = true
	call_deferred("_run_autosave", reason)


func _run_autosave(reason: String) -> void:
	_autosave_queued = false
	if _write_save_file():
		autosaved.emit(SAVE_PATH, reason)


func _write_save_file() -> bool:
	var dir := DirAccess.open("user://")
	if dir == null:
		var dir_message := "无法打开用户目录，存档失败。"
		push_error(dir_message)
		save_failed.emit(dir_message)
		return false

	var dir_error := dir.make_dir_recursive("saves")
	if dir_error != OK:
		var mkdir_message := "无法创建存档目录：%s" % error_string(dir_error)
		push_error(mkdir_message)
		save_failed.emit(mkdir_message)
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		var open_message := "无法写入存档：%s" % error_string(FileAccess.get_open_error())
		push_error(open_message)
		save_failed.emit(open_message)
		return false

	data["updated_at"] = _now_iso()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func load_game() -> bool:
	if not has_save_file():
		load_failed.emit("没有找到本地存档。")
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		var open_message := "无法读取存档：%s" % error_string(FileAccess.get_open_error())
		push_error(open_message)
		load_failed.emit(open_message)
		return false

	var source := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_error := json.parse(source)
	if parse_error != OK:
		var parse_message := "存档 JSON 解析失败（第 %d 行）：%s" % [
			json.get_error_line(),
			json.get_error_message()
		]
		push_error(parse_message)
		load_failed.emit(parse_message)
		return false

	if typeof(json.data) != TYPE_DICTIONARY:
		var shape_message := "存档根节点必须是 JSON 对象。"
		push_error(shape_message)
		load_failed.emit(shape_message)
		return false

	data = _normalize_save_data(json.data)
	state_changed.emit()
	game_loaded.emit(SAVE_PATH)
	return true


# ---------------------------------------------------------------------------
# 供 HUD / 未来结局判定使用的只读计数
# ---------------------------------------------------------------------------

func get_stamp_count() -> int:
	var stamps: Array = data["stamps"]
	return stamps.size()


func get_completed_letter_count() -> int:
	var completed: Array = data["completed_letters"]
	return completed.size()


func get_choice_count() -> int:
	var choices: Dictionary = data["choices"]
	return choices.size()


func get_hidden_clue_count() -> int:
	var clues: Array = data["hidden_clues"]
	return clues.size()


func get_unlocked_ending_count() -> int:
	var count := 0
	var progress_map: Dictionary = data["ending_progress"]
	for value in progress_map.values():
		if int(value) >= 100:
			count += 1
	return count


# ---------------------------------------------------------------------------
# 内部工具
# ---------------------------------------------------------------------------

func _default_data() -> Dictionary:
	var now := _now_iso()
	return {
		"version": SAVE_VERSION,
		"created_at": now,
		"updated_at": now,
		"stamps": [],
		"completed_letters": [],
		"choices": {},
		"mainline_flags": {},
		"ending_progress": {},
		"hidden_clues": [],
		"dialogue_history": []
	}


func _touch() -> void:
	data["updated_at"] = _now_iso()
	state_changed.emit()


## 把旧版本或手改过的 JSON 规范成当前结构，缺少字段时使用默认值。
func _normalize_save_data(raw: Dictionary) -> Dictionary:
	var normalized := _default_data()
	normalized["version"] = SAVE_VERSION
	normalized["created_at"] = _timestamp_or_default(raw.get("created_at"), normalized["created_at"])
	normalized["updated_at"] = _timestamp_or_default(raw.get("updated_at"), normalized["updated_at"])
	normalized["stamps"] = _clean_string_array(raw.get("stamps", []))
	normalized["completed_letters"] = _clean_string_array(raw.get("completed_letters", []))
	normalized["choices"] = _clean_string_key_dictionary(raw.get("choices", {}))
	normalized["mainline_flags"] = _clean_string_key_dictionary(raw.get("mainline_flags", {}))
	normalized["ending_progress"] = _clean_ending_progress(raw.get("ending_progress", {}))
	normalized["hidden_clues"] = _clean_string_array(raw.get("hidden_clues", []))
	normalized["dialogue_history"] = _clean_dialogue_history(raw.get("dialogue_history", []))
	return normalized


func _timestamp_or_default(value: Variant, fallback: Variant) -> String:
	if typeof(value) == TYPE_STRING and not String(value).is_empty():
		return String(value)
	return String(fallback)


func _clean_string_array(value: Variant) -> Array:
	var result: Array = []
	if typeof(value) != TYPE_ARRAY:
		return result

	for item in value:
		var entry := str(item).strip_edges()
		if not entry.is_empty() and not result.has(entry):
			result.append(entry)

	result.sort()
	return result


func _clean_string_key_dictionary(value: Variant) -> Dictionary:
	var result: Dictionary = {}
	if typeof(value) != TYPE_DICTIONARY:
		return result

	var source: Dictionary = value
	for raw_key in source.keys():
		var key := str(raw_key).strip_edges()
		if key.is_empty():
			continue
		result[key] = source[raw_key]
	return result


func _clean_dialogue_history(value: Variant) -> Array:
	var result: Array = []
	if typeof(value) != TYPE_ARRAY:
		return result

	for item in value:
		var entry := str(item).strip_edges()
		if entry.is_empty():
			continue
		result.append(entry)
		if result.size() >= 256:
			break
	return result


func _clean_ending_progress(value: Variant) -> Dictionary:
	var result: Dictionary = {}
	if typeof(value) != TYPE_DICTIONARY:
		return result

	var source: Dictionary = value
	for raw_key in source.keys():
		var ending_id := str(raw_key).strip_edges()
		var raw_progress: Variant = source[raw_key]
		if ending_id.is_empty():
			continue
		if typeof(raw_progress) != TYPE_INT and typeof(raw_progress) != TYPE_FLOAT:
			continue
		result[ending_id] = clampi(int(raw_progress), 0, 100)
	return result


func _now_iso() -> String:
	return Time.get_datetime_string_from_system(false, false)
