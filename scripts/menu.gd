extends Control

@onready var bg1 = $Background
@onready var bg2 = $Background2
var size_scree = 1152.0


var scroll_speed = 50.0  #скорость прокрутки



func _process(delta: float) -> void:
	scroll_background(delta)



#функция скролла фона меню
func scroll_background(delta):
	bg1.position.x -= scroll_speed * delta
	bg2.position.x -= scroll_speed * delta
	if bg1.position.x <= -size_scree:
		bg1.position.x = bg2.position.x + size_scree
	if bg2.position.x <= -size_scree:
		bg2.position.x = bg1.position.x + size_scree

#функция кнопки старта
func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")



#функция кнопки выхода
func _on_exit_button_pressed() -> void:
	get_tree().quit()
