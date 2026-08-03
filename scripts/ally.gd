extends CharacterBody2D

@export var speed_ally = 400
@export var life_time = 20.0  # сколько живет призываемый союзник
var timer_life = 0.0   #таймер его жизни

@export var ally_damage = 5
var damage_timer = 0.0
var damage_interval = 2.0
@onready var ally_hitbox = $HurtAlly

@onready var player = get_tree().get_first_node_in_group("player")

#переменные отвечающие за показ стрелки (маркера)
@export var arrow_scene: PackedScene
var arrow_marker
var arrow_distance = 200.0
var show_distance = 400.0 

func _ready() -> void:
	arrow_system()


func _physics_process(delta: float) -> void:
	life_ally(delta)
	move_target()
	ally_damage_system(delta)
	update_arrow()

#функция жизни союзника (таймер его жизни)
func life_ally(delta):
	timer_life += delta
	if timer_life >= life_time:
		queue_free()
		arrow_marker.queue_free()

# функция поиска ближайшего врага
func find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null  # ближайший враг
	var nearest_distance = INF   # константа бесконечность 
	
	for enemy in enemies:
		var distance = position.distance_to(enemy.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest

#функция где союзник идет к врагу
func move_target():
	var target = find_nearest_enemy()
	#print("Target", target)
	if target: 
		var direction = (target.position - position).normalized()
		velocity = direction * speed_ally
		if direction.x <= 0:
			$Sprite2D.flip_h = true
		else: $Sprite2D.flip_h = false
	else:
		velocity = Vector2.ZERO
	move_and_slide()

# функция урона союзника
func ally_damage_system(delta):
	damage_timer += delta
	if damage_timer >= damage_interval:
		damage_timer = 0
		for body in ally_hitbox.get_overlapping_bodies():
			body.take_damage(ally_damage)
	

func arrow_system():
	arrow_marker = arrow_scene.instantiate()
	get_tree().get_first_node_in_group("player").add_child(arrow_marker)
	

func update_arrow():
	var distance = player.position.distance_to(position)
	if distance > show_distance:
		arrow_marker.visible = true
		arrow_marker.position = Vector2(arrow_distance, 0).rotated((position - player.position).angle())
		arrow_marker.look_at(position)
	else: 
		arrow_marker.visible = false
