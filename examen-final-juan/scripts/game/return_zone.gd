extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	var game = get_tree().current_scene
	if game.phase == "return":
		game.complete_return()
