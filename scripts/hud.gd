extends CanvasLayer

@onready var label: Label = $Label
@onready var player = get_tree().get_first_node_in_group("player")
@onready var spawner = $"../Spawner"


func _ready() -> void:
	label.theme_type_variation = &"HudLabel"
	label.position = Vector2(20, 12)


func _process(_delta: float) -> void:
	label.text = "Health: %d/%d   Wave: %d   Score: %d" % [player.health, player.max_health, spawner.wave, player.score]
