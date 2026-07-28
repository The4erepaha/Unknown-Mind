extends TextureButton

@onready var icon = $Icon_boost
@onready var name_boost = $Name_boost
@onready var description = $Description_boost
@onready var player = get_tree().get_first_node_in_group("player")
var card_data: CardData

func _ready() -> void:
	pressed.connect(_on_pressed)

func set_card(data: CardData):
	card_data = data
	icon.texture = data.icon 
	name_boost.text = data.card_name
	description.text = data.description 

func _on_pressed():
	match card_data.stat_type:
		"damage":
			player.damage += card_data.value
		"speed":
			player.speed += card_data.value
		"hp": 
			player.max_hp += card_data.value
			player.hp = player.max_hp
	get_tree().paused = false
	for child in get_parent().get_children():
		child.queue_free()
	get_parent().get_parent().visible = false
