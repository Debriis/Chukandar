extends ProgressBar

func _ready():
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -100.0
	offset_right = 100.0
	offset_top = 10.0
	offset_bottom = 30.0
	max_value = 100
	value = 100

func set_health(new_health: int):
	value = new_health
