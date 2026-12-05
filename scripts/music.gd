extends Node2D

@onready var tutorial: AudioStreamPlayer = $tutorial

var started_game = false
var boss = false

func _ready() -> void:
	tutorial.play()
	
func _process(delta: float) -> void:
	if GameManager.boss == true and !boss:
		boss = true
		$game.stop()
		$bossfight.play()
	elif GameManager.boss == false and boss:
		boss = false
		$bossfight.stop()
		$game.play()
		
	if GameManager.tutorial_complete == true and !started_game:
		started_game = true
		tutorial.stop()
		$game.play()
	elif GameManager.tutorial_complete == false and started_game:
		started_game = false
		$game.stop()
		tutorial.play()
