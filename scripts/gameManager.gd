extends Node


var tutorial_complete = false
var boss = false

var points = 0

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("quit_tut") and !tutorial_complete:
		tutorial_complete = true
		var layer = CanvasLayer.new()
		get_tree().root.add_child(layer)
		
		var blackshade = ColorRect.new()
		blackshade.color = Color.BLACK
		blackshade.modulate.a = 0.0
		blackshade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(blackshade)
		blackshade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
		var fade = create_tween()
		fade.tween_property(blackshade, "modulate:a", 1.0, 0.6)
		await fade.finished
		
		GameManager.points = 0
		get_tree().change_scene_to_file("res://scenes/game.tscn")
		
		var fade_back = create_tween()
		fade_back.tween_property(blackshade, "modulate:a", 0.0, 0.6)
		await fade_back.finished
		
		blackshade.queue_free()
