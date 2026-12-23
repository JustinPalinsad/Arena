extends CanvasLayer

const SAVE_PATH := "user://best_score.save"

@onready var label: Label = $CenterContainer/VBoxContainer/Label
@onready var button: Button = $CenterContainer/VBoxContainer/Button
@onready var spawner = $"../Spawner"
@onready var player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	visible = false
	button.text = "Restart"
	button.pressed.connect(restart)
	player.died.connect(show_game_over)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	move_child(dim, 0)

	var box: VBoxContainer = $CenterContainer/VBoxContainer
	box.add_theme_constant_override("separation", 24)
	var title := Label.new()
	title.text = "GAME OVER"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.move_child(title, 0)
	label.theme_type_variation = &"HudLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(320, 70)


func load_best() -> int:
	if not FileAccess.file_exists(SAVE_PATH):
		return 0
	return FileAccess.open(SAVE_PATH, FileAccess.READ).get_32()


func save_best(value: int) -> void:
	FileAccess.open(SAVE_PATH, FileAccess.WRITE).store_32(value)


func show_game_over() -> void:
	var best := load_best()
	var text := "You reached wave %d\nScore: %d" % [spawner.wave, player.score]
	if player.score > best:
		save_best(player.score)
		text += "\nNEW BEST!"
	else:
		text += "\nBest: %d" % best
	label.text = text
	visible = true
	get_tree().paused = true


func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
