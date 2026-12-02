extends Node2D
## 出生点标记，无任何画面。
## SceneManager 按 spawn_id 找到它，并把玩家移到它的位置。

@export var spawn_id: String = "default"
