
extends Node2D

@export var outbound_seconds: float = 120.0
@export var return_seconds: float = 60.0
@export var required_gold: int = 10

@onready var player: CharacterBody2D = $Player
@onready var gold_label: Label = $HUD/CoinLabel
@onready var timer_label: Label = $HUD/TimerLabel
@onready var message_label: Label = $HUD/MessageLabel
@onready var health_label: Label = $HUD/HealthLabel
@onready var progress_label: Label = $HUD/ProgressLabel
@onready var restart_button: Button = $HUD/RestartButton

var gold: int = 0
var has_key: bool = false
var phase: String = "outbound"
var time_left: float = 0.0


func _ready() -> void:
	add_to_group("game_manager")

	time_left = outbound_seconds

	# Conectar señales del jugador
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)

	# Conectar botón de reinicio
	restart_button.pressed.connect(_on_restart_button_pressed)
	restart_button.hide()

	message_label.text = "Junta 10 monedas"

	update_hud()
	_on_player_health_changed(player.current_health, player.max_health)


func _process(delta: float) -> void:
	if phase == "victory" or phase == "defeat":
		return

	time_left -= delta

	if time_left <= 0.0:
		time_left = 0.0
		end_game(false, "Se acabó el tiempo")

	update_hud()


func add_gold(amount: int) -> void:
	if phase == "victory" or phase == "defeat":
		return

	gold += amount

	if gold >= required_gold and not has_key:
		message_label.text = "Ya podés recoger la llave."
	
	update_hud()


func collect_key() -> bool:
	if phase != "outbound" or has_key:
		return false

	if gold < required_gold:
		var missing := required_gold - gold
		message_label.text = "Necesitás %d monedas más para recoger la llave." % missing
		return false

	has_key = true
	message_label.text = "Ahora buscá el cofre."

	return true


func try_open_treasure() -> bool:
	if phase != "outbound":
		return false

	if not has_key:
		message_label.text = "Necesitás conseguir la llave."
		return false

	phase = "return"
	time_left = return_seconds

	player.equip_sword()

	message_label.text = "Volvé al inicio."
	update_hud()

	return true


func complete_return() -> void:
	if phase == "return":
		end_game(true)


func _on_player_health_changed(current: int, maximum: int) -> void:
	var full_hearts := "♥".repeat(current)
	var empty_hearts := "♡".repeat(maximum - current)

	health_label.text = "Vida: " + full_hearts + empty_hearts


func _on_player_died() -> void:
	end_game(false, "Te quedaste sin vida")


func end_game(won: bool, reason: String = "") -> void:
	if phase == "victory" or phase == "defeat":
		return

	if won:
		phase = "victory"
		message_label.text = "¡Crack!\n¡Tú tesoro!\nMonedas: %d\nTiempo restante: %d segundos" % [gold, int(ceil(time_left))]
	else:
		phase = "defeat"
		message_label.text = reason

	player.set_physics_process(false)
	restart_button.show()

	update_hud()


func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()


func update_hud() -> void:
	gold_label.text = "Oro: " + str(gold)
	progress_label.text = "Monedas: %d/%d" % [gold, required_gold]
	timer_label.text = "Tiempo: " + str(int(ceil(time_left)))
