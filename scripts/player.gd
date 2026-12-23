extends CharacterBody3D

signal died

@export var health := 5
@export var max_health := 5

@export var speed := 8.0
@export var fire_delay := 0.2
@export var bullet_scene: PackedScene

@export var bullet_damage := 1
@export var bullet_speed := 30.0
@export var bullet_lifetime := 2.0
@export var pierce := 0
@export var extra_shots := 0
@export var crit_chance := 0.0
@export var lifesteal := 0.0
@export var invuln_time := 0.0
@export var regen := 0.0
@export var score_mult := 1.0

@export var dash_speed := 25.0
@export var dash_time := 0.15
@export var dash_cooldown := 1.0

@onready var model: Node3D = $Model
@onready var muzzle: Marker3D = $Model/Muzzle
@onready var camera: Camera3D = $Camera3D
@onready var hurt_sound: AudioStreamPlayer = $HurtSound
@onready var shoot_sound: AudioStreamPlayer = $ShootSound

var dash_left := 0.0
var dash_wait := 0.0
var dash_dir := Vector3.ZERO

var cooldown := 0.0
var shake := 0.0
var score := 0
var invuln_left := 0.0
var regen_buffer := 0.0


func _ready() -> void:
	add_to_group("player")


func _process(delta: float) -> void:
	shake = move_toward(shake, 0.0, delta * 2.0)
	camera.h_offset = randf_range(-1.0, 1.0) * shake
	camera.v_offset = randf_range(-1.0, 1.0) * shake

	if regen > 0.0 and health > 0 and health < max_health:
		regen_buffer += regen * delta
		if regen_buffer >= 1.0:
			regen_buffer -= 1.0
			heal(1)


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	invuln_left -= delta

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

	var count := 1 + extra_shots
	for i in count:
		var bullet := bullet_scene.instantiate() as Node3D
		var damage := bullet_damage
		if randf() < crit_chance:
			damage *= 2
		bullet.set("damage", damage)
		bullet.set("speed", bullet_speed)
		bullet.set("lifetime", bullet_lifetime)
		bullet.set("pierce", pierce)
		get_parent().add_child(bullet)
		bullet.global_transform = muzzle.global_transform
		bullet.rotate_y(deg_to_rad((i - (count - 1) / 2.0) * 8.0))


func take_damage(amount: int) -> void:
	if invuln_left > 0.0:
		return
	invuln_left = invuln_time
	shake = 0.4
	hurt_sound.play()
	health -= amount
	print("Player health: ", health)
	if health <= 0:
		died.emit()


func heal(amount: int) -> void:
	health = min(health + amount, max_health)


func add_score(amount: int) -> void:
	score += roundi(amount * score_mult)


func on_kill(points: int) -> void:
	add_score(points)
	if randf() < lifesteal:
		heal(1)
