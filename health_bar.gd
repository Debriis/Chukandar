extends CanvasLayer

@onready var bar = $ProgressBar  # 👈 make sure this matches EXACT node name

func _ready():
	# Wait one frame to make sure node is ready
	await get_tree().process_frame
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 0.0
	bar.anchor_bottom = 0.0
	bar.offset_left = -100.0
	bar.offset_right = 100.0
	bar.offset_top = 10.0
	bar.offset_bottom = 30.0

func set_health(value: int):
	if bar:
		bar.value = value
	else:
		print("ERROR: bar is null in HealthBar!")
