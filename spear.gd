class_name spear_class
extends CharacterBody2D

var spear_var
var health:int = 1
@onready var spear = $AnimatedSprite2D
const excl:PackedScene = preload("res://scenes/!!!.tscn")

func _ready() -> void:
	set_physics_process(false)
	fall(Vector2(40,-400))

func _physics_process(delta: float) -> void:
	velocity+=get_gravity()*delta*2
	var collision = move_and_collide(velocity*delta*2)
	if collision:
		velocity=Vector2.ZERO
		var obj = collision.get_collider()
		if(obj is player):
			obj.health-=1
	if(health<=0):
		explode()
		queue_free()

func explode() -> void:
	$CollisionShape2D.queue_free()
	spear.play("destroy")
	$Timer.start()
	
func _on_timer_timeout() -> void:
	queue_free()

func fall(pos:Vector2) -> void:
	
	position=pos
	$RayCast2D.force_raycast_update()
	$Timer2.start()
	if $RayCast2D.is_colliding():
		var hit_point: Vector2 = $RayCast2D.get_collision_point()
		var excl_ins = excl.instantiate()
		excl_ins.position=hit_point+Vector2(0,-80)
		get_parent().add_child(excl_ins)
	position=pos
	pass
	


	
		
func setup(spear_var:SpearVariables):
	self.spear_var=spear_var
	health=spear_var.max_health
	collision_mask = ~spear_var.spear_owner.collision_layer
	collision_layer = spear_var.spear_owner.collision_layer
	


func _on_timer_2_timeout() -> void:
	set_physics_process(true)
	pass # Replace with function body.
