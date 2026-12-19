extends CanvasLayer

var upgrades := [
	{"name": "Faster fire", "stat": "fire_delay", "change": -0.03},
	{"name": "More damage", "stat": "bullet_damage", "change": 1},
	{"name": "Faster move", "stat": "speed", "change": 1.0},
	{"name": "More health", "stat": "health", "change": 2},
	{"name": "Quicker dash", "stat": "dash_cooldown", "change": -0.15},
]

@onready var box: HBoxContainer = $CenterContainer/HBoxContainer
@onready var spawner = $"../Spawner"
@onready var player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	visible = false
	spawner.wave_cleared.connect(show_choices)


func show_choices() -> void:
	for child in box.get_children():
		child.queue_free()

	var choices := upgrades.duplicate()
	choices.shuffle()
	for upgrade in choices.slice(0, 3):
		var button := Button.new()
		button.text = upgrade.name
		button.custom_minimum_size = Vector2(220, 100)
		button.pressed.connect(pick.bind(upgrade))
		box.add_child(button)

	visible = true
	get_tree().paused = true


func pick(upgrade: Dictionary) -> void:
	player.set(upgrade.stat, player.get(upgrade.stat) + upgrade.change)
	visible = false
	get_tree().paused = false
	spawner.next_wave()
