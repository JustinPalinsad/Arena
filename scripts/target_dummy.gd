extends StaticBody3D

@export var health := 3


func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
