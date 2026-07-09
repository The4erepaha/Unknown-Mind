extends CharacterBody2D


@export var hp_enemy = 20
@export var speed_enemy = 300
@export var enemy_damage = 5

#функция получения урона от игрока
func take_damage(amount):
	hp_enemy -= amount
	print("-hp enemy")
	if hp_enemy <= 0:
		hp_enemy = 0
		enemy_die()

#функция смерти врага
func enemy_die():
	queue_free()
