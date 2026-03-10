extends Node2D

@onready var player = $Player
@onready var camera = $PlayerCamera
@onready var start_position = $LevelDesign/StartPosition
@onready var finish_area = $LevelDesign/FinishArea
@onready var ui = $UI

func _ready():
	if finish_area:
		finish_area.level_completed.connect(_on_level_completed)
	
	if player and start_position:
		player.global_position = start_position.global_position
	
	if camera and player:
		camera.player_path = camera.get_path_to(player)
	
	if player and ui:
		player.player_damaged.connect(ui.update_hp)
		player.player_died.connect(_on_player_died)
	
	connect_enemy_signals()

func connect_enemy_signals():
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if not enemy.enemy_died.is_connected(_on_enemy_died):
			enemy.enemy_died.connect(_on_enemy_died)

func _on_enemy_died():
	if ui:
		ui.add_kill()
	
	await get_tree().process_frame
	connect_enemy_signals()

func _on_player_died():
	if ui:
		ui.show_game_over()

func _on_level_completed():
	print("Уровень пройден!")
