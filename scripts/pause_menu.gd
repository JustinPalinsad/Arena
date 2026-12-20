extends CanvasLayer

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var title_button: Button = $CenterContainer/VBoxContainer/TitleButton


func _ready() -> void:
	visible = false
	resume_button.text = "Resume"
	title_button.text = "Back to Title"
	resume_button.pressed.connect(resume)
	title_button.pressed.connect(to_title)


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
