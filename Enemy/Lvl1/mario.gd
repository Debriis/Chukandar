extends CharacterBody2D
const GRAVITY = 900.0
const SPEED = 150.0
const CHASE_RANGE = 300.0
const ATTACK_RANGE = 60.0
var health = 150
var max_health = 150
var damage_to_deal = 20
var damage_cooldown = false
var is_attacking = false
var is_dead = false
var is_recoiling = false

@onready var animated_sprite = $AnimatedSprite2D
@onready var health_bar = $ProgressBar

func _ready():
	add_to_group("enemy")
	animated_sprite.animation_finished.connect(_on_animation_finished)
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = health
		print("Mario health bar found!")
	else:
		print("WARNING: Mario ProgressBar not found!")
	print("Mario enemy ready! Health: ", health)

func _physics_process(delta):
	if is_dead:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_recoiling:
		move_and_slide()
		return
	if Global.player_body:
		var distance = position.distance_to(Global.player_body.position)
		if is_attacking:
			velocity.x = 0
			move_and_slide()
			return
		if distance < ATTACK_RANGE and not damage_cooldown:
			velocity.x = 0
			is_attacking = true
			animated_sprite.play("damage")
			print("Enemy attacking player!")
			Global.player_body.take_damage(damage_to_deal)
			_start_cooldown()
		elif distance < CHASE_RANGE:
			var direction = sign(Global.player_body.position.x - position.x)
			velocity.x = direction * SPEED
			animated_sprite.flip_h = direction > 0
			animated_sprite.play("walk")
		else:
			velocity.x = 0
			animated_sprite.play("idle")
	move_and_slide()

func _on_animation_finished():
	if animated_sprite.animation == "damage":
		is_attacking = false
		print("Mario attack animation done")

func _start_cooldown():
	damage_cooldown = true
	await get_tree().create_timer(1.0).timeout
	is_attacking = false
	await get_tree().create_timer(0.5).timeout
	damage_cooldown = false
	print("Mario damage cooldown reset")

func take_damage(amount: int):
	if is_dead or not is_inside_tree():
		return
	health -= amount
	# Update health bar safely
	if health_bar:
		health_bar.value = health
		print("Mario health bar updated: ", health)
	else:
		print("WARNING: health bar null on take_damage!")
	print("Mario took ", amount, " damage! Health remaining: ", health)
	if Global.player_body:
		var knock_direction = sign(position.x - Global.player_body.position.x)
		velocity.x = knock_direction * 400.0
		velocity.y = -300.0
		print("Mario recoiling! Direction: ", knock_direction)
	is_recoiling = true
	is_attacking = false
	animated_sprite.play("damage")
	await get_tree().create_timer(0.3).timeout
	is_recoiling = false
	velocity.x = 0
	if health <= 0:
		die()

func die():
	if is_dead:
		return
	is_dead = true
	print("Mario enemy died!")
	velocity = Vector2.ZERO
	
	# Show the reward block when mario dies
	var reward_block = get_tree().get_root().find_child("RewardBlock", true, false)
	if reward_block:
		reward_block.visible = true
		print("Reward block appeared!")
	else:
		print("WARNING: RewardBlock not found!")
	
	visible = false
	await get_tree().create_timer(0.1).timeout
	queue_free()
