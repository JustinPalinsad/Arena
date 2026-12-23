extends "res://scripts/enemy.gd"

const ENEMY_BULLET := preload("res://scenes/enemy_bullet.tscn")

@export var shoot_delay := 3.0

var max_hp := 1
var shoot_timer := 2.0


func _ready() -> void:
	super()
	max_hp = health


# Chases like a normal enemy and also fires a fan of bullets.
# Below half health it fires more bullets, more often.
func act(delta: float, to_player: Vector3) -> void:
	super(delta, to_player)
	shoot_timer -= delta
	if shoot_timer <= 0.0:
		var enraged := health * 2 <= max_hp
		shoot_timer = shoot_delay * (0.6 if enraged else 1.0)
		fire_fan(to_player, 5 if enraged else 3)


func fire_fan(to_player: Vector3, count: int) -> void:
	for i in count:
		var bullet := ENEMY_BULLET.instantiate() as Node3D
		get_parent().add_child(bullet)
		bullet.global_position = Vector3(global_position.x, player.global_position.y, global_position.z)
		bullet.look_at(bullet.global_position + to_player)
		bullet.rotate_y(deg_to_rad((i - (count - 1) / 2.0) * 15.0))
