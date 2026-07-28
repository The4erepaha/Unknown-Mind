extends CharacterBody2D

# emit_signal для отображения перменных

signal hud_resources()     # сигнал для обновления и показа состояния для hud
signal player_died()
signal player_lvl_up() #level up player signal for cards

@export var speed = 300   # скорость игрока
@export var hp = 100      # здоровье игрока
@export var damage = 10   # урон игрока
@export var abilityQ_damage = 20   #урон от способности Q
@export var xp_lvl = 0   #опыт для уровня игрока
@export var lvl_player = 0  # уровень игрока
@export var max_hp = 100

# множители хараеткиристик
var speed_multiplier = 1.0  # множитель скорости
var damage_multiplier = 1.0 # множитель урона


# таймеры для системы атаки
@export var atack_cooldown = 1.0    #колдаун атаки
var atack_timer = 0.0             #таймер для атаки
var atack_duration = 0.5   # таймер задержки атаки
var atack_visible = 0.0    #тайеме появления

# таймеры для системы способностей
var ability_cooldown = 5.0    # cooldown способностей (5 секунд)
var super_AC = 5.0   #AC - ability cooldown
var ability_timer = 0.0      # таймер способности 
var super_AT  = 0.0 # AT - ability timer

#таймеры для атаки врага
var enemy_DT = 0.0  #DT- damage_timer
var enemy_DI = 1.0  #DI - damage_interval

#тайемры для атаки способностей
var ability_QT = 0.0  # QT- ability Q timer
var ability_QD = 1.0 # QD - ability Q duration задержка видимости атаки

var ability_ET = 0.0  # ET - ability E timer
var ability_ED = 3.0  # ED - ability Duration задержка видимости атаки


var is_dead = false   # состояние которое стопит все при смерти
var is_buffed = false  # состояние баффа


@onready var hit_box = $Aim/Atack_sword/HitBox_sword
@onready var hurt_box = $Hurt_Box
@onready var ability_Q = $Aim/Abilitiy_Q/Hit_ability

#массив карточек из Resources 
@export var card_pool: Array[CardData] = []
@export var card_scene: PackedScene

func _ready() -> void:
	$Aim/Atack_sword.visible = false
	hit_box.hit_enemy.connect(player_damage)
	$Aim/Abilitiy_Q.visible = false


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	get_input_move()   # передвижение игрока
	aim()              #функция аима меча игрока с помощью мышки
	atack_system(delta)  # функция для авто атаки
	contact_enemy_damage(delta)
	ability(delta) #функция способностей Q/E
	lvl_up_player()

# передвижение игрока
func get_input_move():
	#Input.get_axis(отрицательное, положительное), в зависимости что нажать вернет -1 или 1, или если ничего то 0
	var direction_x = Input.get_axis("move_left", "move_right")
	var direction_y = Input.get_axis("move_up", "move_down")
	if direction_x == -1:
		$Player_skin.flip_h = true
		$Sword.flip_h = true
	elif direction_x == 1:
		$Player_skin.flip_h = false
		$Sword.flip_h = false
	velocity.x = direction_x * speed * speed_multiplier
	velocity.y = direction_y * speed * speed_multiplier
	
	move_and_slide()

#функция аима меча игрока с помощью мышки
func aim():
	#look_at - параметр что показывает объекту на что смотреть
	# в моем случае на мышку через get_global_mouse_position()
	$Aim.look_at(get_global_mouse_position())

#функция хила игрока
func health_player():
	pass

#функция дамага игрока
func damage_health_player(enemy_damage):
	hp -= enemy_damage
	if hp <= 0:
		hp = 0
		dead_player()
	#print("damage", enemy_damage)
	emit_signal("hud_resources")

# функция смерти
func dead_player():
	#print("GG!")
	emit_signal("player_died")
	is_dead = true

# функция для авто атаки
func atack_system(delta):
	atack_timer += delta
	if atack_timer >= atack_cooldown:
		$Aim/Atack_sword.visible = true
		atack_timer = 0
		hit_box.monitoring = true   # свойство Area2d, bool, когда false зона не отслеживает столкновения
	if $Aim/Atack_sword.visible == true:
		atack_visible += delta
		if atack_visible >= atack_duration:
			$Aim/Atack_sword.visible = false
			hit_box.monitoring = false
			atack_visible = 0

#функция способностей Q/E
func ability(delta):
	ability_timer += delta
	super_AT += delta 
	if ability_timer >= ability_cooldown:
		ability_timer = ability_cooldown
	if super_AT >= super_AC:
		super_AT = super_AC
	if ability_timer >= ability_cooldown && Input.is_action_pressed("ability_1"):
		ability_timer = 0
		$Aim/Abilitiy_Q.visible = true
		use_ability_Q()
		#print("исп. способность 1")
	if $Aim/Abilitiy_Q.visible == true:
		ability_QT += delta
		if ability_QT >= ability_QD:
			$Aim/Abilitiy_Q.visible = false
			ability_QT = 0
	if super_AT >= super_AC && Input.is_action_pressed("ability_2"):
		super_AT = 0
		damage_multiplier = 1.5    # бафф скорости 
		speed_multiplier = 1.5     # бафф урона
		is_buffed = true
		#print("исп. способность 2")
	if is_buffed == true:
		ability_ET += delta
		if ability_ET >= ability_ED:
			ability_ET = 0
			damage_multiplier = 1.0
			speed_multiplier = 1.0
			is_buffed = false
	emit_signal("hud_resources")


#функция атаки способностей
func use_ability_Q():
	for body in ability_Q.get_overlapping_bodies():
		body.take_damage(abilityQ_damage)




#функция поподания по врагу
func player_damage(enemy_hit):
	var buff_damage = damage * damage_multiplier
	enemy_hit.take_damage(buff_damage)    


#функция для получения урона от прикосновении врага
func contact_enemy_damage(delta):
	enemy_DT += delta
	if enemy_DT >= enemy_DI:
		enemy_DT = 0
		# цикл for. get_overlapping_bodies() -
		# вызов свтроенного метода узла Area2D
		# означает - найди все тела которые касаются зоны hurt_box
		# и сделай следующее (нанесение урона - enemy_damage)
		for body in hurt_box.get_overlapping_bodies():  
			damage_health_player(body.enemy_damage)


func lvl_up_player():
	if xp_lvl >= 100:
		lvl_player += 1
		xp_lvl = 0
		hp = max_hp
		get_tree().paused = true
		print("lvl up player!")
		emit_signal("player_lvl_up")


func get_random_card():
	var shuffled = card_pool.duplicate()
	shuffled.shuffle()
	return shuffled.slice(0,3)
