extends Node2D

const AGENT_COUNT := 10
const OBSTACLE_COUNT := 12
const WORLD_SIZE := Vector2(1180, 620)
const AGENT_SPEED := 150.0
const GOAL_RADIUS := 22.0

var rng := RandomNumberGenerator.new()
var agents: Array[Dictionary] = []
var obstacles: Array[Dictionary] = []
var tick := 0
var log_file: FileAccess

func _ready() -> void:
	rng.seed = 42
	_create_obstacles()
	_create_agents()
	log_file = FileAccess.open("user://godot_ai_observations.jsonl", FileAccess.WRITE)
	set_process(true)

func _process(delta: float) -> void:
	tick += 1
	for index in agents.size():
		_update_agent(index, delta)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color(0.02, 0.03, 0.06), true)
	for obstacle in obstacles:
		draw_circle(obstacle["position"], obstacle["radius"], Color(0.9, 0.35, 0.2, 0.8))
	for agent in agents:
		draw_circle(agent["goal"], GOAL_RADIUS, Color(0.25, 0.95, 0.62, 0.45))
		draw_line(agent["position"], agent["goal"], Color(0.2, 0.8, 1.0, 0.25), 2.0)
		draw_circle(agent["position"], 12.0, Color(0.32, 0.72, 1.0, 0.95))

func _create_obstacles() -> void:
	for _i in OBSTACLE_COUNT:
		obstacles.append({
			"position": _random_point(),
			"radius": rng.randf_range(18.0, 42.0)
		})

func _create_agents() -> void:
	for id in AGENT_COUNT:
		agents.append({
			"id": id,
			"position": _random_point(),
			"velocity": Vector2.ZERO,
			"goal": _random_point(),
			"episode_reward": 0.0,
			"collisions": 0
		})

func _update_agent(index: int, delta: float) -> void:
	var agent := agents[index]
	var to_goal: Vector2 = agent["goal"] - agent["position"]
	var desired := to_goal.normalized() * AGENT_SPEED
	var avoidance := _avoidance_vector(agent["position"]) * 220.0
	agent["velocity"] = agent["velocity"].lerp(desired + avoidance, 0.12)
	agent["position"] += agent["velocity"] * delta
	agent["position"] = agent["position"].clamp(Vector2(0, 0), WORLD_SIZE)

	var collision := _has_collision(agent["position"])
	var distance := agent["position"].distance_to(agent["goal"])
	var reward := -distance / WORLD_SIZE.length()
	if collision:
		reward -= 1.0
		agent["collisions"] += 1
	if distance < GOAL_RADIUS:
		reward += 5.0
		agent["goal"] = _random_point()

	agent["episode_reward"] += reward
	agents[index] = agent
	_write_observation(agent, reward, collision)

func _avoidance_vector(position: Vector2) -> Vector2:
	var force := Vector2.ZERO
	for obstacle in obstacles:
		var offset: Vector2 = position - obstacle["position"]
		var distance := max(offset.length(), 1.0)
		if distance < obstacle["radius"] + 72.0:
			force += offset.normalized() * (1.0 - distance / (obstacle["radius"] + 72.0))
	return force

func _has_collision(position: Vector2) -> bool:
	for obstacle in obstacles:
		if position.distance_to(obstacle["position"]) < obstacle["radius"] + 12.0:
			return true
	return false

func _random_point() -> Vector2:
	return Vector2(rng.randf_range(40.0, WORLD_SIZE.x - 40.0), rng.randf_range(40.0, WORLD_SIZE.y - 40.0))

func _write_observation(agent: Dictionary, reward: float, collision: bool) -> void:
	if log_file == null:
		return
	var record := {
		"tick": tick,
		"agent_id": agent["id"],
		"x": snapped(agent["position"].x, 0.01),
		"y": snapped(agent["position"].y, 0.01),
		"vx": snapped(agent["velocity"].x, 0.01),
		"vy": snapped(agent["velocity"].y, 0.01),
		"goal_x": snapped(agent["goal"].x, 0.01),
		"goal_y": snapped(agent["goal"].y, 0.01),
		"distance_to_goal": snapped(agent["position"].distance_to(agent["goal"]), 0.01),
		"collision": collision,
		"reward": snapped(reward, 0.0001),
		"episode_reward": snapped(agent["episode_reward"], 0.0001)
	}
	log_file.store_line(JSON.stringify(record))
