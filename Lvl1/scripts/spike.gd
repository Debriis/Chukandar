extends StaticBody2D

func _ready():
	add_to_group("spikes")

func _on_area_2d_body_entered(body: Node):
	if body.is_in_group("player"):
		print("Player hit spike! Restarting...")
		await get_tree().create_timer(0.1).timeout
		body.get_tree().reload_current_scene()
