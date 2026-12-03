class_name player
extends BallBearer
const SPRITE_HEIGHT = 294
const SPEED = 1500

class BounceEvent:
	var time:int
	var pos:Vector2
	var pre_vel:Vector2
	var ball:CharacterBody2D
	
	func _init(time:int,pos:Vector2,pre_vel:Vector2,ball:CharacterBody2D):
		self.time=time
		self.pos=pos
		self.pre_vel=pre_vel
		self.ball=ball

#var BasketBallArray:Array[CharacterBody2D]
var BounceHistory:Array[BounceEvent]

@onready var jatekos: AnimatedSprite2D = $Jatekos
@export var jump_height_ratio: float = 2.0
@export var time_to_apex: float = 0.75
@export var jump_cut_multiplier: float = 0.5



@onready var player_height: float = SPRITE_HEIGHT * abs(jatekos.scale.y)
@onready var jump_height: float = player_height * jump_height_ratio
@onready var gravity_f: float = (2.0 * jump_height) / (time_to_apex * time_to_apex)
@onready var jump_velocity: float = -(2.0 * jump_height) / time_to_apex

var time_can_be_rewound:int =0
var pressed = false
const basket_balls:PackedScene = preload("res://basketball.tscn")
const basketball_texture: Texture2D = preload("res://assets/sprites/basketBall.png")
@export var health:int=1
@onready var kez: AnimatedSprite2D = $Kez
@onready var kezhitbox: CollisionShape2D = $Kezhitbox
@onready var feny: PointLight2D = $Feny
var startPos = 0
var dimming=0
var no_boss:bool = true
var time_to_rewind = 1*60
var start_time := -1
var tick: int = 0
var seconds: float = 0.0
func _ready() -> void:
	ball_var.ball_sprite=basketball_texture
	#bossEvent()
	position=Vector2.ZERO
	ProjectSettings.set_setting("physics/2d/default_gravity", gravity_f)
	var space := get_world_2d().space
	PhysicsServer2D.area_set_param(space, PhysicsServer2D.AREA_PARAM_GRAVITY, gravity_f)
	#print(get_gravity())
var direction : float
func _physics_process(delta: float) -> void:
	time_to_rewind=$upgrade.upgrades["more_rewind"].get_effect()
	if(Input.is_action_pressed("rewind") && time_can_be_rewound>0):
		ball_var.direction=-1
		time_can_be_rewound-=1
	else:
		ball_var.direction =1
		time_can_be_rewound=min(time_can_be_rewound+1,time_to_rewind)
	tick +=1 * ball_var.direction

	while not BounceHistory.is_empty():
		var first = BounceHistory[0]
		if(is_instance_valid(first.ball)):
			if first.ball.death + time_to_rewind < tick:
				first.ball.queue_free()
		if first.time + time_to_rewind < tick:
			BounceHistory.pop_front()
		else:
			break
	while not BounceHistory.is_empty():
		print(BounceHistory.size())
		if ball_var.direction == -1 && BounceHistory[-1].time > tick:
			var ev = BounceHistory.pop_back()
			var ball = ev.ball
			if is_instance_valid(ball):
				if not ball.is_inside_tree():
					get_parent().add_child(ball)
					thrown+=1
					ball.death=INT32_MAX
				ball.velocity = ev.pre_vel + ball.get_gravity() * delta
				ball.position = ev.pos + ball.velocity * delta
				ball.health += 1
				if ball.creation >= tick:
					ball.queue_free()
					thrown-=1
		else:
			break
	
	direction = Input.get_axis("move_left", "move_right")
	if thrown<max_thrown:
		var dir:float
		if Input.is_mouse_button_pressed(1):
			max_thrown=$upgrade.upgrades["more_balls"].get_effect()
			ball_var.max_healt=$upgrade.upgrades["bouncier_balls"].get_effect()
			ball_var.max_force=$upgrade.upgrades["faster_balls"].get_effect()
			if !pressed:
				pressed = true
				startPos = get_viewport().get_mouse_position()
			var force = calcForce()
			if force.angle < 3*PI/2 and force.angle > PI/2:
				dir = -1
			else:
				dir = 1
			show_trow(force.angle, force.force, position + Vector2(dir*36, -50))
		elif pressed:
			pressed = false
			delete_particles()
			var force = calcForce()
			var ball = basket_balls.instantiate()
			ball.setup(ball_var)
			get_tree().current_scene.add_child(ball)
			thrown += 1
			ball._throw(force.force, force.angle,Vector2(dir*36, -50))
	# Add the gravity.
	if not is_on_floor():
		if (start_time == -1): start_time = Time.get_ticks_msec()
		velocity += get_gravity() * delta
		#print(get_gravity())
	else:
		start_time = -1

	# Handle jump.
	if Input.is_action_just_pressed("jump") and (is_on_floor() or Time.get_ticks_msec() - start_time <= 200):
		velocity.y = jump_velocity
	if Input.is_action_just_released("jump" ) and velocity.y < 0:
		velocity.y*=jump_cut_multiplier
		
	
	if direction == -1:
		jatekos.flip_h = true
		kez.flip_h = true
		kez.position.x = jatekos.position.x - 80
		kezhitbox.position.x = jatekos.position.x - 80
	elif direction == 1:
		jatekos.flip_h = false
		kez.flip_h = false
		kez.position.x = jatekos.position.x + 80
		kezhitbox.position.x = jatekos.position.x + 80
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	if(position.y>1000):
		get_tree().reload_current_scene()


func calcForce():
	var relPos :Vector2 = get_viewport().get_mouse_position() - startPos
	var size = get_viewport_rect().size 
	var relSize = 1920/size.x
	var force = relSize * relPos.length()
	var forcePercent = force / 500
	var angle = relPos.angle() + PI
	if (forcePercent > 1):
		forcePercent = 1
	return {"angle": angle, "force": forcePercent}

const PARTICLE: PackedScene = preload("res://particle.tscn")
var particle_instances: Array[Node] = []

func delete_particles():
	for particles in particle_instances:
		if is_instance_valid(particles):
			particles.queue_free()

func show_trow(angle, force, pos: Vector2):
	delete_particles()

	var nextPos = pos
	var vel : Vector2=Vector2(ball_var.max_force*force, 0).rotated(angle)
	for i in range(1,10):
		var particles = PARTICLE.instantiate()
		nextPos.y=pos.y+vel.y*i*0.1+0.5*get_gravity().y*i*i*0.01
		nextPos.x=pos.x+vel.x*i*0.1
		get_tree().current_scene.add_child(particles)
		particles.global_position = nextPos
		particle_instances.append(particles)

func _process(delta: float) -> void:
	$Label.text="Time to rewind: %.2f" %[time_can_be_rewound*.016667] 
	if(health<1):
		get_tree().reload_current_scene()
	if(position.y<-6500 && no_boss):
		no_boss=false
		dimming=0.01
		feny.visible=true
		
	jatekos.offset=Vector2i(0,0)
	feny.energy-=dimming
	if(feny.energy<-0.2):
		position=Vector2(-1119.0,-24447.0)
		bossEvent()
		dimming=-0.02
	if(feny.energy>1):
		dimming=0
		feny.visible=false
		get_parent().get_node("CanvasModulate").visible=false
	if not is_on_floor():
		jatekos.play("jump")
		if thrown>=max_thrown:
			kez.play("empty")
		else:
			kez.play("jump")
	else:
		if thrown>=max_thrown:
			kez.play("empty")
		else:
			kez.play("idle")
		if direction == 0:
			jatekos.play("idle")
		else:
			jatekos.offset=Vector2i(-100,0)*direction
			jatekos.play("run")
			
func bossEvent()->void:
	
	
	
	get_parent().get_node("CanvasModulate").visible=true
	
	pass
