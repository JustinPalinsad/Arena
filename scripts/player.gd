extends CharacterBody3D

signal died

@export var health := 5

@export var speed := 8.0
@export var fire_delay := 0.2
@export var bullet_scene: PackedScene

@export var bullet_damage := 1

@onready var model: Node3D = $Model
@onready var muzzle: Marker3D = $Model/Muzzle
@onready var camera: Camera3D = $Camera3D
@onready var hurt_sound: AudioStreamPlayer = $HurtSound


@onready var shoot_sound: AudioStreamPlayer = $ShootSound

@export var dash_speed := 25.0
@export var dash_time := 0.15
@export var dash_cooldown := 1.0

var dash_left := 0.0
var dash_wait := 0.0
var dash_dir := Vector3.ZERO

var cooldown := 0.0

var shake := 0.0

func _ready() -> void:
	add_to_group("player")

func _process(delta: float) -> void:
	shake = move_toward(shake, 0.0, delta * 2.0)
	camera.h_offset = randf_range(-1.0, 1.0) * shake
	camera.v_offset = randf_range(-1.0, 1.0) * shake

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	dash_wait -= delta
	if Input.is_action_just_pressed("dash") and dash_wait <= 0.0 and input != Vector2.ZERO:
		dash_left = dash_time
		dash_wait = dash_cooldown
		dash_dir = Vector3(input.x, 0.0, input.y).normalized()

	if dash_left > 0.0:
		dash_left -= delta
		velocity = dash_dir * dash_speed
	else:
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
	shoot_sound.pitch_scale = randf_range(0.9, 1.1)
	shoot_sound.play()
	var bullet := bullet_scene.instantiate() as Node3D
	bullet.set("damage", bullet_damage)
	get_parent().add_child(bullet)
	bullet.global_transform = muzzle.global_transform

func take_damage(amount: int) -> void:
	shake = 0.4
	hurt_sound.play()
	health -= amount
	print("Player health: ", health)
	if health <= 0:
			if health <= 0: 
				died.emit()
