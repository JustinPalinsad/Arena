extends Area3D

@export var speed := 30.0
@export var damage := 1
@export var lifetime := 2.0
@export var pierce := 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += -transform.basis.z * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		if pierce > 0:
			pierce -= 1
			return
	queue_free()
