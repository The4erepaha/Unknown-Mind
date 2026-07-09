extends Area2D

signal hit_enemy(enemy_hit)


func _on_body_entered(enemy_hit: Node2D) -> void:
	print("попал")
	emit_signal("hit_enemy", enemy_hit)
