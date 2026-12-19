extends CanvasLayer

@onready var label: Label = $Label
@onready var player = get_tree().get_first_node_in_group("player")
@onready var spawner = $"../Spawner"


func _process(_delta: float) -> void:
	label.text = "Health: %d   Wave: %d" % [player.health, spawner.wave]
