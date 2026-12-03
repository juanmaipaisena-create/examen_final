
extends Area2D

@export var open_texture: Texture2D

@onready var chest_sprite: Sprite2D = $Sprite2D

var opened: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" or opened:
		return

	var game = get_tree().current_scene

	if game.try_open_treasure():
		opened = true
		if open_texture != null:
			chest_sprite.texture = open_texture
