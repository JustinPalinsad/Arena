extends "res://scripts/enemy.gd"

enum State { CHASE, WINDUP, CHARGE, REST }

@export var charge_range := 10.0
@export var windup_time := 0.7
@export var charge_speed := 18.0
@export var charge_time := 0.8
@export var rest_time := 1.0

var state := State.CHASE
var state_time := 0.0
var charge_dir := Vector3.ZERO


# Chases, flashes white, then rushes in a straight line.
func act(delta: float, to_player: Vector3) -> void:
	state_time -= delta
	match state:
		State.CHASE:
			velocity = to_player.normalized() * speed
			if to_player.length() < charge_range:
				state = State.WINDUP
				state_time = windup_time
				set_flash(flash_material)
		State.WINDUP:
			velocity = Vector3.ZERO
			charge_dir = to_player.normalized()
			if state_time <= 0.0:
				set_flash(normal_material)
				state = State.CHARGE
				state_time = charge_time
		State.CHARGE:
			velocity = charge_dir * charge_speed
			if cooldown <= 0.0 and to_player.length() < attack_range:
				cooldown = attack_delay
				player.take_damage(damage)
			if state_time <= 0.0:
				state = State.REST
				state_time = rest_time
		State.REST:
			velocity = Vector3.ZERO
			if state_time <= 0.0:
				state = State.CHASE


func face(to_player: Vector3) -> void:
	if state == State.CHARGE and charge_dir != Vector3.ZERO:
		look_at(global_position + charge_dir)
	else:
		super(to_player)
