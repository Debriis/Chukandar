extends CanvasLayer

@onready var left = $left
@onready var right = $right
@onready var jump = $jump
@onready var attack = $attack

# ---------------- MOVE LEFT ----------------
func _on_left_pressed() -> void:
	left.modulate.a = 0.5
	Input.action_press("move_left")

func _on_left_released() -> void:
	left.modulate.a = 1.0
	Input.action_release("move_left")

# ---------------- MOVE RIGHT ----------------
func _on_right_pressed() -> void:
	right.modulate.a = 0.5
	Input.action_press("move_right")

func _on_right_released() -> void:
	right.modulate.a = 1.0
	Input.action_release("move_right")

# ---------------- JUMP ----------------
func _on_jump_pressed() -> void:
	jump.modulate.a = 0.5
	Input.action_press("jump")

func _on_jump_released() -> void:
	jump.modulate.a = 1.0
	Input.action_release("jump")

# ---------------- ATTACK ----------------
func _on_attack_pressed() -> void:
	attack.modulate.a = 0.5
	Input.action_press("attack")

func _on_attack_released() -> void:
	attack.modulate.a = 1.0
	Input.action_release("attack")
