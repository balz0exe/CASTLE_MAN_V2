extends State

func enter(_prev_state: String, _v) -> void:
	actor.anim.play("attack 2")
	actor.velocity.x += actor.c.move_dir*100
	await actor.anim.animation_finished
	actor.change_state("IdleState")
