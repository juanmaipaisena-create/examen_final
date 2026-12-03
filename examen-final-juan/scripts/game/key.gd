extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	animated_sprite.play("Idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return

	var game = get_tree().current_scene

	if game.collect_key():
		print("¡Llave recogida!")
		queue_free()
	else:
		print("Todavía no tenés suficientes monedas.")
