extends CanvasLayer

@onready var label: Label = $CenterContainer/VBoxContainer/Label
@onready var button: Button = $CenterContainer/VBoxContainer/Button
@onready var spawner = $"../Spawner"
@onready var player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	visible = false
	button.text = "Restart"
	button.pressed.connect(restart)
	player.died.connect(show_game_over)


func show_game_over() -> void:
	label.text = "Game Over\nYou reached wave %d" % spawner.wave
	visible = true
	get_tree().paused = true


func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
