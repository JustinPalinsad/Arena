extends "res://scripts/enemy.gd"

const CHILD := preload("res://scenes/enemy_swarm.tscn")


# Breaks into two small enemies when killed.
func on_death() -> void:
	var parent := get_parent()
	for i in 2:
		var child := CHILD.instantiate() as Node3D
		child.position = global_position + Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		parent.add_child.call_deferred(child)
