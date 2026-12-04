extends BallBearer
class_name BounceBack
var EventHistory:Array[BounceEvent]
var UsableBall:Array[BasketBall]
var tick: int = 0
var time_to_rewind = 1*60
func perform_bounce_back(delta: float)-> void:
	if ball_var.direction == 1:
		while not EventHistory.is_empty() and EventHistory[0].time + time_to_rewind < tick:
			EventHistory.pop_front()
	while not EventHistory.is_empty() && ball_var.direction == -1 && EventHistory[-1].time >= tick:
			var ev = EventHistory.pop_back()
			var ball = ev.ball
			if not is_instance_valid(ball):
				continue
			if ball.creation >= tick:
				if ball.is_inside_tree():
					thrown -= 1
					get_parent().remove_child(ball)
					ball.death = -1
					UsableBall.push_front(ball)
				continue
			if not ball.is_inside_tree():
				get_parent().add_child(ball)
				thrown += 1
				ball.health = -2
				ball.death = INT32_MAX
				assert(UsableBall.pop_back() == ball, "OOOps!")
			ball.velocity = ev.pre_vel + ball.get_gravity() * delta
			ball.position = ev.pos + ball.velocity * delta
			ball.health += 1
