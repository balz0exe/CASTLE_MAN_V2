# actor_controller.gd
class_name ActorController
extends Controller

func move_towards_y(y_position):
	if actor.global_position.y < y_position - 10 and actor.global_position.y > y_position + 10:
		move_dir_y = 0
		return
	var dir_y = sign(y_position - actor.global_position.y)
	move_dir_y = dir_y

func move_towards_x(x_position):
	if actor.global_position.x > x_position - 10 and actor.global_position.x < x_position + 10:
		move_dir = 0
		return
	var dir_x = sign(x_position - actor.global_position.x)
	move_dir = dir_x

func attack():
	move_dir = 0
	_attack_buffer = buffer_window

func jump():
	_jump_buffer = buffer_window
