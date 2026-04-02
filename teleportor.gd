extends Area2D

var entered = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	print("Teleporter ready!")

func _on_body_entered(body):
	print("Body entered: ", body.name)
	if body is CharacterBody2D and body.is_in_group("player"):
		entered = true
		print("PLAYER entered teleporter!")

func _on_body_exited(body):
	print("Body exited: ", body.name)
	if body is CharacterBody2D and body.is_in_group("player"):
		entered = false
		print("PLAYER exited teleporter!")

func _process(delta):
	if entered:
		if Input.is_action_just_pressed("ui_accept"):
			print("Changing scene!")
			get_tree().change_scene_to_file("res://Lvl1/scenes/lvl_1.tscn")
