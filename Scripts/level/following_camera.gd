extends Camera2D

@export var player_path : NodePath 

func _ready():
	if player_path.is_empty():
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player_path = get_path_to(players[0])

func _process(delta):
	if player_path:
		var player = get_node_or_null(player_path)
		if player:
			global_position = player.global_position
