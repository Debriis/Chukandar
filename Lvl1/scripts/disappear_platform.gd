extends StaticBody2D

var disappear_timer = 0.0
const DISAPPEAR_TIME = 1.0
const RESPAWN_TIME = 3.0
var is_disappeared = false

@onready var collision = $CollisionShape2D
@onready var area = $Area2D

func _ready():
	print("Platform ready!")

func _physics_process(delta):
	# check overlapping bodies directly without signals
	var bodies = area.get_overlapping_bodies()
	var player_on = false
	
	for body in bodies:
		if body.is_in_group("player"):
			player_on = true
			break
	
	if player_on and not is_disappeared:
		disappear_timer += delta
		print("Player on platform! Timer: ", snappedf(disappear_timer, 0.1))
		
		if disappear_timer > 0.5:
			visible = !visible  # flicker
		
		if disappear_timer >= DISAPPEAR_TIME:
			_disappear()
	elif not player_on and not is_disappeared:
		disappear_timer = 0.0
		visible = true

func _disappear():
	print("Platform disappeared!")
	is_disappeared = true
	visible = false
	collision.disabled = true
	disappear_timer = 0.0
	await get_tree().create_timer(RESPAWN_TIME).timeout
	print("Platform respawned!")
	visible = true
	collision.disabled = false
	is_disappeared = false
