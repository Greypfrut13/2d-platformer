extends CharacterBody2D

signal enemy_died

@export var speed : float = 50.0
@export var chase_speed : float = 80.0 
@export var gravity : float = 980.0

@export var max_hp : int = 2
@export var attack_damage : int = 1
@export var attack_cooldown : float = 1.0

enum State { PATROL, CHASE, ATTACK }
var current_state : State = State.PATROL
var patrol_direction : int = 1
var current_hp : int
var can_attack : bool = true
var player_ref = null  
var facing_direction : int = 1
var attack_area_offset : float

@onready var animated_sprite = $AnimatedSprite2D
@onready var wall_detector = $WallDetector
@onready var edge_detector = $EdgeDetector
@onready var detection_area = $DetectionArea
@onready var attack_area = $AttackArea
@onready var attack_shape = $AttackArea/CollisionShape2D

func _ready():
	current_hp = max_hp
	animated_sprite.play("run")
	update_detectors_direction()
	
	add_to_group("enemy")
	
	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_entered)
		detection_area.body_exited.connect(_on_detection_area_exited)
	
	if attack_area:
		attack_area.body_entered.connect(_on_attack_area_entered)
		attack_area_offset = abs(attack_area.position.x)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	
	match current_state:
		State.PATROL:
			patrol()
		State.CHASE:
			chase()
		State.ATTACK:
			attack()
	
	move_and_slide()

func patrol():
	velocity.x = patrol_direction * speed
	
	if should_turn():
		turn_around()
	
	update_sprite_direction(patrol_direction)
	animated_sprite.play("run")

func chase():
	if player_ref:
		var direction_to_player = sign(player_ref.global_position.x - global_position.x)
		velocity.x = direction_to_player * chase_speed
		
		if should_turn():
			patrol_direction = direction_to_player
			update_detectors_direction()
		
		update_sprite_direction(direction_to_player)
		animated_sprite.play("run")
	else:
		current_state = State.PATROL

func attack():
	velocity.x = 0
	animated_sprite.play("attack")

func should_turn() -> bool:
	if wall_detector.is_colliding():
		return true
	
	if not edge_detector.is_colliding():
		return true
	
	return false

func turn_around():
	patrol_direction *= -1
	update_detectors_direction()

func update_detectors_direction():
	var detector_distance = 15
	
	if patrol_direction > 0:
		wall_detector.target_position = Vector2(detector_distance, 0)
		edge_detector.target_position = Vector2(detector_distance, 20)
	else:
		wall_detector.target_position = Vector2(-detector_distance, 0)
		edge_detector.target_position = Vector2(-detector_distance, 20)

func update_sprite_direction(direction):
	if direction != facing_direction:
		facing_direction = direction
		animated_sprite.flip_h = facing_direction > 0
		update_attack_area_position()

func update_attack_area_position():
	if facing_direction > 0:
		attack_area.position.x = attack_area_offset
	else:
		attack_area.position.x = -attack_area_offset

func _on_detection_area_entered(body):
	if body.is_in_group("player"):
		player_ref = body
		current_state = State.CHASE

func _on_detection_area_exited(body):
	if body == player_ref:
		player_ref = null
		current_state = State.PATROL

func _on_attack_area_entered(body):
	if body.is_in_group("player") and can_attack and body != self:
		start_attack(body)

func start_attack(target):
	if current_state != State.ATTACK:
		current_state = State.ATTACK
		can_attack = false
		
		await animated_sprite.animation_finished
		
		if target and is_instance_valid(target):
			target.take_damage(attack_damage)
		
		if player_ref:
			current_state = State.CHASE
		else:
			current_state = State.PATROL
		
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true

func take_damage(damage_amount):
	current_hp -= damage_amount
	
	modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	if current_hp <= 0:
		die()

func die():
	emit_signal("enemy_died")
	queue_free()
