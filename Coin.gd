extends Area2D

@onready var audio = $AudioStreamPlayer2D
@onready var collision = $CollisionShape2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		body.collect_coin()
		print("Coin collected!")

		# Play sound
		audio.play()

		# Hide coin & disable collision
		hide()
		collision.disabled = true

		# Wait for sound to finish
		await audio.finished

		# Remove coin
		queue_free()
