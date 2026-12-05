class_name BasketBall
extends CharacterBody2D

var creation:int = -1
var health:int
var ball_var :BallValues
var gray:bool = false 
func _ready() -> void:
	gray=false
	VisualEffects.set_grayscale($basketball_sprite,gray)
	assert(ball_var.ball_owner != null, "Error: 'target' must be assigned before add_child()!")
	

	pass
var prevpos : Vector2=Vector2.ZERO
var prevvel: Vector2=Vector2.ZERO
var death:int = INT64_MAX>>1

@onready var basketball_sprite: Sprite2D = $basketball_sprite


func _physics_process(delta: float) -> void:
	if(Input.is_action_just_pressed("rewind")):
		gray=true
		VisualEffects.set_grayscale($basketball_sprite,gray)
	elif(Input.is_action_just_released("rewind")):
		gray=false
		VisualEffects.set_grayscale($basketball_sprite,gray)
	if(ball_var.direction==1):
		set_collision_mask_value(6, false)
		velocity += get_gravity() * delta
		var collision = move_and_collide(velocity*delta)
		if collision:
			var obj = collision.get_collider()
			if (obj.get("breakable") == "forwards"):
				obj.explode()
				return
			if(is_instance_valid(ball_var.ball_owner) && (ball_var.ball_owner is BounceBack)):
				var new_bounce := BounceEvent.new(BounceEvent.Type.BOUNCE,ball_var.ball_owner.tick,prevpos,prevvel,self)
				ball_var.ball_owner.EventHistory.append(new_bounce)
			if "health" in obj:
				if(not obj is Enemy or not obj.grayscale):
						obj.health-=1
			velocity=(velocity*ball_var.bounciness).bounce(collision.get_normal())
			health-=1*ball_var.direction
	else:
		set_collision_mask_value(6, true)
		position-=velocity*delta
		var collision = move_and_collide(velocity*delta,true)
		if collision:
			var obj = collision.get_collider()
			if (obj.get("breakable") == "backwards"):
				obj.explode()
				return
			if "health" in obj && ball_var.ball_owner != obj:
				obj.health-=1
		velocity += get_gravity() * delta * -1
	rotation+=velocity.x / 76 * $basketball_sprite.scale.x * ball_var.direction *delta

	if (ball_var.direction==1 && (health < 0 || position.y > 400)):
		if(ball_var.ball_owner != null):
			ball_var.ball_owner.thrown -= 1
		if(is_instance_valid(ball_var.ball_owner) && ball_var.ball_owner is BounceBack):
			
			if is_inside_tree():
				if(position.y>400):
					position.y=400
				var new_bounce := BounceEvent.new(BounceEvent.Type.DEATH,ball_var.ball_owner.tick,prevpos,prevvel,self)
				death=ball_var.ball_owner.tick
				ball_var.ball_owner.EventHistory.append(new_bounce)
				get_parent().remove_child(self)
				ball_var.ball_owner.Usableprojectile.append(self)
		else:
			queue_free()
	if(is_instance_valid(self)):
		prevpos=position
		prevvel=velocity
	
	
func _throw(strenght: float, angle:float,offset:Vector2=Vector2.ZERO)->void:
	position=ball_var.ball_owner.position+offset
	velocity=(Vector2(ball_var.max_force,0)*strenght).rotated(angle)
	if(ball_var.ball_owner is BounceBack):
		var new_bounce := BounceEvent.new(BounceEvent.Type.SPAWN,ball_var.ball_owner.tick,position,velocity,self)
		ball_var.ball_owner.EventHistory.append(new_bounce)
		
func setup(ball_var:BallValues):
	self.ball_var=ball_var
	health=ball_var.max_healt
	if ball_var.ball_sprite != null:
		$basketball_sprite.texture = ball_var.ball_sprite
	collision_mask = ~ball_var.ball_owner.collision_layer
	collision_layer = ball_var.ball_owner.collision_layer
	
	
