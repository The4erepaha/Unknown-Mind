extends CharacterBody2D


@export var hp_enemy = 10
@export var speed_enemy = 300
@export var enemy_damage = 5

@onready var player = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	pass

func _physics_process(_delta: float) -> void:
	move_to_player()

#функция получения урона от игрока
func take_damage(amount):
	hp_enemy -= amount
	#print("-hp enemy")
	if hp_enemy <= 0:
		hp_enemy = 0
		enemy_die()

#функция смерти врага
func enemy_die():
	player.xp_lvl += 10
	queue_free()


func move_to_player():
	var direction = (player.position - position).normalized()
	velocity = direction * speed_enemy
	if direction.x <= 0:     # поворот спрайта врага к игроку  (0 т.к изменение не доходит до 1)
		$Sprite2D.flip_h = true
	else: $Sprite2D.flip_h = false
	
	move_and_slide()
