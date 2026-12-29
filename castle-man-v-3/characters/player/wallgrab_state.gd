extends State

var initial_move_dir
var release_timer:= 0.0

func can_enter(_prev_state: String) -> bool:
	if actor.c.move_dir == 0:
		return false
	else:
		return true

func enter(_prev_state: String, _version: int) -> void:
	release_timer = 0.0
	actor.velocity.y = 0
	actor.fall_factor = 0
	actor.anim.play("wallgrab")
	initial_move_dir = actor.c.move_dir

func update(delta: float) -> void:
	if actor.velocity.y < 20:
		actor.velocity.y += 0.1
	
	if not actor.wallgrab_area.has_overlapping_bodies():
		actor.change_state("IdleState")
	
	if actor.c.move_dir != initial_move_dir:
		release_timer -= delta
		if release_timer <= 0:
			actor.change_state("IdleState")
	else:
		release_timer = 0.2
	if actor.c.jump_pressed:
		actor.velocity.x = actor.c.move_dir*-50
		actor.change_state("JumpState")

func exit( _version : int) -> void:
	if initial_move_dir != actor.c.move_dir:
		actor.velocity.x += initial_move_dir*-200
	else:
		actor.velocity.x += initial_move_dir*-100
