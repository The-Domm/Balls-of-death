extends Node2D

@onready var tutorial: AudioStreamPlayer = $tutorial

var started_game = false

func _ready() -> void:
	tutorial.play()
	
func _process(delta: float) -> void:
	if (GameManager.tutorial_complete == true) and !started_game:
		started_game = true
		tutorial.stop()
		$game.play()
