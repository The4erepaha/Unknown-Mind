extends Node2D


@onready var player = $Player

func _ready() -> void:
	player.hud_resources.connect(_update_hud)
	player.player_died.connect(show_dead_screen)
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Dead_screen.visible = false


func _physics_process(_delta: float) -> void:
	pass



func _update_hud():
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Power/Label.text = str(int(player.ability_timer))
	$HUD/Power2/Label.text = str(int(player.super_AT))
	

func show_dead_screen():
	$HUD/Dead_screen.visible = true
