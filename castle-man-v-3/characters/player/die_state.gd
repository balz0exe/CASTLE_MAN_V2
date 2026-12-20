#die_state.gd
extends State

func enter(_prev_state: String, _v) -> void:
	actor.dead = true
	actor.anim.play("die")

func update(_delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 10)
