extends BallBearer
class_name BounceBack
var EventHistory:Array[BounceEvent]
var Usableprojectile:Array[BasketBall]
var tick: int = 0
var time_to_rewind = 1*60
func perform_bounce_back(delta: float)-> void:
	if ball_var.direction == 1:
		while not EventHistory.is_empty() and EventHistory[0].time + time_to_rewind < tick:
			EventHistory.pop_front()
	while not EventHistory.is_empty() && ball_var.direction == -1 && EventHistory[-1].time >= tick:
			var ev = EventHistory.pop_back()
			var projectile= ev.projectile
			if not is_instance_valid(projectile):
				continue
			match ev.type:
				BounceEvent.Type.SPAWN:
					if projectile.is_inside_tree():
						thrown -= 1
						get_parent().remove_child(projectile)
						Usableprojectile.push_front(projectile)	
				BounceEvent.Type.BOUNCE:
					projectile.velocity = ev.pre_vel + projectile.get_gravity() * delta
					projectile.position = ev.pos + projectile.velocity * delta
					projectile.health += 1
				BounceEvent.Type.DEATH:
					get_parent().add_child(projectile)
					thrown += 1
					projectile.health = -1
					projectile.velocity = ev.pre_vel + projectile.get_gravity() * delta
					projectile.position = ev.pos + projectile.velocity * delta
					assert(Usableprojectile.pop_back() == projectile, "OOOps!")


func _exit_tree() -> void:
	for projectile in Usableprojectile:
		if is_instance_valid(projectile):
			projectile.queue_free()
	Usableprojectile.clear()
