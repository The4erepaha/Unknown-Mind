extends CharacterBody2D


@export var speed = 300


func _physics_process(delta: float) -> void:
	get_input_move()
	move_and_slide()
	aim()

func get_input_move():
	#Input.get_axis(отрицательное, положительное), в зависимости что нажать вернет -1 или 1, или если ничего то 0
	var direction_x = Input.get_axis("move_left", "move_right")
	var direction_y = Input.get_axis("move_up", "move_down")
	
	velocity.x = direction_x * speed
	velocity.y = direction_y * speed

func aim():
	#look_at - параметр что показывает объекту на что смотреть
	# в моем случае на мышку через get_global_mouse_position()
	
	$Aim.look_at(get_global_mouse_position())
	
