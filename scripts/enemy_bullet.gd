extends Area3D

@export var speed := 12.0
@export var damage := 1
@export var lifetime := 4.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += -transform.basis.z * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		body.take_damage(damage)
	queue_free()
