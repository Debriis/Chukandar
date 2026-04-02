extends CharacterBody2D
const SPEED = 220.0
const JUMP_VELOCITY = -480.0
const GRAVITY = 1400.0
const ACCELERATION = 1800.0
const FRICTION = 1200.0
const AIR_FRICTION = 400.0
const AIR_ACCELERATION = 900.0
const DOUBLE_JUMP_VELOCITY = -400.0
var health = 100
var damage_amount = 10
var jump_count = 0
var is_dead = false
var coins = 0
var can_take_damage = true
var is_hurt = false
var can_attack = true

@onready var animated_sprite = $AnimatedSprite2D
@onready var jump_sound = $AudioStreamPlayer2D
var health_bar = null

func _ready():
	add_to_group("player")
	Global.player_body = self
	Global.player_damage_amount = damage_amount
	health_bar = get_tree().get_root().find_child("HealthBar", true, false)
	if health_bar:
		health_bar.set_health(health)
		print("Health bar found!")
	else:
		print("WARNING: HealthBar not found in scene!")
	print("Player ready! Health: ", health)

func _physics_process(delta):
	if is_dead:
		return
	if is_on_floor():
		jump_count = 0
	if not is_on_floor():
		if velocity.y < 0:
			velocity.y += GRAVITY * delta
		else:
			velocity.y += GRAVITY * 1.4 * delta
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jump_count = 1
			jump_sound.play()
		elif jump_count < 2:
			velocity.y = DOUBLE_JUMP_VELOCITY
			jump_count += 1
			jump_sound.play()
	if Input.is_action_just_released("ui_accept") and velocity.y < -200:
		velocity.y = -200
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		if is_on_floor():
			velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
		else:
			velocity.x = move_toward(velocity.x, direction * SPEED, AIR_ACCELERATION * delta)
	else:
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, AIR_FRICTION * delta)
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	if is_hurt:
		animated_sprite.play("dmage")
	elif not is_on_floor():
		animated_sprite.play("jump")
	elif abs(velocity.x) > 10:
		animated_sprite.play("walk")
	else:
		animated_sprite.play("idle")
	move_and_slide()
	_check_enemy_collision()
	if Input.is_action_just_pressed("ui_select"):
		_attack()
	if Input.is_action_just_pressed("attack"):
		_attack()

func _check_enemy_collision():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider == null:
			continue
		if collider.is_in_group("enemy"):
			var normal = collision.get_normal()
			print("Collision with enemy! velocity.y: ", velocity.y, " | normal.y: ", normal.y)
			if velocity.y > 0 and normal.y < -0.5:
				print("STOMP! Enemy killed → ", collider.name)
				collider.die()
				velocity.y = -350
				jump_count = 1
			else:
				print("Player hit by enemy from side/below! Normal: ", normal)
				take_damage(10)

func _attack():	
	for node in get_tree().get_nodes_in_group("enemy"):
		var distance = position.distance_to(node.position)
		if distance < 80.0:
			node.take_damage(damage_amount)
			print("Player attacked enemy! Dealt ", damage_amount, " damage")

func take_damage(amount: int):
	if is_dead or not can_take_damage:
		print("Damage blocked — is_dead: ", is_dead, " | can_take_damage: ", can_take_damage)
		return
	health -= amount
	if health_bar:
		health_bar.set_health(health)
	print("Player took ", amount, " damage! Health remaining: ", health)
	is_hurt = true
	can_take_damage = false
	await get_tree().create_timer(0.5).timeout
	is_hurt = false
	await get_tree().create_timer(0.5).timeout
	can_take_damage = true
	print("Damage cooldown over — can take damage again")
	if health <= 0:
		_die()

func _die():
	if is_dead:
		return
	is_dead = true
	print("Player died! Restarting...")
	velocity = Vector2.ZERO
	visible = false
	await get_tree().create_timer(0.1).timeout
	get_tree().reload_current_scene()

func collect_coin():
	coins += 1
	print("Total coins: ", coins)
	Global.coins = coins

	if Global.coins > Global.max_coins:
		Global.max_coins = Global.coins
	get_tree().get_root().find_child("CoinLabel", true, false).text = "x" + str(coins)
