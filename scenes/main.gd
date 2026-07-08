extends Node2D


@onready var player = $Player

func _ready() -> void:
	player.hud_resources.connect(_update_hud)
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	


func _physics_process(delta: float) -> void:
	pass



func _update_hud():
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Power/Label.text = str(int(player.ability_timer))
	$HUD/Power2/Label.text = str(int(player.super_AT))
