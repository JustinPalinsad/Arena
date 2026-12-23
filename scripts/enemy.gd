extends CharacterBody3D

@export var speed := 4.0
@export var health := 3
@export var damage := 1
@export var attack_range := 1.6
@export var attack_delay := 1.0
@export var points := 10
@export var tint := Color(0, 0, 0, 0)
@export var death_sound: AudioStream = preload("res://assets/audio/explosionCrunch_002.ogg")

var player
var cooldown := 0.0
var elite := false
var normal_material: Material = null

var flash_material := StandardMaterial3D.new()


var material := StandardMaterial3D.new()

@export var base_color := Color(0.8, 0.1, 0.1)


func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	flash_material.albedo_color = Color.WHITE

	if elite:
		health = ceili(health * 2.0)
		speed *= 1.25
		points *= 2
		normal_material = make_material(Color(1.0, 0.8, 0.1), true)
	elif tint.a > 0.0:
		normal_material = make_material(tint, false)
	if normal_material != null:
		set_flash(normal_material)


func _physics_process(delta: float) -> void:
	if player == null:
		return

	var to_player: Vector3 = player.global_position - global_position
	to_player.y = 0.0

	cooldown -= delta
	act(delta, to_player)
	face(to_player)
	move_and_slide()


# Default behaviour: chase the player and hit when close.
# Other enemy types override this.
func act(_delta: float, to_player: Vector3) -> void:
	if to_player.length() > attack_range:
		velocity = to_player.normalized() * speed
	else:
		velocity = Vector3.ZERO
		if cooldown <= 0.0:
			cooldown = attack_delay
			player.take_damage(damage)


func face(to_player: Vector3) -> void:
	if to_player.length() > 0.1:
		look_at(global_position + to_player)


func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		if is_instance_valid(player):
			player.on_kill(points)
		on_death()
		play_death_sound()
		queue_free()
		return
	set_flash(flash_material)
	create_tween().tween_callback(set_flash.bind(normal_material)).set_delay(0.1)


func on_death() -> void:
	pass


func make_material(color: Color, glow: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if glow:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.6
	return m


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
