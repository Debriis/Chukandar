extends CharacterBody2D

const SPEED = 50.0
const GRAVITY = 980.0
const PATROL_DISTANCE = 200.0

var direction = -1
var start_position = Vector2.ZERO
var health = 30
var is_dead = false
var damage_cooldown = false

@onready var animated_sprite = $AnimatedSprite2D

# Raycast to detect floor ahead
var ray_length = 40.0  # how far down to check for ground

func _ready():
	add_to_group("enemy")
	start_position = position
	print("Ghost enemy ready! Health: ", health)

func _physics_process(delta):
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	velocity.x = SPEED * direction

	if direction > 0:
		animated_sprite.flip_h = true
	else:
		animated_sprite.flip_h = false

	move_and_slide()

	# ✅ Edge detection — check if floor exists ahead
	if is_on_floor():
		var space_state = get_world_2d().direct_space_state
		# Cast ray from slightly ahead of ghost downward
		var ray_origin = global_position + Vector2(direction * 20.0, 0)
		var ray_end = ray_origin + Vector2(0, ray_length)

		var query = PhysicsRayQueryParameters2D.create(ray_origin, ray_end)
		query.exclude = [self]  # ignore self

		var result = space_state.intersect_ray(query)

		if not result:
			# No floor ahead — turn around
			direction *= -1
			print("Ghost detected edge, turning around")

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

		if collider == null:
			continue

		if collider.is_in_group("player"):
			print("Ghost touching player! Dealing damage...")
			if not damage_cooldown:
				collider.take_damage(10)
				_start_damage_cooldown()
			continue

		var normal = collision.get_normal()
		if abs(normal.x) > 0.5:
			direction *= -1
			print("Ghost hit real wall, turning around")
			break

	# Patrol distance limit
	if abs(position.x - start_position.x) > PATROL_DISTANCE:
		direction *= -1
		print("Ghost reached patrol limit, turning around")

	animated_sprite.play("default")

func _start_damage_cooldown():
	damage_cooldown = true
	await get_tree().create_timer(1.0).timeout
	damage_cooldown = false
	print("Ghost damage cooldown reset")

func take_damage(amount: int):
	if is_dead:
		return
	health -= amount
	print("Ghost took ", amount, " damage! Health remaining: ", health)
	if health <= 0:
		die()

func die():
	if is_dead:
		return
	is_dead = true
	print("Ghost died!")
	velocity = Vector2.ZERO
	visible = false
	await get_tree().create_timer(0.1).timeout
	queue_free()
