extends "res://scripts/enemy.gd"

const ENEMY_BULLET := preload("res://scenes/enemy_bullet.tscn")

@export var min_distance := 7.0
@export var max_distance := 12.0


# Keeps its distance and shoots.
func act(_delta: float, to_player: Vector3) -> void:
	var dist := to_player.length()
	if dist > max_distance:
		velocity = to_player.normalized() * speed
	elif dist < min_distance:
		velocity = -to_player.normalized() * speed
	else:
		velocity = Vector3.ZERO

	if cooldown <= 0.0 and dist <= max_distance + 2.0:
		cooldown = attack_delay
		shoot(to_player)


func shoot(to_player: Vector3) -> void:
	var bullet := ENEMY_BULLET.instantiate() as Node3D
	get_parent().add_child(bullet)
	bullet.global_position = Vector3(global_position.x, player.global_position.y, global_position.z)
	bullet.look_at(bullet.global_position + to_player)
