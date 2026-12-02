extends StaticBody2D
## 数据驱动的可对话 NPC。
##
## 对话文本、基础循环、线索对话组、投递分支全部来自 data/story/npcs.json；
## 线索是否出现由 letters.json 中对应线索的 unlock_conditions 决定。
## 本脚本只负责：显示占位角色、按作息显隐、选择可用对话、应用 effects。

@export var npc_id: String = ""

const SKIN_COLOR := Color("e3b58b")
const HAIR_COLOR := Color("3b2d29")
const EYE_COLOR := Color("241c1b")
const SHADOW_COLOR := Color(0.08, 0.06, 0.08, 0.2)
const DEFAULT_COLOR := Color("8f6b50")

var _data: Dictionary = {}
var _display_name := ""
var _avatar_placeholder := ""
var _placeholder_color := DEFAULT_COLOR
var _base_dialogue_index := 0
var _is_active := false

@onready var _name_label: Label = $NameLabel


func _ready() -> void:
	_data = StoryDB.get_npc(npc_id)
	if _data.is_empty():
		push_error("找不到 NPC 数据：%s" % npc_id)
		visible = false
		collision_layer = 0
		return

	_display_name = str(_data.get("name", npc_id))
	_avatar_placeholder = str(_data.get("avatar_placeholder", ""))
	_placeholder_color = Color.from_string(
		str(_data.get("placeholder_color", "")),
		DEFAULT_COLOR
	)

	_name_label.text = _display_name
	set_meta("avatar_placeholder", _avatar_placeholder)
	WorldClock.time_changed.connect(_on_time_changed)
	_apply_schedule()
	queue_redraw()


## 由玩家的 InteractionSensor 调用。
func interact() -> void:
	if not _is_active or DialogueBox.is_open():
		return

	# 如果有该 NPC 能接收的信件，先打开投递选择；面板内仍可选择“聊一聊”。
	var deliveries := StoryDB.get_deliverable_letters_for_npc(npc_id)
	if not deliveries.is_empty():
		DeliveryPanel.open(
			npc_id,
			_display_name,
			deliveries,
			_on_delivery_selected.bind(npc_id),
			_continue_chat
		)
		return

	_continue_chat()


func get_avatar_placeholder() -> String:
	return _avatar_placeholder


## 供玩家交互提示图标判断是否使用“秘密”标识。
func has_available_hidden_clue() -> bool:
	if not _is_active:
		return false
	return StoryDB.has_available_hidden_clue(npc_id)


func _continue_chat() -> void:
	# 满足条件的隐藏线索优先；同一时间只开放一组，数据顺序即优先级。
	for clue_group in StoryDB.get_available_clue_dialogues(npc_id):
		var clue_lines := _build_lines(clue_group)
		if not clue_lines.is_empty():
			_play_dialogue(clue_group, clue_lines, true)
			return

	var base_dialogues := StoryDB.get_available_base_dialogues(npc_id)
	if base_dialogues.is_empty():
		push_warning("NPC %s 没有可用的基础对话。" % npc_id)
		return

	var base_group: Dictionary = base_dialogues[_base_dialogue_index % base_dialogues.size()]
	_base_dialogue_index += 1
	var base_lines := _build_lines(base_group)
	if base_lines.is_empty():
		return
	_play_dialogue(base_group, base_lines, false)


func _on_delivery_selected(letter_id: String, delivery_npc_id: String) -> void:
	if delivery_npc_id != npc_id:
		push_warning("投递面板的 NPC 与当前 NPC 不一致。")
		return

	var letter := StoryDB.get_letter(letter_id)
	var branch := StoryDB.get_letter_branch(letter_id, npc_id)
	if letter.is_empty() or branch.is_empty():
		push_warning("找不到投递分支：%s / %s" % [letter_id, npc_id])
		return

	var lines: Array = []
	var delivery_dialogue := StoryDB.get_delivery_dialogue(
		npc_id,
		letter_id,
		str(branch.get("branch_id", ""))
	)

	# 先播放信件分支故事，再播放该 NPC 的专属收尾对话。
	lines.append_array(_build_lines_from_array(branch.get("dialogue", [])))
	if not delivery_dialogue.is_empty():
		lines.append_array(_build_lines(delivery_dialogue))

	if lines.is_empty():
		push_warning("投递分支没有可播放的台词：%s" % letter_id)
		return

	var callback := _on_delivery_dialogue_finished.bind(letter_id)
	DialogueBox.show_dialogue(lines, _display_name, callback)


func _on_delivery_dialogue_finished(letter_id: String) -> void:
	if not StoryDB.deliver_letter(letter_id, npc_id):
		push_warning("投递失败：%s -> %s" % [letter_id, npc_id])
		return

	var letter := StoryDB.get_letter(letter_id)
	HUD.show_notice("已送达《%s》" % str(letter.get("title", letter_id)))


func _play_dialogue(group: Dictionary, lines: Array, is_clue: bool) -> void:
	var callback := _on_dialogue_finished.bind(group, is_clue)
	DialogueBox.show_dialogue(lines, _display_name, callback)


func _on_dialogue_finished(group: Dictionary, is_clue: bool) -> void:
	GameState.record_dialogue(str(group.get("id", "")))
	GameState.apply_effects(group.get("effects", {}))

	if is_clue:
		var clue_id := str(group.get("clue_id", "")).strip_edges()
		if not clue_id.is_empty():
			GameState.unlock_hidden_clue(clue_id)


func _build_lines(group: Dictionary) -> Array:
	return _build_lines_from_array(group.get("lines", []))


func _build_lines_from_array(raw_lines: Variant) -> Array:
	var lines: Array = []
	if typeof(raw_lines) != TYPE_ARRAY:
		return lines

	for raw_line in raw_lines:
		if typeof(raw_line) != TYPE_DICTIONARY:
			continue
		var line: Dictionary = raw_line
		var text := str(line.get("text", "")).strip_edges()
		if text.is_empty():
			continue
		lines.append({
			"speaker": str(line.get("speaker", _display_name)),
			"text": text
		})
	return lines


func _on_time_changed(_period: String) -> void:
	_apply_schedule()


func _apply_schedule() -> void:
	_is_active = StoryDB.is_npc_data_active(_data)
	visible = _is_active
	collision_layer = 2 if _is_active else 0


func _draw() -> void:
	draw_rect(Rect2(-8.0, 0.0, 16.0, 3.0), SHADOW_COLOR)

	draw_rect(Rect2(-7.0, -19.0, 14.0, 17.0), _placeholder_color)
	draw_rect(Rect2(-7.0, -7.0, 14.0, 2.0), _placeholder_color.darkened(0.22))

	draw_rect(Rect2(-5.0, -29.0, 10.0, 10.0), SKIN_COLOR)
	draw_rect(Rect2(-6.0, -30.0, 12.0, 4.0), HAIR_COLOR)
	draw_rect(Rect2(-3.0, -24.0, 2.0, 2.0), EYE_COLOR)
	draw_rect(Rect2(1.0, -24.0, 2.0, 2.0), EYE_COLOR)

	draw_rect(Rect2(-7.0, -21.0, 14.0, 3.0), _placeholder_color.lightened(0.2))
