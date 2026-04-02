extends AudioStreamPlayer2D

func _ready():
	if get_tree().get_nodes_in_group("background_music").size() > 0:
		queue_free()
		return
	add_to_group("background_music")
	volume_db = 1
	play()
	print("Background music started!")
