extends CanvasLayer

# stat + change: add "change" to the player's stat.
# limit: stop offering the upgrade once the stat reaches it.
# heal: heal the player by this much.
var upgrades := [
	{"name": "Faster fire", "desc": "Shoot more often", "stat": "fire_delay", "change": -0.03, "limit": 0.08},
	{"name": "More damage", "desc": "+1 bullet damage", "stat": "bullet_damage", "change": 1},
	{"name": "Faster move", "desc": "Run faster", "stat": "speed", "change": 1.0, "limit": 14.0},
	{"name": "Tougher", "desc": "+1 max health and heal 1", "stat": "max_health", "change": 1, "heal": 1},
	{"name": "Medkit", "desc": "Heal 3 health", "heal": 3},
	{"name": "Quicker dash", "desc": "Dash recharges faster", "stat": "dash_cooldown", "change": -0.15, "limit": 0.3},
	{"name": "Longer dash", "desc": "Dash lasts longer", "stat": "dash_time", "change": 0.03, "limit": 0.3},
	{"name": "Dash boost", "desc": "Dash goes faster", "stat": "dash_speed", "change": 4.0, "limit": 40.0},
	{"name": "Fast bullets", "desc": "Bullets fly faster", "stat": "bullet_speed", "change": 6.0, "limit": 60.0},
	{"name": "Long range", "desc": "Bullets last longer", "stat": "bullet_lifetime", "change": 0.5, "limit": 4.0},
	{"name": "Piercing", "desc": "Bullets go through +1 enemy", "stat": "pierce", "change": 1, "limit": 3},
	{"name": "Double shot", "desc": "+1 bullet per shot", "stat": "extra_shots", "change": 1, "limit": 3},
	{"name": "Critical hits", "desc": "+10% chance of double damage", "stat": "crit_chance", "change": 0.1, "limit": 0.5},
	{"name": "Lifesteal", "desc": "+5% chance to heal on a kill", "stat": "lifesteal", "change": 0.05, "limit": 0.3},
	{"name": "Grace period", "desc": "+0.3s safe after being hit", "stat": "invuln_time", "change": 0.3, "limit": 1.5},
	{"name": "Regeneration", "desc": "Slowly heal over time", "stat": "regen", "change": 0.05, "limit": 0.25},
	{"name": "Score boost", "desc": "+25% score", "stat": "score_mult", "change": 0.25, "limit": 2.0},
]

@onready var box: HBoxContainer = $CenterContainer/HBoxContainer
@onready var spawner = $"../Spawner"
@onready var player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	visible = false
	spawner.wave_cleared.connect(show_choices)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	move_child(dim, 0)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 30)
	$CenterContainer.add_child(column)
	var header := Label.new()
	header.text = "CHOOSE AN UPGRADE"
	header.theme_type_variation = &"HeaderLabel"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(header)
	box.reparent(column, false)
	box.add_theme_constant_override("separation", 20)


func make_card(upgrade: Dictionary) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(280, 170)

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)

	var title := Label.new()
	title.text = upgrade.name
	title.theme_type_variation = &"CardTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(title)

	var desc := Label.new()
	desc.text = upgrade.desc
	desc.theme_type_variation = &"CardDesc"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(desc)

	button.pressed.connect(pick.bind(upgrade))
	return button


func is_available(upgrade: Dictionary) -> bool:
	if upgrade.has("stat") and upgrade.has("limit"):
		var value = player.get(upgrade.stat)
		if upgrade.change < 0 and value <= upgrade.limit + 0.001:
			return false
		if upgrade.change > 0 and value >= upgrade.limit - 0.001:
			return false
	if upgrade.has("heal") and not upgrade.has("stat"):
		return player.health < player.max_health
	return true


func show_choices() -> void:
	for child in box.get_children():
		child.queue_free()

	var choices := upgrades.filter(is_available)
	choices.shuffle()
	for upgrade in choices.slice(0, 3):
		box.add_child(make_card(upgrade))

	visible = true
	get_tree().paused = true


func pick(upgrade: Dictionary) -> void:
	if upgrade.has("stat"):
		player.set(upgrade.stat, player.get(upgrade.stat) + upgrade.change)
	if upgrade.has("heal"):
		player.heal(upgrade.heal)
	visible = false
	get_tree().paused = false
	spawner.next_wave()
