extends CharacterBody2D

signal player_damaged(current_hp)
signal player_died

@export var speed : float = 200.0
@export var jump_velocity : float = -300.0
@export var gravity : float = 980.0

@export var max_hp : int = 3
@export var attack_damage : int = 1
@export var attack_cooldown : float = 0.5

var current_hp : int
var can_attack : bool = true
var is_attacking : bool = false
var facing_direction : int = 1  

@onready var animated_sprite = $AnimatedSprite2D
@onready var attack_area = $AttackArea
@onready var attack_shape = $AttackArea/CollisionShape2D

func _ready():
	current_hp = max_hp
	
	if attack_area:
		attack_area.body_entered.connect(_on_attack_area_entered)
	
	animated_sprite.play("idle")
	add_to_group("player")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	
	handle_movement()
	handle_attack()
	
	update_animation()
	
	move_and_slide()

func handle_movement():
	var direction = Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * speed
		if direction != facing_direction:
			facing_direction = direction
			animated_sprite.flip_h = facing_direction < 0
			update_attack_area_position()
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

func update_attack_area_position():
	if facing_direction > 0:  
		attack_area.position.x = abs(attack_area.position.x) 
	else: 
		attack_area.position.x = -abs(attack_area.position.x)  

func handle_attack():
	if Input.is_action_just_pressed("attack") and can_attack and not is_attacking:
		start_attack()

func update_animation():
	if is_attacking:
		return
	
	if not is_on_floor():
		animated_sprite.play("jump")
	elif velocity.x != 0:
		animated_sprite.play("run")
	else:
		animated_sprite.play("idle")

func start_attack():
	is_attacking = true
	can_attack = false
	
	animated_sprite.play("attack")
	
	if attack_area:
		attack_area.monitoring = true
	
	await animated_sprite.animation_finished
	
	end_attack()

func end_attack():
	is_attacking = false
	if attack_area:
		attack_area.monitoring = false
	
	update_animation()
	
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func _on_attack_area_entered(body):
	if body.has_method("take_damage") and is_attacking:
		body.take_damage(attack_damage)

func take_damage(damage_amount):
	current_hp -= damage_amount
	emit_signal("player_damaged", current_hp)
	
	modulate = Color.RED
	await get_tree().create_timer(0.2).timeout
	modulate = Color.WHITE
	
	if current_hp <= 0:
		die()

func die():
	emit_signal("player_died")
	queue_free()
