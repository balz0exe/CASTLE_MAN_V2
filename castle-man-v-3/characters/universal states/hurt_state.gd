#hurt_state.gd
extends State

var hurt_timer: float = 0.0
@export var hurt_time: float = 0.1
@export var hurt_sfx: String = ""

func enter(_prev_state: String, _v) -> void:
	actor.anim.play("hurt")
	hurt_timer = hurt_time
	if data.has("kb"):
		actor.velocity = data["kb"]

func update(delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 8)
	hurt_timer -= delta
	if hurt_timer <= 0:
		actor.change_state("IdleState")

func can_exit(_next_state: String) -> bool:
	if hurt_timer > 0:
		return false
	else:
		return true
