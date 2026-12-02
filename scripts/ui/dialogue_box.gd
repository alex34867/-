extends CanvasLayer
## 全局对话框（Autoload）。
##
## 功能：
## - 打字机逐字显示；
## - 角色名 + 正文；
## - interact / 空格：跳过打字或进入下一句；
## - Esc：直接关闭。
##
## 传入的行格式：
##   ["纯文本", {"speaker": "阿婆", "text": "有名字的台词"}]
## 后续如果需要选项，可以在行字典里增加 choices 字段，并在这里扩展按钮 UI。

signal dialogue_started
signal dialogue_finished

const TYPE_SPEED := 32.0
const ACCELERATE_MULTIPLIER := 4.0

@onready var _root: Control = $Root
@onready var _speaker_label: Label = $Root/Panel/Margin/VBox/Speaker
@onready var _text_label: Label = $Root/Panel/Margin/VBox/Text
@onready var _hint_label: Label = $Root/Panel/Margin/VBox/Hint

var _lines: Array = []
var _line_index := 0
var _fallback_speaker := ""
var _on_finished := Callable()

var _is_open := false
var _is_typing := false
var _type_accumulator := 0.0
var _visible_count := 0
var _full_char_count := 0


func _ready() -> void:
	# 对话期间暂停场景树，但对话框与 HUD 必须继续运行。
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.visible = false
	set_process(false)
	set_process_unhandled_input(true)


func is_open() -> bool:
	return _is_open


## 打开一段对话。on_finished 可选，在该段对话关闭后调用。
func show_dialogue(
	lines: Array,
	fallback_speaker: String = "",
	on_finished: Callable = Callable()
) -> void:
	if _is_open or lines.is_empty():
		return

	_lines = lines.duplicate(true)
	_line_index = 0
	_fallback_speaker = fallback_speaker
	_on_finished = on_finished
	_is_open = true

	_root.visible = true
	get_tree().paused = true
	_show_current_line()
	dialogue_started.emit()


func close() -> void:
	if not _is_open:
		return

	_is_open = false
	_is_typing = false
	set_process(false)
	_root.visible = false
	_lines.clear()
	get_tree().paused = false

	var callback := _on_finished
	_on_finished = Callable()

	# 先执行回调（记录对话、解锁线索、完成投递），再发结束信号并自动存档。
	if callback.is_valid():
		callback.call()

	GameState.autosave("dialogue_end")
	dialogue_finished.emit()


func _process(delta: float) -> void:
	if not _is_typing:
		return

	var speed := TYPE_SPEED
	if Input.is_action_pressed("text_accelerate"):
		speed *= ACCELERATE_MULTIPLIER

	_type_accumulator += delta * speed
	var previous_count := _visible_count
	_visible_count = mini(int(_type_accumulator), _full_char_count)
	_text_label.visible_characters = _visible_count

	if _visible_count > previous_count:
		AudioManager.play_typewriter_tick()

	if _visible_count >= _full_char_count:
		_finish_typing()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open:
		return

	if event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		close()
		return

	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_advance()


func _show_current_line() -> void:
	var raw_line: Variant = _lines[_line_index]
	var line: Dictionary = {}
	if typeof(raw_line) == TYPE_DICTIONARY:
		line = raw_line
	else:
		line = {"text": str(raw_line)}

	var speaker_text := str(line.get("speaker", _fallback_speaker))
	_speaker_label.text = speaker_text
	_speaker_label.visible = not speaker_text.strip_edges().is_empty()

	_text_label.text = str(line.get("text", ""))
	_text_label.visible_characters = 0
	_hint_label.visible = true
	_hint_label.text = "E / 空格  跳过    Shift 加速"

	_type_accumulator = 0.0
	_visible_count = 0
	_full_char_count = _text_label.text.length()
	_is_typing = true

	if _full_char_count <= 0:
		_finish_typing()
	else:
		set_process(true)


func _advance() -> void:
	if _is_typing:
		_finish_typing()
		return

	_line_index += 1
	if _line_index >= _lines.size():
		close()
	else:
		_show_current_line()


func _finish_typing() -> void:
	_is_typing = false
	set_process(false)
	_text_label.visible_characters = -1
	_visible_count = _full_char_count
	_hint_label.visible = true

	var is_last_line := _line_index >= _lines.size() - 1
	_hint_label.text = "E / 空格  结束" if is_last_line else "E / 空格  继续"
