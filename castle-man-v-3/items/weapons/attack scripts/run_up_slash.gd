extends State

func enter(_prev_state: String, _v) -> void:
	actor.anim.speed_scale = 1.4
	actor.anim.play("attack 3")
	actor.velocity.y = -300
	actor.velocity.x = move_toward(actor.velocity.x, 0, 20)
	await actor.anim.animation_finished
	actor.change_state("IdleState")

func exit(_v) -> void:
	actor.anim.speed_scale = actor.weapon.speed
