extends CanvasLayer

signal game_over_closed

var kill_count = 0

@onready var hp_label = $Panel/HpLabel
@onready var kill_label = $Panel2/KillLabel
@onready var game_over_screen = $GameOverScreen

func _ready():
	game_over_screen.visible = false

func update_hp(current_hp):
	hp_label.text = "HP: " + str(current_hp)

func add_kill():
	kill_count += 1
	kill_label.text = "Kills: " + str(kill_count)

func show_game_over():
	game_over_screen.visible = true
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()
