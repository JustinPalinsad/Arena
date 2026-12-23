extends CanvasLayer

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var title_button: Button = $CenterContainer/VBoxContainer/TitleButton


func _ready() -> void:
	visible = false
	resume_button.text = "Resume"
	title_button.text = "Back to Title"
	resume_button.pressed.connect(resume)
	title_button.pressed.connect(to_title)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	move_child(dim, 0)

	var box: VBoxContainer = $CenterContainer/VBoxContainer
	box.add_theme_constant_override("separation", 20)
	var title := Label.new()
	title.text = "PAUSED"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.move_child(title, 0)
	resume_button.custom_minimum_size = Vector2(320, 70)
	title_button.custom_minimum_size = Vector2(320, 70)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			resume()
		elif not get_tree().paused:
			pause()


func pause() -> void:
	visible = true
	get_tree().paused = true


func resume() -> void:
	visible = false
	get_tree().paused = false


func to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title.tscn")
