
extends Area2D

@export var pearl_scene: PackedScene
@export var fire_interval: float = 2.5
@export var projectile_speed: float = 180.0
@export var max_health: int = 2

var current_health: int = 0
var cooldown: float = 1.5
var destroyed: bool = false

var player: Node2D
var original_shot_offset: Vector2

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shot_point: Marker2D = $ShotPoint


func _ready() -> void:
	current_health = max_health

	animated_sprite.play("Seashell Idle")
	animated_sprite.animation_finished.connect(_on_animation_finished)

	# Buscar al jugador en cualquier nivel de la escena
	player = get_tree().current_scene.find_child("Player", true, false) as Node2D

	# Guardar la posición original de la boca de disparo
	original_shot_offset = shot_point.position

	if player == null:
		print("ERROR: No se encontró al jugador")


func _physics_process(delta: float) -> void:
	if destroyed:
		return

	if player == null or not is_instance_valid(player):
		return

	var player_x: float = player.global_position.x
	var seashell_x: float = global_position.x

	var facing_left: bool = player_x < seashell_x
	# La imagen original de la almeja mira hacia la izquierda
	animated_sprite.flip_h = not facing_left
	# Orientar el punto de disparo
	var offset_x: float = abs(original_shot_offset.x)

	if facing_left:
		shot_point.position.x = -offset_x
	else:
		shot_point.position.x = offset_x

	shot_point.position.y = original_shot_offset.y
	cooldown -= delta

	if cooldown <= 0.0:
		shoot_pearl()

func shoot_pearl() -> void:
	if pearl_scene == null:
		print("ERROR: Falta asignar Pearl.tscn")
		return

	if player == null or not is_instance_valid(player):
		return

	cooldown = fire_interval
	animated_sprite.play("Seashell Fire")

	# Calcular dirección exacta hacia el jugador
	var direction: Vector2 = player.global_position - shot_point.global_position
	direction = direction.normalized()

	# Crear la perla
	var pearl: Node = pearl_scene.instantiate()

	pearl.set("speed", projectile_speed)
	pearl.call("set_direction", direction)

	get_tree().current_scene.add_child(pearl)

	var pearl_area: Area2D = pearl as Area2D
	pearl_area.global_position = shot_point.global_position

func take_damage(amount: int = 1) -> void:
	if destroyed:
		return

	current_health -= amount

	if current_health > 0:
		animated_sprite.play("Seashell Hit")
		print("Almeja golpeada. Vida restante: ", current_health)
	else:
		destroy_enemy()

func destroy_enemy() -> void:
	destroyed = true
	animated_sprite.play("Seashell Destroyed")
	print("¡Almeja derrotada!")

func _on_animation_finished() -> void:
	if destroyed:
		queue_free()
		return

	if animated_sprite.animation == "Seashell Fire" or animated_sprite.animation == "Seashell Hit":
		animated_sprite.play("Seashell Idle")
