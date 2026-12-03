extends Node2D

@export var outbound_seconds: float = 120.0
@export var return_seconds: float = 60.0

@onready var player: CharacterBody2D = $Player
@onready var gold_label: Label = $HUD/CoinLabel
@onready var timer_label: Label = $HUD/TimerLabel
@onready var message_label: Label = $HUD/MessageLabel

var gold: int = 0
var has_key: bool = false
var phase: String = "outbound"
var time_left: float = 0.0

func _ready() -> void:
	add_to_group("game_manager")
	time_left = outbound_seconds
	update_hud()

func _process(delta: float) -> void:
	if phase == "victory" or phase == "defeat":
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		end_game(false)
	update_hud()

func add_gold(amount: int) -> void:
	gold += amount
	update_hud()

func collect_key() -> void:
	if has_key:
		return
	has_key = true
	message_label.text = "Lave obtenida, abrí el cofre"

func try_open_treasure() -> bool:
	if phase != "outbound":
		return false

	if not has_key:
		message_label.text = "Necesitas la llave"
		return false
	phase = "return"
	time_left = return_seconds
	#player.set("armed", true)
	player.equip_sword()
	message_label.text = "Encontraste la espada, derrota a los enemigos y vuelve al inicio"
	return true

func complete_return() -> void:
	if phase == "return":
		end_game(true)

func end_game(won: bool) -> void:
	if won:
		phase = "victory"
		message_label.text = "¡VICTORIA! ¡Tesoro recuperado!"
	else:
		phase = "defeat"
		message_label.text = "¡TIEMPO AGOTADO! ¡DERROTA!"
	player.set_physics_process(false)
	update_hud()

func update_hud() -> void:
	gold_label.text = "Oro: " + str(gold)
	timer_label.text = "Tiempo: " + str(int(ceil(time_left)))
