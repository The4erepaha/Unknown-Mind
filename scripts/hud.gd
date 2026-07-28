extends CanvasLayer


@onready var card_container = $Bg_lvl/Lvl_up
var card_case = preload("res://scenes/card_boost.tscn")

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	if Input.is_action_pressed("escape_pause"):
		get_tree().paused = true
		$Pause_menu.visible = true


func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()



func _on_resume_button_pressed() -> void:
	get_tree().paused = false
	$Pause_menu.visible = false


func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
