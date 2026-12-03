
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)
signal died

# Movimiento
@export var speed: float = 200.0
@export var jump_velocity: float = -360.0

# Vida
@export var max_health: int = 3
@export var invulnerability_duration: float = 1.0

var current_health: int = 0
var invulnerable: bool = false
var invulnerability_timer: float = 0.0
var taking_hit: bool = false

# Gravedad
var gravity: float = 800.0

# Estado armado
var armed: bool = false
var attacking: bool = false
var attack_index: int = 1

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var armed_sprite: AnimatedSprite2D = $ArmedSprite
@onready var attack_area: Area2D = $AttackArea

@export var sword_range: float = 65.0


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)

	sprite.visible = true
	armed_sprite.visible = false
	attack_area.monitoring = false

	# Detectar cuándo termina la animación Hit
	sprite.animation_finished.connect(_on_sprite_animation_finished)
	armed_sprite.animation_finished.connect(_on_sprite_animation_finished)
	#take_damage() #test de sprite

func _physics_process(delta: float) -> void:
	# Controlar invulnerabilidad
	if invulnerable:
		invulnerability_timer -= delta

		if invulnerability_timer <= 0.0:
			invulnerable = false
			sprite.modulate = Color.WHITE
			armed_sprite.modulate = Color.WHITE

	# Aplicar gravedad
	if not is_on_floor():
		velocity.y += gravity * delta

	# Movimiento horizontal
	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed

	# Salto
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# Orientar ambos personajes
	if direction != 0:
		sprite.flip_h = direction < 0
		armed_sprite.flip_h = direction < 0

	# No interrumpir Hit ni Attack
	if not taking_hit and not attacking:
		update_animation()
	# Atacar con E, solamente si tiene la espada
	if Input.is_action_just_pressed("attack") and armed and not taking_hit and not attacking:
		print("SE PRESIONÓ E")
		attack()
	move_and_slide()

func update_animation() -> void:
	var current_sprite: AnimatedSprite2D

	if armed:
		current_sprite = armed_sprite
	else:
		current_sprite = sprite

	if not is_on_floor():
		if velocity.y < 0:
			current_sprite.play("Jump")
		else:
			current_sprite.play("Fall")
	elif abs(velocity.x) > 0:
		current_sprite.play("Run")
	else:
		current_sprite.play("Idle")

func take_damage(amount: int = 1) -> void:
	if invulnerable or current_health <= 0:
		return

	current_health = max(0, current_health - amount)

	print("¡El jugador recibió daño! Vida: ", current_health)

	health_changed.emit(current_health, max_health)

	# Activar invulnerabilidad
	invulnerable = true
	invulnerability_timer = invulnerability_duration

	sprite.modulate = Color(1, 1, 1, 0.45)
	armed_sprite.modulate = Color(1, 1, 1, 0.45)

	# Reproducir Hit en el sprite que esté activo
	taking_hit = true

	var current_sprite: AnimatedSprite2D
	if armed:
		current_sprite = armed_sprite
	else:
		current_sprite = sprite
	
	attacking = false
	current_sprite.play("Hit")

	# Avisar que perdió si no tiene más vida
	if current_health <= 0:
		died.emit()

func _on_sprite_animation_finished() -> void:
	var finished_sprite: AnimatedSprite2D = sprite

	if armed:
		finished_sprite = armed_sprite

	if finished_sprite.animation == "Hit":
		taking_hit = false
		finished_sprite.play("Idle")
		return

	if finished_sprite.animation in ["Attack1", "Attack2", "Attack3"]:
		attacking = false
		finished_sprite.play("Idle")
		print("Ataque terminado. Próximo ataque: ", attack_index)
		return

func equip_sword() -> void:
	armed = true
	armed_sprite.visible = true
	armed_sprite.modulate = Color.WHITE
	armed_sprite.play("Idle")
	sprite.visible = false
	
func attack() -> void:
	if not armed or taking_hit or attacking:
		return
	attacking = true
	var animation_name: String = "Attack" + str(attack_index)
	print("Índice antes del ataque: ", attack_index)
	print("Reproduciendo: ", animation_name)

	armed_sprite.play(animation_name)
	hit_with_sword()
	attack_index += 1
	if attack_index > 3:
		attack_index = 1
	print("Próximo índice: ", attack_index)

func hit_with_sword() -> void:
	await get_tree().create_timer(0.12).timeout

	if not armed or taking_hit:
		return

	var direction := 1.0

	if armed_sprite.flip_h:
		direction = -1.0

	# Usar la posición visual del personaje armado
	var attack_position := armed_sprite.global_position
	attack_position.x += direction * 30.0

	print("Posición del golpe: ", attack_position)

	var enemies := get_tree().get_nodes_in_group("enemies")

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		if enemy is Node2D:
			var distance := attack_position.distance_to(enemy.global_position)

			print("Distancia a ", enemy.name, ": ", distance)

			if distance <= sword_range:
				if enemy.has_method("take_damage"):
					enemy.take_damage(1)
					print("¡Golpeaste a la almeja!")
