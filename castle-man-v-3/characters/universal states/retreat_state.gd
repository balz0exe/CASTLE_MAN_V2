extends State

var time: float

@export var min_time: float = 2
@export var max_time: float = 3

func can_enter(_prev_state: String) -> bool:
	if actor.rev_wall_cast.is_colliding() or !actor.rev_ledge_cast.is_colliding():
		return false
	else:
		return true

func enter(_prev_state: String, _v) -> void:
	actor.anim.play_backwards("walk")
	time = randf_range(2, 3)

func update(delta: float) -> void:
	if actor.rev_wall_cast.is_colliding() or !actor.rev_ledge_cast.is_colliding():
		actor.change_state("IdleState")
	actor.face_towards(Global.get_player())
	actor.velocity.x = move_toward(actor.velocity.x, -0.75*actor.direction*actor.speed, actor.acceleration)
	time -= delta
	if time <= 0 or actor.dis_to_target_x < 50 or !actor.rev_ledge_cast.is_colliding(): actor.change_state("IdleState")
