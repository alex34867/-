extends CanvasModulate
## 昼夜光照：仅给 2D 世界叠色，不改变 HUD/对话框等 CanvasLayer。
## 颜色与时长都只是代码占位；正式美术阶段可替换为灯光与调色。

const DAY_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const NIGHT_COLOR := Color(0.47, 0.54, 0.78, 1.0)
const TRANSITION_DURATION := 0.35

var _tween: Tween


func _ready() -> void:
	WorldClock.time_changed.connect(_on_time_changed)
	_apply_color(false)


func _on_time_changed(_period: String) -> void:
	_apply_color(true)


func _apply_color(animated: bool) -> void:
	var target := NIGHT_COLOR if WorldClock.is_night() else DAY_COLOR

	if _tween != null and _tween.is_valid():
		_tween.kill()

	if not animated:
		color = target
		return

	_tween = create_tween()
	_tween.tween_property(self, "color", target, TRANSITION_DURATION)
