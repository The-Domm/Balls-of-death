class_name spear_class
extends CharacterBody2D

var spear_var
var health:int = 1
@onready var spear = $AnimatedSprite2D
var has_landed:bool=false
const excl:PackedScene = preload("res://scenes/!!!.tscn")
var excl_ins
func _ready() -> void:
	set_physics_process(false)
func _physics_process(delta: float) -> void:
	velocity+=get_gravity()*delta*2
	var collision = move_and_collide(velocity*delta*2)
	if collision:
		
		if(is_instance_valid(excl_ins)):
			excl_ins.queue_free()
		velocity=Vector2.ZERO
		var obj = collision.get_collider()
		if(!has_landed && obj is player):
			obj.health-=1
			explode()
		set_physics_process(false)

func _process(delta: float) -> void:
		if(health<=0):
			explode()

var is_exploding: bool = false

func explode() -> void:
	if is_exploding:
		return
	is_exploding = true
	set_physics_process(false)
	if has_node("CollisionShape2D"):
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
		excl_ins = excl.instantiate()
		excl_ins.position=hit_point+Vector2(0,-80)
		get_parent().add_child(excl_ins)
	position=pos
	pass
	


	
		
func setup(spear_var:SpearVariables):
	self.spear_var=spear_var
	health=spear_var.max_health
	


func _on_timer_2_timeout() -> void:
	set_physics_process(true)
	pass # Replace with function body.



func _on_tree_exited() -> void:
	if is_instance_valid(excl_ins):
		excl_ins.queue_free()
