extends Node
## 放在每个可游玩场景中的环境音区域。
## 场景进入时通知 AudioManager 切换对应的程序化环境循环。

@export_enum("alley_wind", "dock_water", "bookstore_quiet") var track: String = "alley_wind"


func _ready() -> void:
	AudioManager.play_ambience(track)
