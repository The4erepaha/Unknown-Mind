extends Node2D


@onready var player = $Player
# PackedScene специальный тип который создает копию сцены как шаблон
@export var enemy_scene: PackedScene  # @export дает возможность перетащить нужную сцену в инспектор

@export var spawn_interval = 5.0   # интервал спавна врага
var spawn_timer = 0.0   # таймер спавна врага
@export var max_enemies = 30    # максимальное кол-во 

#значения арены
@onready var wall_tilemap = $wall
var tile_size = 32
var min_x
var min_y 
var max_x 
var max_y 



func _ready() -> void:
	player.hud_resources.connect(_update_hud)
	player.player_died.connect(show_dead_screen)
	$HUD/Hp_bar.text = "HP:" + str(player.hp)
	$HUD/Dead_screen.visible = false
	
	#вычисления значений арены
	var used_rect = wall_tilemap.get_used_rect()
	min_x = used_rect.position.x * tile_size
	min_y = used_rect.position.y * tile_size
	max_x = (used_rect.position.x + used_rect.size.x) * tile_size
	max_y = (used_rect.position.y + used_rect.size.y) * tile_size
	print("min X=",min_x, "max X=",max_x, "min Y",min_y, "max Y=" ,max_y)


func _physics_process(delta: float) -> void:
	spawn_manager(delta)
# функция проверяющая свободна ли позиция или нет
func is_pos_free(pos):
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()
	var check_shape = CircleShape2D.new()
	check_shape.radius = 20.0
	query.shape = check_shape
	query.transform = Transform2D(0,pos)
	query.collision_mask = 1
	var result =  space_state.intersect_shape(query)
	return result.size() == 0 

# функция спавна врагов за пределами видимости игрока
func spawn_enemy():
	var spawn_distance = 900.0
	
	var random_angle = randf_range(0, TAU)   # TAU - встроенная константа годота равная 2-пи (полный круг в радианах)
	var spawn_offset = Vector2(cos(random_angle), sin(random_angle)) * spawn_distance
	var spawn_position = player.position + spawn_offset
	var new_enemy = enemy_scene.instantiate()
	spawn_position.x = clamp(spawn_position.x , min_x, max_x)  # задает радиус спавна (числа это коорды границы арены с отступом)
	spawn_position.y = clamp(spawn_position.y , min_y, max_y)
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
