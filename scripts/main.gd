extends Node2D


@onready var player = $Player
# PackedScene специальный тип который создает копию сцены как шаблон
@export var enemy_scene: PackedScene  # @export дает возможность перетащить нужную сцену в инспектор
@export var card_scene: PackedScene 
@export var spawn_interval = 5.0   # интервал спавна врага
var spawn_timer = 0.0   # таймер спавна врага
@export var max_enemies = 30    # максимальное кол-во 
# бонусы для врагов
@export var bonus_damage = 0
@export var bonus_hp_enemy = 0
#значения арены
@onready var wall_tilemap = $wall
var tile_size_x = 32
var tile_size_y = 32
var min_x
var min_y 
var max_x 
var max_y 

# world timer
var run_world_timer = 0.0

# метки для усложнения
@export var next_level_enemy = 300.0   #след. отметка после которой возрастает сложность
@export var next_level_interval = 300.0 # интервал между метками 


func _ready() -> void:
	player.hud_resources.connect(_update_hud)
	player.player_died.connect(show_dead_screen)
	player.player_lvl_up.connect(show_cards)
	$HUD/Info_hud/Hp_bar.value = player.hp
	$HUD/Info_hud/Xp_bar.value = player.xp_lvl
	$HUD/Dead_screen.visible = false
	$HUD/Pause_menu.visible = false
	$HUD/Bg_lvl.visible = false
	
	#вычисления значений арены
	var used_rect = wall_tilemap.get_used_rect()
	tile_size_x = tile_size_x * wall_tilemap.scale.x
	tile_size_y = tile_size_y * wall_tilemap.scale.y
	min_x = used_rect.position.x * tile_size_x
	min_y = used_rect.position.y * tile_size_y
	max_x = (used_rect.position.x + used_rect.size.x) * tile_size_x
	max_y = (used_rect.position.y + used_rect.size.y) * tile_size_y
	



func _physics_process(delta: float) -> void:
	spawn_manager(delta)
	_on_world_timer(delta)
	timer_increase_difficulty()

func timer_increase_difficulty():
	if run_world_timer >= next_level_enemy:
		next_level_enemy += next_level_interval
		#print("enemy lvl up!")
		_increase_difficulty() 


# функция усложнения врагов
func _increase_difficulty():
	max_enemies += 10  # +10 к макс. кол-ву врагов
	bonus_damage += 5



# функция мирового таймера
func _on_world_timer(delta):
	run_world_timer += delta
	var minutes = floori(run_world_timer / 60.0)
	var seconds = int(run_world_timer) % 60
	var world_timer_text = "%02d:%02d" % [minutes, seconds]
	$HUD/Info_hud/World_timer.text = world_timer_text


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
	#print("Player pos: ", player.position, " | Arena: X(", min_x, "-", max_x, ") Y(", min_y, "-", max_y, ")")
	var viewport_size = get_viewport().get_visible_rect().size
	var min_spawn_distance = viewport_size.length() / 2.0
	for i in range(10):   # цикл который повторяется 10 раз (изет свободное место 10 раз)
		var spawn_position = Vector2()
		spawn_position.x = randf_range(min_x, max_x)
		spawn_position.y = randf_range(min_y, max_y)
		var distance = spawn_position.distance_to(player.position)
		
		if distance > min_spawn_distance && is_pos_free(spawn_position):
			print(distance, spawn_position)
			var new_enemy = enemy_scene.instantiate()
			new_enemy.enemy_damage += bonus_damage
			new_enemy.hp_enemy += bonus_hp_enemy
			new_enemy.position = spawn_position
			add_child(new_enemy)
			return


# таймер спавна врага + вызывает функцию процесса спавна врага
func spawn_manager(delta):
	spawn_timer += delta
	if spawn_timer >= spawn_interval && get_tree().get_nodes_in_group("enemies").size() < max_enemies:
		spawn_timer = 0
		spawn_enemy()

func _update_hud():
	$HUD/Info_hud/Hp_bar.max_value = player.max_hp
	$HUD/Info_hud/Hp_bar.value = player.hp
	$HUD/Info_hud/Xp_bar.value = player.xp_lvl
	$HUD/Info_hud/Power/Label.text = str(int(player.ability_timer))
	$HUD/Info_hud/Power2/Label.text = str(int(player.super_AT))
	Info_text_player()

func show_dead_screen():
	$HUD/Dead_screen.visible = true

func show_cards():
	var bg = $HUD/Bg_lvl
	bg.visible = true
	var random_cards = player.get_random_card()
	for card_data in random_cards:
		var card_instance = card_scene.instantiate()
		$HUD/Bg_lvl/Lvl_up.add_child(card_instance)
		card_instance.set_card(card_data)

func Info_text_player():
	$HUD/Bg_lvl/Damage_info.text = "Damage:" + str(int(player.damage))
	$HUD/Bg_lvl/HpMax_info.text = "Max hp:" + str(int(player.max_hp))
	$HUD/Bg_lvl/Speed_info.text = "Speed:" + str(int(player.speed))
	$HUD/Bg_lvl/Lvl_info.text = "Lvl:" + str(int(player.lvl_player))
