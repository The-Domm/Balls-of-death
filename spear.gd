extends CharacterBody2D


var health:int = 1
@onready var spear = $AnimatedSprite2D
func _physics_process(delta: float) -> void:
	velocity+=get_gravity()*delta
	move_and_slide()
	if(health<=0):
		explode()
		queue_free()

func explode() -> void:
	$CollisionShape2D.queue_free()
	spear.play("destroy")
	$Timer.start()

func _on_timer_timeout() -> void:
	queue_free()
