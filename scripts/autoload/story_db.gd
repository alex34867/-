extends Node
## 外部剧情数据库 + 条件解析器。
##
## 启动时加载：
## - data/story/letters.json  信件、收信人分支、线索条件
## - data/story/npcs.json     NPC、作息、闲聊、线索对话、投递对话
## - data/story/endings.json  结局条件
##
## 所有剧情文本、分支、门槛都来自 JSON。脚本只实现通用的条件表达式：
##
## conditions 支持：
##   {"all": [条件...], "any": [条件...], "none": [条件...], "not": 条件}
## 叶子条件：
##   mainline_flag    {key, equals?}            全局主线变量
##   choice           {key, equals}             存档中的关键选择
##   letter_completed {letter_id}               前置信件是否完成
##   clue_unlocked    {clue_id}                 隐藏线索是否已解锁
##   time_of_day      {in: ["day"|"night"]}     当前昼夜
##   dialogue_order   {sequence: [对话 id...]}  对话是否按顺序发生过
##   dialogue_seen    {id}                      是否完成过某段对话
##   stamp_collected  {stamp_id}                是否拥有邮票
##
## dialogue_order 采用"有序子序列"语义：中间可以有别的对话，但顺序不能反。

const LETTERS_PATH := "res://data/story/letters.json"
const NPCS_PATH := "res://data/story/npcs.json"
const ENDINGS_PATH := "res://data/story/endings.json"
const STAMPS_PATH := "res://data/story/stamps.json"

signal database_reloaded

var letters: Array = []
var npcs: Array = []
var endings: Array = []
var stamps: Array = []
var loaded := false
var validation_errors: Array = []
var validation_warnings: Array = []

var _letters_by_id: Dictionary = {}
var _npcs_by_id: Dictionary = {}
var _endings_by_id: Dictionary = {}
var _stamps_by_id: Dictionary = {}
var _clues_by_id: Dictionary = {}
var _branches_by_key: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> bool:
	letters.clear()
	npcs.clear()
	endings.clear()
	stamps.clear()
	_letters_by_id.clear()
	_npcs_by_id.clear()
	_endings_by_id.clear()
	_stamps_by_id.clear()
	_clues_by_id.clear()
	_branches_by_key.clear()
	validation_errors.clear()
	validation_warnings.clear()

	letters = _load_entries(LETTERS_PATH, "letters")
	npcs = _load_entries(NPCS_PATH, "npcs")
	endings = _load_entries(ENDINGS_PATH, "endings")
	stamps = _load_entries(STAMPS_PATH, "stamps")

	_build_indexes()
	_validate_data()

	for message in validation_errors:
		push_error("[StoryDB] " + str(message))
	for message in validation_warnings:
		push_warning("[StoryDB] " + str(message))

	loaded = not letters.is_empty() and not npcs.is_empty() and not stamps.is_empty()
	database_reloaded.emit()
	return loaded


# ---------------------------------------------------------------------------
# 查询接口
# ---------------------------------------------------------------------------

func get_letter(letter_id: String) -> Dictionary:
	return _copy_from_index(_letters_by_id, letter_id)


func get_npc(npc_id: String) -> Dictionary:
	return _copy_from_index(_npcs_by_id, npc_id)


func get_ending(ending_id: String) -> Dictionary:
	return _copy_from_index(_endings_by_id, ending_id)


func get_all_endings() -> Array:
	return endings.duplicate(true)


func get_all_stamps() -> Array:
	return stamps.duplicate(true)


func get_stamp(stamp_id: String) -> Dictionary:
	return _copy_from_index(_stamps_by_id, stamp_id)


func get_stamp_album() -> Array:
	var result: Array = []
	for stamp in stamps:
		var copy: Dictionary = stamp.duplicate(true)
		copy["unlocked"] = GameState.has_stamp(str(stamp.get("id", "")))
		result.append(copy)
	return result


func get_clue(clue_id: String) -> Dictionary:
	return _copy_from_index(_clues_by_id, clue_id)


func get_letter_branch(letter_id: String, npc_id: String) -> Dictionary:
	var key := _branch_key(letter_id, npc_id)
	return _copy_from_index(_branches_by_key, key)


func get_npcs_for_location(scene_id: String) -> Array:
	var result: Array = []
	for npc in npcs:
		var location: Dictionary = npc.get("location", {})
		if str(location.get("scene_id", "")) == scene_id:
			result.append(npc.duplicate(true))
	return result


func get_available_base_dialogues(npc_id: String) -> Array:
	var npc := get_npc(npc_id)
	var result: Array = []
	for group in _get_array(npc, "base_dialogues"):
		if check_conditions(group.get("conditions", {})):
			result.append(group.duplicate(true))
	return result


## 只有"线索解锁条件全部满足"且"尚未获得该线索"的对话组才会出现。
func get_available_clue_dialogues(npc_id: String) -> Array:
	var npc := get_npc(npc_id)
	if not bool(npc.get("can_provide_hidden_clue", false)):
		return []

	var result: Array = []
	for group in _get_array(npc, "clue_dialogues"):
		var clue_id := str(group.get("clue_id", "")).strip_edges()
		if clue_id.is_empty() or GameState.has_hidden_clue(clue_id):
			continue
		if not is_clue_available(clue_id):
			continue
		if not check_conditions(group.get("conditions", {})):
			continue
		result.append(group.duplicate(true))
	return result


## 当前可触发且属于 hidden 类型的线索对话。
func get_available_hidden_clue_dialogues(npc_id: String) -> Array:
	var result: Array = []
	for group in get_available_clue_dialogues(npc_id):
		var clue := _copy_from_index(_clues_by_id, str(group.get("clue_id", "")))
		if str(clue.get("clue_type", "")) == "hidden":
			result.append(group)
	return result


func has_available_hidden_clue(npc_id: String) -> bool:
	return not get_available_hidden_clue_dialogues(npc_id).is_empty()


func get_available_delivery_dialogues(npc_id: String) -> Array:
	var npc := get_npc(npc_id)
	var result: Array = []
	for group in _get_array(npc, "delivery_dialogues"):
		if check_conditions(group.get("conditions", {})):
			result.append(group.duplicate(true))
	return result


func get_delivery_dialogue(npc_id: String, letter_id: String, branch_id: String) -> Dictionary:
	var npc := get_npc(npc_id)
	for group in _get_array(npc, "delivery_dialogues"):
		if str(group.get("letter_id", "")) == letter_id and str(group.get("branch_id", "")) == branch_id:
			return group.duplicate(true)
	return {}


func is_clue_available(clue_id: String) -> bool:
	var clue := _copy_from_index(_clues_by_id, clue_id)
	if clue.is_empty():
		return false
	return check_conditions(clue.get("unlock_conditions", {}))


func get_visible_letter_clues(letter_id: String) -> Array:
	var letter := get_letter(letter_id)
	var result: Array = []
	for clue in _get_array(letter, "clues"):
		if not check_conditions(clue.get("unlock_conditions", {})):
			continue
		var copy: Dictionary = clue.duplicate(true)
		copy["letter_id"] = letter_id
		copy["unlocked"] = GameState.has_hidden_clue(str(clue.get("id", "")))
		result.append(copy)
	return result


func get_unlocked_clues() -> Array:
	var result: Array = []
	for letter in letters:
		var letter_id := str(letter.get("id", ""))
		var letter_title := str(letter.get("title", ""))
		for clue in _get_array(letter, "clues"):
			var clue_id := str(clue.get("id", ""))
			if clue_id.is_empty() or not GameState.has_hidden_clue(clue_id):
				continue
			var copy: Dictionary = clue.duplicate(true)
			copy["letter_id"] = letter_id
			copy["letter_title"] = letter_title
			result.append(copy)
	return result


func is_letter_available(letter_id: String) -> bool:
	var letter := get_letter(letter_id)
	if letter.is_empty():
		return false
	return check_conditions(letter.get("prerequisites", {}))


func get_available_letters() -> Array:
	var result: Array = []
	for letter in letters:
		if check_conditions(letter.get("prerequisites", {})):
			result.append(letter.duplicate(true))
	return result


## 背包中的"待投递信件"：前置条件已满足且尚未完成。
func get_pending_letters() -> Array:
	var result: Array = []
	for letter in letters:
		var letter_id := str(letter.get("id", ""))
		if letter_id.is_empty() or GameState.is_letter_completed(letter_id):
			continue
		if not check_conditions(letter.get("prerequisites", {})):
			continue
		result.append(letter.duplicate(true))
	return result


## 某个 NPC 当前可以接收的信件与对应分支。
func get_deliverable_letters_for_npc(npc_id: String) -> Array:
	var result: Array = []
	for letter in get_pending_letters():
		var letter_id := str(letter.get("id", ""))
		var branch := get_letter_branch(letter_id, npc_id)
		if branch.is_empty():
			continue
		result.append({
			"letter": letter,
			"branch": branch
		})
	return result


## 主线终点条件：所有标记 is_mainline 的信件均已完成。
func is_mainline_ready() -> bool:
	var mainline_count := 0
	for letter in letters:
		if not bool(letter.get("is_mainline", false)):
			continue
		mainline_count += 1
		if not GameState.is_letter_completed(str(letter.get("id", ""))):
			return false
	return mainline_count > 0


## 区域是否已由某封已完成信件解锁。
## 信件可通过 unlocks_areas: ["hidden_ferry"] 声明开启隐藏区域。
func is_area_unlocked(area_id: String) -> bool:
	var target := area_id.strip_edges()
	if target.is_empty():
		return false
	for letter in letters:
		if not GameState.is_letter_completed(str(letter.get("id", ""))):
			continue
		var unlocked_areas: Variant = letter.get("unlocks_areas", [])
		if typeof(unlocked_areas) == TYPE_ARRAY and (unlocked_areas as Array).has(target):
			return true
	return false


func get_available_endings() -> Array:
	var result: Array = []
	for ending in endings:
		if check_conditions(ending.get("conditions", {})):
			result.append(ending.duplicate(true))
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("priority", 0)) > int(b.get("priority", 0))
	)
	return result


func get_final_ending() -> Dictionary:
	var available := get_available_endings()
	return available[0] if not available.is_empty() else {}


## 完成一次信件投递。
## 由未来的投递 UI / 任务逻辑在玩家确认收信人后调用；这里统一把
## 关键选择、主线变量、结局进度、完成信件的状态和奖励邮票写入存档。
## 返回 false 表示信件尚未解锁、收信人不合法或分支不存在。
func deliver_letter(letter_id: String, npc_id: String) -> bool:
	if GameState.is_letter_completed(letter_id) or not is_letter_available(letter_id):
		return false

	var letter := get_letter(letter_id)
	var branch := get_letter_branch(letter_id, npc_id)
	if letter.is_empty() or branch.is_empty():
		return false

	var branch_id := str(branch.get("branch_id", ""))
	var delivery_dialogue := get_delivery_dialogue(npc_id, letter_id, branch_id)
	if not delivery_dialogue.is_empty() and check_conditions(delivery_dialogue.get("conditions", {})):
		GameState.record_dialogue(str(delivery_dialogue.get("id", "")))
		GameState.apply_effects(delivery_dialogue.get("effects", {}))

	# 收信人本身就是关键选择；分支 effects 再写入主线变量与结局进度。
	GameState.record_choice(letter_id, npc_id)
	GameState.apply_effects(branch.get("effects", {}))
	GameState.complete_letter(letter_id)

	var reward_stamp_id := str(letter.get("reward_stamp_id", "")).strip_edges()
	if not reward_stamp_id.is_empty():
		GameState.unlock_stamp(reward_stamp_id)

	GameState.autosave("letter_delivery")
	return true


func is_npc_active(npc_id: String) -> bool:
	var npc := get_npc(npc_id)
	return is_npc_data_active(npc)


func is_npc_data_active(npc_data: Dictionary) -> bool:
	var schedule: Variant = npc_data.get("schedule", [])
	if typeof(schedule) != TYPE_ARRAY or (schedule as Array).is_empty():
		return true
	return (schedule as Array).has(WorldClock.time_of_day)


# ---------------------------------------------------------------------------
# 条件表达式解析
# ---------------------------------------------------------------------------

func check_conditions(conditions: Variant) -> bool:
	if conditions == null:
		return true
	if typeof(conditions) != TYPE_DICTIONARY:
		push_warning("conditions 必须是对象。")
		return false

	var group: Dictionary = conditions
	if group.is_empty():
		return true

	var had_clause := false

	if group.has("all"):
		had_clause = true
		var all_conditions: Variant = group["all"]
		if typeof(all_conditions) != TYPE_ARRAY:
			push_warning("conditions.all 必须是数组。")
			return false
		for condition in all_conditions:
			if not check_conditions(condition):
				return false

	if group.has("any"):
		had_clause = true
		var any_conditions: Variant = group["any"]
		if typeof(any_conditions) != TYPE_ARRAY:
			push_warning("conditions.any 必须是数组。")
			return false
		if (any_conditions as Array).is_empty():
			return false
		var any_passed := false
		for condition in any_conditions:
			if check_conditions(condition):
				any_passed = true
				break
		if not any_passed:
			return false

	if group.has("none"):
		had_clause = true
		var none_conditions: Variant = group["none"]
		if typeof(none_conditions) != TYPE_ARRAY:
			push_warning("conditions.none 必须是数组。")
			return false
		for condition in none_conditions:
			if check_conditions(condition):
				return false

	if group.has("not"):
		had_clause = true
		if check_conditions(group["not"]):
			return false

	if group.has("type"):
		return _check_leaf_condition(group)

	if not had_clause:
		push_warning("无法识别的条件对象：%s" % group)
		return false
	return true


func _check_leaf_condition(condition: Dictionary) -> bool:
	var condition_type := str(condition.get("type", ""))
	match condition_type:
		"mainline_flag":
			var flag_key := str(condition.get("key", "")).strip_edges()
			if flag_key.is_empty():
				return false
			var actual: Variant = GameState.get_mainline_flag(flag_key, null)
			if condition.has("equals"):
				return actual == condition["equals"]
			return bool(actual)

		"choice":
			var choice_key := str(condition.get("key", "")).strip_edges()
			if choice_key.is_empty():
				return false
			return GameState.get_choice(choice_key, null) == condition.get("equals", null)

		"letter_completed":
			var letter_id := str(condition.get("letter_id", condition.get("id", ""))).strip_edges()
			return not letter_id.is_empty() and GameState.is_letter_completed(letter_id)

		"clue_unlocked":
			var clue_id := str(condition.get("clue_id", condition.get("id", ""))).strip_edges()
			return not clue_id.is_empty() and GameState.has_hidden_clue(clue_id)

		"time_of_day":
			if condition.has("in"):
				var periods: Variant = condition["in"]
				if typeof(periods) != TYPE_ARRAY:
					return false
				return (periods as Array).has(WorldClock.time_of_day)
			return str(condition.get("equals", "")) == WorldClock.time_of_day

		"dialogue_order":
			var sequence: Variant = condition.get("sequence", [])
			if typeof(sequence) != TYPE_ARRAY:
				return false
			return _history_contains_sequence(sequence)

		"dialogue_seen":
			var dialogue_id := str(condition.get("id", "")).strip_edges()
			return not dialogue_id.is_empty() and GameState.has_dialogue(dialogue_id)

		"stamp_collected":
			var stamp_id := str(condition.get("stamp_id", condition.get("id", ""))).strip_edges()
			return not stamp_id.is_empty() and GameState.has_stamp(stamp_id)

		_:
			push_warning("未知条件类型：%s" % condition_type)
			return false


func _history_contains_sequence(sequence: Array) -> bool:
	if sequence.is_empty():
		return true

	var history: Array = GameState.get_dialogue_history()
	var cursor := 0
	for dialogue_id in history:
		if str(dialogue_id) == str(sequence[cursor]):
			cursor += 1
			if cursor >= sequence.size():
				return true
	return false


# ---------------------------------------------------------------------------
# 加载、索引与校验
# ---------------------------------------------------------------------------

func _load_entries(path: String, entry_key: String) -> Array:
	var root := _load_json_root(path)
	var raw_entries: Variant = root.get(entry_key, [])
	if typeof(raw_entries) != TYPE_ARRAY:
		push_error("剧情数据 %s 的 %s 必须是数组。" % [path, entry_key])
		return []

	var result: Array = []
	for raw_entry in raw_entries:
		if typeof(raw_entry) != TYPE_DICTIONARY:
			push_warning("剧情数据 %s 中存在非对象条目，已跳过。" % path)
			continue
		result.append((raw_entry as Dictionary).duplicate(true))
	return result


func _load_json_root(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("剧情数据文件不存在：%s" % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("无法读取剧情数据：%s（%s）" % [path, error_string(FileAccess.get_open_error())])
		return {}

	var source := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_error := json.parse(source)
	if parse_error != OK:
		push_error("剧情 JSON 解析失败：%s（第 %d 行：%s）" % [
			path,
			json.get_error_line(),
			json.get_error_message()
		])
		return {}

	if typeof(json.data) != TYPE_DICTIONARY:
		push_error("剧情 JSON 根节点必须是对象：%s" % path)
		return {}

	return json.data


func _build_indexes() -> void:
	for letter in letters:
		if typeof(letter) != TYPE_DICTIONARY:
			continue
		var letter_dict: Dictionary = letter
		var letter_id := str(letter_dict.get("id", "")).strip_edges()
		if letter_id.is_empty():
			continue
		if _letters_by_id.has(letter_id):
			validation_errors.append("信件 id 重复：%s" % letter_id)
			continue
		_letters_by_id[letter_id] = letter_dict

		for clue in _get_array(letter_dict, "clues"):
			if typeof(clue) != TYPE_DICTIONARY:
				continue
			var clue_dict: Dictionary = clue
			var clue_id := str(clue_dict.get("id", "")).strip_edges()
			if clue_id.is_empty():
				continue
			if _clues_by_id.has(clue_id):
				validation_errors.append("线索 id 重复：%s" % clue_id)
				continue
			var clue_copy := clue_dict.duplicate(true)
			clue_copy["letter_id"] = letter_id
			_clues_by_id[clue_id] = clue_copy

		for recipient in _get_array(letter_dict, "recipients"):
			if typeof(recipient) != TYPE_DICTIONARY:
				continue
			var branch: Dictionary = recipient
			var npc_id := str(branch.get("npc_id", "")).strip_edges()
			if npc_id.is_empty():
				continue
			var branch_key := _branch_key(letter_id, npc_id)
			if _branches_by_key.has(branch_key):
				validation_errors.append("同一封信的收信分支重复：%s" % branch_key)
				continue
			_branches_by_key[branch_key] = branch.duplicate(true)

	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_dict: Dictionary = npc
		var npc_id := str(npc_dict.get("id", "")).strip_edges()
		if npc_id.is_empty():
			continue
		if _npcs_by_id.has(npc_id):
			validation_errors.append("NPC id 重复：%s" % npc_id)
			continue
		_npcs_by_id[npc_id] = npc_dict

	for ending in endings:
		if typeof(ending) != TYPE_DICTIONARY:
			continue
		var ending_dict: Dictionary = ending
		var ending_id := str(ending_dict.get("id", "")).strip_edges()
		if ending_id.is_empty():
			continue
		if _endings_by_id.has(ending_id):
			validation_errors.append("结局 id 重复：%s" % ending_id)
			continue
		_endings_by_id[ending_id] = ending_dict

	for stamp in stamps:
		if typeof(stamp) != TYPE_DICTIONARY:
			continue
		var stamp_dict: Dictionary = stamp
		var stamp_id := str(stamp_dict.get("id", "")).strip_edges()
		if stamp_id.is_empty():
			continue
		if _stamps_by_id.has(stamp_id):
			validation_errors.append("邮票 id 重复：%s" % stamp_id)
			continue
		_stamps_by_id[stamp_id] = stamp_dict


func _validate_data() -> void:
	for letter in letters:
		var letter_id := _require_string(letter, "id", "letter")
		if letter_id.is_empty():
			continue
		var context := "letter[%s]" % letter_id
		_require_string(letter, "title", context)
		_require_string(letter, "summary", context)
		var reward_stamp_id := _require_string(letter, "reward_stamp_id", context)
		if not reward_stamp_id.is_empty() and not _stamps_by_id.has(reward_stamp_id):
			validation_errors.append("%s 的奖励邮票不存在：%s" % [context, reward_stamp_id])
		if typeof(letter.get("is_hidden", null)) != TYPE_BOOL:
			validation_errors.append("%s 的 is_hidden 必须是布尔值。" % context)
		if typeof(letter.get("is_mainline", null)) != TYPE_BOOL:
			validation_errors.append("%s 的 is_mainline 必须是布尔值。" % context)
		if typeof(letter.get("prerequisites", {})) != TYPE_DICTIONARY:
			validation_errors.append("%s 的 prerequisites 必须是对象。" % context)
		if letter.has("unlocks_areas"):
			var unlocked_areas: Variant = letter.get("unlocks_areas")
			if typeof(unlocked_areas) != TYPE_ARRAY:
				validation_errors.append("%s 的 unlocks_areas 必须是数组。" % context)
			else:
				for area_id in unlocked_areas:
					if str(area_id).strip_edges().is_empty():
						validation_errors.append("%s 的 unlocks_areas 中存在空 id。" % context)

		var recipients := _get_array(letter, "recipients")
		if recipients.is_empty():
			validation_errors.append("%s 至少需要一个可选收信人。" % context)
		for recipient in recipients:
			var branch_id := _require_string(recipient, "branch_id", context + ".recipient")
			var npc_id := _require_string(recipient, "npc_id", context + ".recipient")
			_require_string(recipient, "tone_tag", context + ".recipient[%s]" % branch_id)
			_require_string(recipient, "tone_label", context + ".recipient[%s]" % branch_id)
			_require_string(recipient, "summary", context + ".recipient[%s]" % branch_id)
			_validate_lines(recipient.get("dialogue", []), context + ".recipient[%s]" % branch_id)
			if not npc_id.is_empty() and not _npcs_by_id.has(npc_id):
				validation_errors.append("%s 的收信人不存在：%s" % [context, npc_id])

		var clue_ids: Dictionary = {}
		for clue in _get_array(letter, "clues"):
			var clue_id := _require_string(clue, "id", context + ".clue")
			if clue_id.is_empty():
				continue
			if clue_ids.has(clue_id):
				validation_errors.append("%s 的线索 id 重复：%s" % [context, clue_id])
			clue_ids[clue_id] = true
			_require_string(clue, "title", context + ".clue[%s]" % clue_id)
			_require_string(clue, "description", context + ".clue[%s]" % clue_id)
			var clue_type := _require_string(clue, "clue_type", context + ".clue[%s]" % clue_id)
			if not clue_type.is_empty() and clue_type != "normal" and clue_type != "hidden":
				validation_errors.append("%s 的线索 %s 类型必须是 normal 或 hidden。" % [context, clue_id])
			if typeof(clue.get("unlock_conditions", {})) != TYPE_DICTIONARY:
				validation_errors.append("%s 的线索 %s 缺少 unlock_conditions 对象。" % [context, clue_id])

	for npc in npcs:
		var npc_id := _require_string(npc, "id", "npc")
		if npc_id.is_empty():
			continue
		var context := "npc[%s]" % npc_id
		_require_string(npc, "name", context)
		_require_string(npc, "avatar_placeholder", context)

		var location: Variant = npc.get("location", {})
		if typeof(location) != TYPE_DICTIONARY:
			validation_errors.append("%s 的 location 必须是对象。" % context)
		else:
			_require_string(location, "scene_id", context + ".location")
			_validate_number(location.get("x", null), context + ".location.x")
			_validate_number(location.get("y", null), context + ".location.y")

		if typeof(npc.get("can_provide_hidden_clue", null)) != TYPE_BOOL:
			validation_errors.append("%s 的 can_provide_hidden_clue 必须是布尔值。" % context)

		var schedule: Variant = npc.get("schedule", [])
		if typeof(schedule) != TYPE_ARRAY or (schedule as Array).is_empty():
			validation_errors.append("%s 的 schedule 必须是非空数组。" % context)
		else:
			for period in schedule:
				if str(period) != WorldClock.DAY and str(period) != WorldClock.NIGHT:
					validation_errors.append("%s 的 schedule 非法昼夜：%s" % [context, period])

		for group in _get_array(npc, "base_dialogues"):
			var group_id := _require_string(group, "id", context + ".base_dialogue")
			_validate_lines(group.get("lines", []), context + ".base_dialogue[%s]" % group_id)

		for group in _get_array(npc, "clue_dialogues"):
			var group_id := _require_string(group, "id", context + ".clue_dialogue")
			var clue_id := _require_string(group, "clue_id", context + ".clue_dialogue[%s]" % group_id)
			if not clue_id.is_empty() and not _clues_by_id.has(clue_id):
				validation_errors.append("%s 的线索对话引用了不存在的线索：%s" % [context, clue_id])
			_validate_lines(group.get("lines", []), context + ".clue_dialogue[%s]" % group_id)

		for group in _get_array(npc, "delivery_dialogues"):
			var group_id := _require_string(group, "id", context + ".delivery_dialogue")
			var letter_id := _require_string(group, "letter_id", context + ".delivery_dialogue[%s]" % group_id)
			var branch_id := _require_string(group, "branch_id", context + ".delivery_dialogue[%s]" % group_id)
			if not letter_id.is_empty() and not _letters_by_id.has(letter_id):
				validation_errors.append("%s 的投递对话引用了不存在的信件：%s" % [context, letter_id])
			elif not branch_id.is_empty():
				var branch: Variant = _branches_by_key.get(_branch_key(letter_id, npc_id), null)
				if typeof(branch) != TYPE_DICTIONARY:
					validation_errors.append("%s 的投递对话没有对应收信分支：%s" % [context, branch_id])
				elif str((branch as Dictionary).get("branch_id", "")) != branch_id:
					validation_errors.append("%s 的投递对话 branch_id 不匹配：%s" % [context, branch_id])
			_validate_lines(group.get("lines", []), context + ".delivery_dialogue[%s]" % group_id)

	for ending in endings:
		var ending_id := _require_string(ending, "id", "ending")
		if ending_id.is_empty():
			continue
		var ending_context := "ending[%s]" % ending_id
		_require_string(ending, "title", ending_context)
		_require_string(ending, "tone", ending_context)
		_require_string(ending, "description", ending_context)
		if typeof(ending.get("conditions", {})) != TYPE_DICTIONARY:
			validation_errors.append("%s 的 conditions 必须是对象。" % ending_context)

	for stamp in stamps:
		var stamp_id := _require_string(stamp, "id", "stamp")
		if stamp_id.is_empty():
			continue
		var stamp_context := "stamp[%s]" % stamp_id
		_require_string(stamp, "name", stamp_context)
		_require_string(stamp, "description", stamp_context)
		var stamp_type := _require_string(stamp, "type", stamp_context)
		if not stamp_type.is_empty() and stamp_type != "normal" and stamp_type != "hidden_exclusive":
			validation_errors.append("%s 的 type 必须是 normal 或 hidden_exclusive。" % stamp_context)
		var source_letter_id := _require_string(stamp, "source_letter_id", stamp_context)
		if not source_letter_id.is_empty() and not _letters_by_id.has(source_letter_id):
			validation_errors.append("%s 的来源信件不存在：%s" % [stamp_context, source_letter_id])


func _validate_lines(lines: Variant, context: String) -> void:
	if typeof(lines) != TYPE_ARRAY or (lines as Array).is_empty():
		validation_errors.append("%s 缺少非空 lines 数组。" % context)
		return
	for line in lines:
		if typeof(line) != TYPE_DICTIONARY:
			validation_errors.append("%s 的每条台词必须是对象。" % context)
			continue
		_require_string(line, "text", context + ".line")


func _require_string(source: Dictionary, key: String, context: String) -> String:
	var value := str(source.get(key, "")).strip_edges()
	if value.is_empty():
		validation_errors.append("%s 缺少非空字符串字段 %s。" % [context, key])
	return value


func _validate_number(value: Variant, context: String) -> void:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		validation_errors.append("%s 必须是数字。" % context)


func _get_array(source: Dictionary, key: String) -> Array:
	var value: Variant = source.get(key, [])
	if typeof(value) != TYPE_ARRAY:
		return []
	return value


func _copy_from_index(index: Dictionary, entry_id: String) -> Dictionary:
	var value: Variant = index.get(entry_id, {})
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	return (value as Dictionary).duplicate(true)


func _branch_key(letter_id: String, npc_id: String) -> String:
	return "%s::%s" % [letter_id, npc_id]
