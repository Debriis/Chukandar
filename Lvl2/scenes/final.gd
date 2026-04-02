extends Node2D

@onready var score_label = $ScoreLabel

func _ready():
	score_label.text = "Coins: " + str(Global.coins) + "\nMax Coins: " + str(Global.max_coins)
