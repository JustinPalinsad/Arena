extends Node

# Autoload: plays background music in every scene, puts sound effects on
# their own bus, and shows Music / SFX mute buttons (title screen and menus).

const SETTINGS_PATH := "user://settings.cfg"
const MUSIC_FILES := [
	"res://assets/audio/ES_UFO - Akibakid.mp3"
]

var music_player := AudioStreamPlayer.new()
var panel := CanvasLayer.new()
var music_button := Button.new()
var sfx_button := Button.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	make_bus("Music")
	make_bus("SFX")
	load_settings()
	setup_music()
	setup_buttons()
	# every other AudioStreamPlayer that appears goes on the SFX bus
	get_tree().node_added.connect(_on_node_added)


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	var on_title := scene != null and scene.scene_file_path.ends_with("title.tscn")
	panel.visible = get_tree().paused or on_title


func make_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func setup_music() -> void:
	music_player.bus = "Music"
	music_player.volume_db = -8.0
	add_child(music_player)
	for path in MUSIC_FILES:
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path)
			stream.set("loop", true)
			music_player.stream = stream
			music_player.play()
			break


func setup_buttons() -> void:
	panel.layer = 100
	add_child(panel)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	for button in [music_button, sfx_button]:
		button.focus_mode = Control.FOCUS_NONE
		box.add_child(button)
	music_button.pressed.connect(toggle.bind("Music"))
	sfx_button.pressed.connect(toggle.bind("SFX"))
	refresh()
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	box.grow_horizontal = Control.GROW_DIRECTION_BEGIN


func _on_node_added(node: Node) -> void:
	if node is AudioStreamPlayer and node != music_player:
		node.bus = "SFX"


func toggle(bus_name: String) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(index, not AudioServer.is_bus_mute(index))
	save_settings()
	refresh()


func refresh() -> void:
	music_button.text = "Music: " + ("OFF" if AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) else "ON")
	sfx_button.text = "SFX: " + ("OFF" if AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) else "ON")


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), config.get_value("audio", "music_muted", false))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), config.get_value("audio", "sfx_muted", false))


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_muted", AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	config.set_value("audio", "sfx_muted", AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	config.save(SETTINGS_PATH)
