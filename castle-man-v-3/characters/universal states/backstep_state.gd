extends State

var time: float = 0.3
var t: float

func enter(_prev_state: String, _v) -> void:
	t = time
	actor.face_towards(Global.get_player())
	actor.anim.play("jump")
	actor.velocity.y = -actor.jump_strength
	actor.velocity.x = -actor.direction*200

func update(delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, actor.acceleration)
	t -= delta
	if t <= 0: actor.change_state("IdleState")

func can_enter(_prev_state: String) -> bool:
	if actor.rev_ledge_cast.is_colliding() or actor.rev_wall_cast.is_colliding():
		return true
	else:
		return false
