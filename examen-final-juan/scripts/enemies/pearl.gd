extends Area2D

@export var speed: float = 180.0
@export var damage: int = 1
@export var lifetime: float = 5.0

var direction: Vector2 = Vector2.LEFT
var time_alive: float = 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	animated_sprite.play("Pearl Idle")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	time_alive += delta
	if time_alive >= lifetime:
		queue_free()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	# Orientar visualmente la perla
	$AnimatedSprite2D.flip_h = direction.x < 0

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
