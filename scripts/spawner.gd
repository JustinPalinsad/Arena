extends Node3D

signal wave_cleared

@export var enemy_scenes: Array[PackedScene]
@export var spawn_radius := 16.0
@export var spawn_delay := 0.8
@export var wave_pause := 3.0

var wave := 0
var to_spawn := 0
var timer := 0.0
var waiting := false


func _ready() -> void:
	start_wave()


func _process(delta: float) -> void:
	timer -= delta
	if timer > 0.0:
		return

	if to_spawn > 0:
		timer = spawn_delay
		to_spawn -= 1
		spawn_enemy()
	elif get_tree().get_nodes_in_group("enemies").is_empty() and not waiting:
		waiting = true
		wave_cleared.emit()


func next_wave() -> void:
	waiting = false
	timer = wave_pause
	start_wave()


func start_wave() -> void:
	wave += 1
	to_spawn = 3 + wave * 2


func spawn_enemy() -> void:
	var pool: Array = enemy_scenes
	if wave < 3:
		pool = enemy_scenes.slice(0, 2)

	var angle := randf() * TAU
	var enemy := pool.pick_random().instantiate() as Node3D
	get_parent().add_child(enemy)
	enemy.global_position = Vector3(cos(angle) * spawn_radius, 1.0, sin(angle) * spawn_radius)
