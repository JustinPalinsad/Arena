extends Control

const SAVE_PATH := "user://best_score.save"

@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var best_label: Label = $CenterContainer/VBoxContainer/BestLabel
@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton


func _ready() -> void:
	start_button.pressed.connect(start)
	quit_button.pressed.connect(get_tree().quit)
	quit_button.visible = not OS.has_feature("web")
	start_button.grab_focus()

	var best := 0
	if FileAccess.file_exists(SAVE_PATH):
		best = FileAccess.open(SAVE_PATH, FileAccess.READ).get_32()
	best_label.text = "Best score: %d" % best if best > 0 else ""

	# slow pulse on the title
	await get_tree().process_frame
	title_label.pivot_offset = title_label.size / 2.0
	var tween := create_tween().set_loops()
	tween.tween_property(title_label, "scale", Vector2(1.04, 1.04), 1.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(title_label, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)


func start() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
