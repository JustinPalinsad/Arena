extends CharacterBody3D

@export var health := 5

@export var speed := 8.0
@export var fire_delay := 0.2
@export var bullet_scene: PackedScene

@export var bullet_damage := 1

@onready var model: Node3D = $Model
@onready var muzzle: Marker3D = $Model/Muzzle
@onready var camera: Camera3D = $Camera3D

var cooldown := 0.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	velocity = Vector3(input.x, 0.0, input.y) * speed
	move_and_slide()

	aim_at_mouse()

	cooldown -= delta
	if Input.is_action_pressed("shoot") and cooldown <= 0.0:
		cooldown = max(fire_delay, 0.05)
		shoot()


func aim_at_mouse() -> void:
	var mouse := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse)
	var ray_dir := camera.project_ray_normal(mouse)
	var hit = Plane(Vector3.UP, model.global_position.y).intersects_ray(ray_origin, ray_dir)
	if hit != null and hit.distance_to(model.global_position) > 0.1:
		model.look_at(hit)


func shoot() -> void:
	var bullet := bullet_scene.instantiate() as Node3D
	bullet.set("damage", bullet_damage)
	get_parent().add_child(bullet)
	bullet.global_transform = muzzle.global_transform

func take_damage(amount: int) -> void:
	health -= amount
	print("Player health: ", health)
	if health <= 0:
		get_tree().reload_current_scene()
