extends Node2D


@onready var player = $Player
# PackedScene специальный тип который создает копию сцены как шаблон
@export var enemy_scene: PackedScene  # @export дает возможность перетащить нужную сцену в инспектор

@export var spawn_interval = 5.0   # интервал спавна врага
var spawn_timer = 0.0   # таймер спавна врага
@export var max_enemies = 30    # максимальное кол-во 


func _ready() -> void:
	player.hud_resources.connect(_update_hud)
	player.player_died.connect(show_dead_screen)
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Dead_screen.visible = false



func _physics_process(delta: float) -> void:
	spawn_manager(delta)

# функция спавна врагов за пределами видимости игрока
func spawn_enemy():
	var spawn_distance = 900.0
	var random_angle = randf_range(0, TAU)   # TAU - встроенная константа годота равная 2-пи (полный круг в радианах)
	var spawn_offset = Vector2(cos(random_angle), sin(random_angle)) * spawn_distance
	var spawn_position = player.position + spawn_offset
	var new_enemy = enemy_scene.instantiate()
	new_enemy.position = spawn_position
	add_child(new_enemy)


# таймер спавна врага + вызывает функцию процесса спавна врага
func spawn_manager(delta):
	spawn_timer += delta
	if spawn_timer >= spawn_interval && get_tree().get_nodes_in_group("enemies").size() < max_enemies:
		spawn_timer = 0
		spawn_enemy()

func _update_hud():
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Power/Label.text = str(int(player.ability_timer))
	$HUD/Power2/Label.text = str(int(player.super_AT))
	

func show_dead_screen():
	$HUD/Dead_screen.visible = true
