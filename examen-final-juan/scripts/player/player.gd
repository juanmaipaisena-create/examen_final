extends CharacterBody2D

# Movimiento
@export var speed: float = 200.0
@export var jump_velocity: float = -360.0

# Gravedad
var gravity: float = 800.0
#estado armado del player
var armed: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var armed_sprite: AnimatedSprite2D = $ArmedSprite

func _ready() -> void:
	# Al comenzar, mostrar solamente el personaje normal
	sprite.visible = true
	armed_sprite.visible = false


func _physics_process(delta: float) -> void:
	# Aplicar gravedad
	if not is_on_floor():
		velocity.y += gravity * delta

	# Obtener dirección horizontal
	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed

	# Salto
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# Orientar ambos personajes
	if direction != 0:
		sprite.flip_h = direction < 0
		armed_sprite.flip_h = direction < 0

	# Actualizar animación
	update_animation()
	# Aplicar movimiento
	move_and_slide()


func update_animation() -> void:
	# Elegir qué sprite está activo
	var current_sprite: AnimatedSprite2D

	if armed:
		current_sprite = armed_sprite
	else:
		current_sprite = sprite

	# Animaciones en el aire
	if not is_on_floor():
		if velocity.y < 0:
			current_sprite.play("Jump")
		else:
			current_sprite.play("Fall")

	# Animación caminando
	elif abs(velocity.x) > 0:
		current_sprite.play("Run")

	# Animación quieto
	else:
		current_sprite.play("Idle")

#func equip_sword() -> void:
	## Activar estado armado
	#armed = true
#
	## Cambiar el personaje visible
	#sprite.visible = false
	#armed_sprite.visible = true
#
	## Actualizar la animación
	#update_animation()


func equip_sword() -> void:
	print("Equipando espada...")

	armed = true

	armed_sprite.visible = true
	armed_sprite.play("Idle")

	sprite.visible = false

	print("Sprite normal visible: ", sprite.visible)
	print("Sprite armado visible: ", armed_sprite.visible)
	print("Posición armado: ", armed_sprite.position)
	print("Posición normal: ", sprite.position)
