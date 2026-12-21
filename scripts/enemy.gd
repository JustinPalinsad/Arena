extends CharacterBody3D

@export var speed := 4.0
@export var health := 3
@export var damage := 1
@export var attack_range := 1.6
@export var attack_delay := 1.0
@export var death_sound: AudioStream = preload("res://assets/audio/explosionCrunch_002.ogg")

var player
var cooldown := 0.0

var flash_material := StandardMaterial3D.new()


var material := StandardMaterial3D.new()

@export var base_color := Color(0.8, 0.1, 0.1)


func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	flash_material.albedo_color = Color.WHITE


func _physics_process(delta: float) -> void:
	if player == null:
		return

	var to_player: Vector3 = player.global_position - global_position
	to_player.y = 0.0

	cooldown -= delta
	if to_player.length() > attack_range:
		velocity = to_player.normalized() * speed
	else:
		velocity = Vector3.ZERO
		if cooldown <= 0.0:
			cooldown = attack_delay
			player.take_damage(damage)
	
	if to_player.length() > 0.1:
		look_at(global_position + to_player)

	move_and_slide()


func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		play_death_sound()
		queue_free()
		return
	set_flash(flash_material)
	create_tween().tween_callback(set_flash.bind(null)).set_delay(0.1)


func set_flash(material: Material) -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		mesh.material_override = material

func play_death_sound() -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = death_sound
	sound.volume_db = -8.0
	sound.pitch_scale = randf_range(0.9, 1.1)
	get_parent().add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()
