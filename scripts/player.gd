extends CharacterBody2D

# emit_signal для отображения перменных

signal hud_resources()

@export var speed = 300
@export var hp = 100
@export var damage = 10

# таймеры для системы атаки
@export var atack_cooldown = 1.0    #колдаун атаки
var atack_timer = 0.0             #таймер для атаки
var atack_duration = 0.5   # таймер задержки атаки
var atack_visible = 0.0    #тайеме появления

# таймеры для системы способностей
var ability_cooldown = 5.0
var super_AC = 5.0   #AC - ability cooldown
var ability_timer = 0.0
var super_AT  = 0.0 # AT - ability timer

func _ready() -> void:
	$Aim/Atack_sword.visible = false


func _physics_process(delta: float) -> void:
	get_input_move()
	move_and_slide()
	aim()
	atack_system(delta)
	ability(delta)

# передвижение игрока
func get_input_move():
	#Input.get_axis(отрицательное, положительное), в зависимости что нажать вернет -1 или 1, или если ничего то 0
	var direction_x = Input.get_axis("move_left", "move_right")
	var direction_y = Input.get_axis("move_up", "move_down")
	
	velocity.x = direction_x * speed
	velocity.y = direction_y * speed

#функция аима меча игрока с помощью мышки
func aim():
	#look_at - параметр что показывает объекту на что смотреть
	# в моем случае на мышку через get_global_mouse_position()
	$Aim.look_at(get_global_mouse_position())

#функция хила игрока
func health_player():
	pass

#функция дамага игрока
func damage_health_player():
	hp -= 1
	if hp <= 0:
		hp = 0
	emit_signal("hud_resources")

# функция для авто атаки
func atack_system(delta):
	atack_timer += delta
	if atack_timer >= atack_cooldown:
		$Aim/Atack_sword.visible = true
		atack_timer = 0
	if $Aim/Atack_sword.visible == true:
		atack_visible += delta
		if atack_visible >= atack_duration:
			$Aim/Atack_sword.visible = false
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
		print("исп. способность 1")
	if super_AT >= super_AC && Input.is_action_pressed("ability_2"):
		super_AT = 0
		print("исп. способность 2")
	emit_signal("hud_resources")
