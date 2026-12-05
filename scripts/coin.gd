extends Area2D

var player;

@export var follows = true

func _ready() -> void:
	player = get_parent().get_node("player")

func _process(delta: float) -> void:
	if !visible:
		return
	if !player:
		return
	var to_position = player.global_position - Vector2(0, 100)
	
	var distance = to_position - global_position
	
	if distance.length() < 50:
		GameManager.points += 1
		$AudioStreamPlayer2D.play()
		visible = false
		$Timer.start()
	
	if (distance.length() < 300):
		follows = true
	if (follows):
		global_position += distance.normalized()*delta*1500


func _on_timer_timeout() -> void:
	queue_free()
