extends AnimatableBody2D

@onready var block: AnimatedSprite2D = $AnimatedSprite2D
@export var breakable = "forwards"

func explode() -> void:
	$CollisionShape2D.queue_free()
	block.play("break")
	$Timer.start()

func _on_timer_timeout() -> void:
	queue_free()
