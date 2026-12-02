extends Node2D
## 数据驱动 NPC 生成器。
##
## 每个场景放一个 NPCs 节点，设置 location_id；
## 启动时从 StoryDB 取出该地点的 NPC 数据并实例化 npc.tscn。
## NPC 的位置、作息、头像占位标识与所有对话均来自 JSON。

const NPC_SCENE := preload("res://scenes/actors/npc.tscn")

@export var location_id: String = "town"


func _ready() -> void:
	for npc_data in StoryDB.get_npcs_for_location(location_id):
		_spawn_npc(npc_data)


func _spawn_npc(npc_data: Dictionary) -> void:
	var npc_id := str(npc_data.get("id", "")).strip_edges()
	if npc_id.is_empty():
		push_warning("NPC 数据缺少 id，已跳过。")
		return

	var location: Dictionary = npc_data.get("location", {})
	var spawn_position := Vector2(
		float(location.get("x", 0.0)),
		float(location.get("y", 0.0))
	)

	var npc := NPC_SCENE.instantiate() as Node2D
	npc.name = npc_id
	npc.position = spawn_position
	npc.set("npc_id", npc_id)
	add_child(npc)
