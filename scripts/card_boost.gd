extends TextureButton

@onready var icon = $Icon_boost
@onready var name_boost = $Name_boost
@onready var description = $Discription_boost

var card_data: CardData

func set_card(data: CardData):
	card_data = data
	icon.texture = data.icon 
	name_boost.text = data.card_name
	description.text = data.description 
