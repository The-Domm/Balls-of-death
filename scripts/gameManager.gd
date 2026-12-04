extends Node


var tutorial_complete = false


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("quit_tut"):
		tutorial_complete = true
