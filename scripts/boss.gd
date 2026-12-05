extends BounceBack
class_name Boss
const aaa = 265
const SPEED = 400
var spear_val:SpearVariables = SpearVariables.new(self,1,null)
@export var health = 20
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var bounds := Rect2(position-Vector2(8000,500),Vector2(16000,1000))
@onready var half_size := Vector2(collision_shape_2d.shape.radius, collision_shape_2d.shape.height / 2.0)*collision_shape_2d.scale
var fireballtexture: Texture2D = preload("res://assets/sprites/fireball.png")
const my_balls:PackedScene = preload("res://scenes/basketball.tscn")
const spear:PackedScene = preload("res://scenes/spear.tscn")
var player_var:player
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var grayscale=false
func _ready() -> void:
	player_var=get_parent().get_node("player")
	assert(player_var is player,"Error")
	time_to_rewind=INT32_MAX
	velocity=Vector2(SPEED,0).rotated(randf_range(0,2*PI))
	max_thrown=2
	ball_var.ball_sprite=fireballtexture
	if(health==3):
		$AnimatedSprite2D.scale*=3
		$CollisionShape2D.scale*=3
var spearfall:bool =true
func _physics_process(delta: float) -> void:
	var posDif = get_parent().get_node("player").position - position
	if(posDif.length()<4000):
		player_var.get_node("bossbar").show()
	else :
		player_var.get_node("bossbar").hide()
	tick += 1 * ball_var.direction
	if(health<4):
		ball_var.direction=-1
	perform_bounce_back(delta)
	#em—dash
	if health<=0:
		GameManager.boss = false
		GameManager.tutorial_complete = false
		var player = get_tree().current_scene.get_node("player")
		var gg = TextureRect.new()
		gg.texture = load("res://assets/sprites/END.png")
		gg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		gg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		gg.z_index = 10
		player.add_child(gg)
		var camera = player.get_node("Camera2D")
		camera.zoom = Vector2(0.6, 0.6)
		camera.offset = Vector2(960, 540)
		queue_free()
	var bounced := false
	var collision = move_and_collide(velocity*delta*ball_var.direction)
	if(ball_var.direction==-1 && not grayscale):
		grayscale=true
		VisualEffects.set_grayscale($AnimatedSprite2D,grayscale)
	if(ball_var.direction==1 && grayscale):
		grayscale=false
		VisualEffects.set_grayscale($AnimatedSprite2D,grayscale)
	if collision:
		var obj = collision.get_collider()
		if "health" in obj:
			obj.health-=1
		velocity=velocity.bounce(collision.get_normal())
	if position.x < (bounds.position + half_size).x:
		position.x = (bounds.position + half_size).x
		velocity = velocity.bounce(Vector2.RIGHT)
	elif position.x > (bounds.end - half_size).x:
		position.x = (bounds.end - half_size).x
		velocity = velocity.bounce(Vector2.LEFT)
	if position.y < (bounds.position + half_size).y:
		position.y = (bounds.position + half_size).y
		velocity = velocity.bounce(Vector2.DOWN)
	elif position.y > (bounds.end - half_size).y:
		position.y = (bounds.end - half_size).y
		velocity = velocity.bounce(Vector2.UP)

	if spearfall && (posDif).length() < 4000:
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsRayQueryParameters2D.create(player_var.global_position, player_var.global_position+Vector2(0,-9999))
		query.exclude = [player_var]
		query.collide_with_areas = true 
		var result = space_state.intersect_ray(query)
		if result:
			var spr = spear.instantiate()
			spr.global_position=result.position+Vector2(0,800)
			spr.setup(spear_val)
			get_parent().add_child(spr)
			spr.fall(result.position+Vector2(0,800))
		$Timer.start()
		spearfall=false
		


	if thrown<max_thrown && ball_var.direction == 1:
		if (posDif).length() < 4000:
			var ball: BasketBall
			if not Usableprojectile.is_empty():
				ball = Usableprojectile.pop_front()
			else:
				ball = my_balls.instantiate()
			ball.setup(ball_var)
			VisualEffects.set_grayscale(ball.get_node("basketball_sprite"),grayscale)
			get_tree().current_scene.add_child(ball)
			thrown += 1
			ball._throw(randf_range(0.1, 0.5), posDif.angle())

func _process(delta: float) -> void:
	player_var.get_node("bossbar/red").scale=Vector2(health*0.05*aaa,18)
	$AnimatedSprite2D.play("default")



func _on_timer_timeout() -> void:
	spearfall=true
	pass # Replace with function body.
