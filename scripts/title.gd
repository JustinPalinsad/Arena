extends Control


func _ready() -> void:
	$CenterContainer/VBoxContainer/Button.pressed.connect(start)


func start() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
