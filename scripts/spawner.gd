extends Node3D

signal wave_cleared

const NORMAL := preload("res://scenes/enemy.tscn")
const FAST := preload("res://scenes/enemy_fast.tscn")
const TANK := preload("res://scenes/enemy_tank.tscn")
const SHOOTER := preload("res://scenes/enemy_shooter.tscn")
const CHARGER := preload("res://scenes/enemy_charger.tscn")
const SWARM := preload("res://scenes/enemy_swarm.tscn")
const SPLITTER := preload("res://scenes/enemy_splitter.tscn")
const BOSS := preload("res://scenes/enemy_boss.tscn")

# Which wave each enemy type first appears on.
const TYPES := [
	{"scene": NORMAL, "min_wave": 1},
	{"scene": FAST, "min_wave": 2},
	{"scene": TANK, "min_wave": 3},
	{"scene": SHOOTER, "min_wave": 4},
	{"scene": CHARGER, "min_wave": 6},
	{"scene": SWARM, "min_wave": 7},
	{"scene": SPLITTER, "min_wave": 8},
]

@export var spawn_radius := 16.0
@export var spawn_delay := 0.8
@export var min_spawn_delay := 0.3
@export var wave_pause := 3.0
@export var health_per_wave := 0.10
@export var speed_per_wave := 0.02
@export var max_speed_bonus := 0.5
@export var wave_bonus := 50
@export var boss_every := 5
@export var elite_from_wave := 5
@export var swarm_size := 6

var wave := 0
var to_spawn := 0
var timer := 0.0
var waiting := false
var boss_pending := false


func _ready() -> void:
	start_wave()


func _process(delta: float) -> void:
	timer -= delta
	if timer > 0.0:
		return

	if boss_pending or to_spawn > 0:
		timer = max(spawn_delay - wave * 0.03, min_spawn_delay)
		if boss_pending:
			boss_pending = false
			add_enemy(BOSS, randf() * TAU, false)
		else:
			to_spawn -= 1
			spawn_enemy()
	elif get_tree().get_nodes_in_group("enemies").is_empty() and not waiting:
		waiting = true
		var player = get_tree().get_first_node_in_group("player")
		player.add_score(wave * wave_bonus)
		wave_cleared.emit()


func next_wave() -> void:
	waiting = false
	timer = wave_pause
	start_wave()


func start_wave() -> void:
	wave += 1
	to_spawn = 3 + wave * 2
	boss_pending = wave % boss_every == 0


func get_pool() -> Array:
	var pool := []
	for entry in TYPES:
		if wave >= entry.min_wave:
			pool.append(entry.scene)
	# one extra tank in the mix every 3 waves
	for i in floori((wave - 3) / 3.0):
		pool.append(TANK)
	return pool


func spawn_enemy() -> void:
	var scene: PackedScene = get_pool().pick_random()
	var angle := randf() * TAU
	if scene == SWARM:
		to_spawn = max(to_spawn - 2, 0)
		for i in swarm_size:
			add_enemy(scene, angle + randf_range(-0.3, 0.3), false)
	else:
		add_enemy(scene, angle, true)


func add_enemy(scene: PackedScene, angle: float, can_be_elite: bool) -> void:
	var enemy := scene.instantiate() as Node3D
	enemy.set("health", maxi(roundi(enemy.get("health") * (1.0 + health_per_wave * (wave - 1))), 1))
	enemy.set("speed", enemy.get("speed") * (1.0 + min(speed_per_wave * (wave - 1), max_speed_bonus)))
	if can_be_elite and wave >= elite_from_wave and randf() < min(0.1 + 0.03 * (wave - elite_from_wave), 0.4):
		enemy.set("elite", true)
	get_parent().add_child(enemy)
	enemy.global_position = Vector3(cos(angle) * spawn_radius, 1.0, sin(angle) * spawn_radius)
