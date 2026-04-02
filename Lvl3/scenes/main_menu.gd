extends Control

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	print("Start button pressed!")
	get_tree().change_scene_to_file("res://Intro/Intro.tscn")
