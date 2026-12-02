extends CharacterBody2D
## 玩家：四方向步行 + 纯代码像素占位动画。
##
## 这里不依赖任何贴图：_draw() 用色块画出身体、围巾与邮差包。
## 将来替换为 Sprite2D / AnimatedSprite2D 时，只需要删除 _draw() 相关代码，
## 保留移动与交互逻辑即可。

const WALK_SPEED := 96.0
const WALK_ANIMATION_SPEED := 9.0

const SHADOW_COLOR := Color(0.08, 0.06, 0.08, 0.22)
const COAT_COLOR := Color("7a5c4a")
const COAT_DARK_COLOR := Color("5b4236")
const SCARF_COLOR := Color("c96f4a")
const SKIN_COLOR := Color("e6b98f")
const HAIR_COLOR := Color("3a2b28")
const BOOT_COLOR := Color("2f2729")
const BAG_COLOR := Color("9e6e42")
const EYE_COLOR := Color("251d1c")

enum Facing {
	DOWN,
	UP,
	LEFT,
	RIGHT
}

var _facing: int = Facing.DOWN
var _is_walking := false
var _walk_clock := 0.0

@onready var _interaction_prompt: Label = $InteractionPrompt
@onready var _prompt_icon = $PromptIcon
# 不写死为 Area2D，便于访问 InteractionSensor 自定义的 target_changed 信号。
@onready var _sensor = $InteractionSensor


func _ready() -> void:
	_interaction_prompt.visible = false
	_prompt_icon.visible = false
	_sensor.target_changed.connect(_on_interaction_target_changed)
	DialogueBox.dialogue_started.connect(_on_dialogue_started)
	DialogueBox.dialogue_finished.connect(_on_dialogue_finished)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * WALK_SPEED

	_is_walking = direction.length_squared() > 0.01
	if _is_walking:
		_facing = _direction_to_facing(direction)
		_walk_clock += delta * WALK_ANIMATION_SPEED
	else:
		_walk_clock = 0.0

	move_and_slide()
	queue_redraw()


func _draw() -> void:
	var bob := 0.0
	var stride := 0.0
	if _is_walking:
		var phase := _walk_clock * TAU
		bob = absf(sin(phase)) * 1.5
		stride = sin(phase) * 2.0

	var lift := -bob

	# 影子
	draw_rect(Rect2(-7.0, 0.0, 14.0, 3.0), SHADOW_COLOR)

	# 走动的两只靴子
	draw_rect(Rect2(-5.0 + stride, -4.0, 4.0, 4.0), BOOT_COLOR)
	draw_rect(Rect2(1.0 - stride, -4.0, 4.0, 4.0), BOOT_COLOR)

	# 邮差包
	draw_rect(Rect2(-10.0, -17.0 + lift, 4.0, 9.0), BAG_COLOR)
	draw_rect(Rect2(-10.0, -14.0 + lift, 4.0, 2.0), Color("efe1bd"))

	# 外套与围巾
	draw_rect(Rect2(-6.0, -19.0 + lift, 12.0, 15.0), COAT_COLOR)
	draw_rect(Rect2(-6.0, -5.0 + lift, 12.0, 2.0), COAT_DARK_COLOR)
	draw_rect(Rect2(-6.0, -20.0 + lift, 12.0, 3.0), SCARF_COLOR)

	# 头部：朝向不同时，五官/头发也不同
	var head_rect := Rect2(-5.0, -31.0 + lift, 10.0, 11.0)
	if _facing == Facing.UP:
		draw_rect(head_rect, HAIR_COLOR)
		draw_rect(Rect2(-5.0, -22.0 + lift, 10.0, 2.0), HAIR_COLOR.darkened(0.25))
	else:
		draw_rect(head_rect, SKIN_COLOR)
		draw_rect(Rect2(-6.0, -31.0 + lift, 12.0, 4.0), HAIR_COLOR)

		if _facing == Facing.DOWN:
			draw_rect(Rect2(-3.0, -25.0 + lift, 2.0, 2.0), EYE_COLOR)
			draw_rect(Rect2(1.0, -25.0 + lift, 2.0, 2.0), EYE_COLOR)
		elif _facing == Facing.LEFT:
			draw_rect(Rect2(-4.0, -25.0 + lift, 2.0, 2.0), EYE_COLOR)
			draw_rect(Rect2(-6.0, -28.0 + lift, 2.0, 8.0), HAIR_COLOR)
		else:
			draw_rect(Rect2(2.0, -25.0 + lift, 2.0, 2.0), EYE_COLOR)
			draw_rect(Rect2(4.0, -28.0 + lift, 2.0, 8.0), HAIR_COLOR)


func _direction_to_facing(direction: Vector2) -> int:
	# 以分量更大的轴决定四方向朝向。
	if absf(direction.x) > absf(direction.y):
		return Facing.RIGHT if direction.x > 0.0 else Facing.LEFT
	return Facing.DOWN if direction.y > 0.0 else Facing.UP


func _on_interaction_target_changed(target: Node) -> void:
	_apply_prompt(target)


func _apply_prompt(target: Node) -> void:
	var has_target := target != null and is_instance_valid(target)
	_interaction_prompt.visible = has_target
	_prompt_icon.visible = has_target
	if not has_target:
		return

	var is_secret := false
	if target.has_method("has_available_hidden_clue"):
		is_secret = bool(target.has_available_hidden_clue())

	_interaction_prompt.text = "E  秘密" if is_secret else "E  交谈"
	_interaction_prompt.add_theme_color_override(
		"font_color",
		Color("e1c3ff") if is_secret else Color("fff5d6")
	)
	_prompt_icon.set_secret(is_secret)


func _on_dialogue_started() -> void:
	_interaction_prompt.visible = false
	_prompt_icon.visible = false


func _on_dialogue_finished() -> void:
	# 延迟一帧，让 NPC 对话回调先完成线索/投递状态更新，再判断提示类型。
	call_deferred("_refresh_prompt_from_sensor")


func _refresh_prompt_from_sensor() -> void:
	_apply_prompt(_sensor.get_current_target())
