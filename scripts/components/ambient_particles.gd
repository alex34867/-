extends Node2D
## 低成本环境粒子：纯代码绘制，不创建纹理或 GPUParticles。
## leaves       —— 少量落叶缓慢下落、左右漂移；
## water_glints —— 水面短光点忽明忽暗。
##
## 数量刻意控制在 6–16 个，只更新简单位置并重绘矩形/短线。

@export_enum("leaves", "water_glints") var effect: String = "leaves"
@export var spawn_rect := Rect2(0, 0, 640, 360)
@export var count := 12
@export var seed_value := 1

const LEAF_COLORS := [
	Color("9d7a4f"),
	Color("b58d5c"),
	Color("7f8f5c"),
	Color("a9694e"),
]

var _particles: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _time := 0.0


func _ready() -> void:
	_rng.seed = seed_value
	for i in range(count):
		_particles.append(_make_particle(true))
	set_process(true)


func _process(delta: float) -> void:
	_time += delta

	for particle in _particles:
		if effect == "leaves":
			particle["pos"] += Vector2(
				particle["drift"] * delta + sin(_time * particle["sway"] + particle["phase"]) * 3.0 * delta,
				particle["speed"] * delta
			)
			particle["rot"] += particle["spin"] * delta
			if particle["pos"].y > spawn_rect.end.y + 6.0:
				_reset_leaf(particle)
		else:
			particle["phase"] += delta * particle["twinkle"]
			particle["pos"].x += particle["drift"] * delta
			if particle["pos"].x > spawn_rect.end.x + 4.0:
				particle["pos"].x = spawn_rect.position.x - 4.0

	queue_redraw()


func _draw() -> void:
	if effect == "leaves":
		for particle in _particles:
			draw_set_transform(particle["pos"], particle["rot"], Vector2.ONE)
			draw_rect(Rect2(-2.5, -1.0, 5.0, 2.0), particle["color"])
			draw_rect(Rect2(1.0, -1.8, 2.0, 1.2), particle["color"].lightened(0.15))
			draw_rect(Rect2(-3.2, 0.2, 2.0, 1.0), particle["color"].darkened(0.18))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		for particle in _particles:
			var alpha: float = 0.14 + absf(sin(particle["phase"])) * 0.42
			var color := Color(0.78, 0.92, 1.0, alpha)
			var pos: Vector2 = particle["pos"]
			draw_rect(Rect2(pos, Vector2(particle["length"], 1.0)), color)
			draw_rect(Rect2(pos + Vector2(1.0, 1.0), Vector2(particle["length"] * 0.55, 1.0)), Color(0.95, 0.9, 0.63, alpha * 0.7))


func _make_particle(initial: bool) -> Dictionary:
	if effect == "leaves":
		var particle := {
			"pos": Vector2(
				_rng.randf_range(spawn_rect.position.x, spawn_rect.end.x),
				_rng.randf_range(spawn_rect.position.y, spawn_rect.end.y)
			),
			"speed": _rng.randf_range(8.0, 19.0),
			"drift": _rng.randf_range(-5.0, 5.0),
			"sway": _rng.randf_range(0.5, 1.6),
			"phase": _rng.randf_range(0.0, TAU),
			"rot": _rng.randf_range(0.0, TAU),
			"spin": _rng.randf_range(-1.8, 1.8),
			"color": LEAF_COLORS[_rng.randi_range(0, LEAF_COLORS.size() - 1)],
		}
		if initial:
			particle["pos"].y = _rng.randf_range(spawn_rect.position.y, spawn_rect.end.y)
		return particle

	return {
		"pos": Vector2(
			_rng.randf_range(spawn_rect.position.x, spawn_rect.end.x),
			_rng.randf_range(spawn_rect.position.y, spawn_rect.end.y)
		),
		"phase": _rng.randf_range(0.0, TAU),
		"twinkle": _rng.randf_range(0.8, 2.2),
		"drift": _rng.randf_range(1.0, 4.0),
		"length": _rng.randf_range(3.0, 8.0),
	}


func _reset_leaf(particle: Dictionary) -> void:
	particle["pos"] = Vector2(
		_rng.randf_range(spawn_rect.position.x, spawn_rect.end.x),
		spawn_rect.position.y - _rng.randf_range(2.0, 18.0)
	)
	particle["speed"] = _rng.randf_range(8.0, 19.0)
	particle["drift"] = _rng.randf_range(-5.0, 5.0)
	particle["color"] = LEAF_COLORS[_rng.randi_range(0, LEAF_COLORS.size() - 1)]
