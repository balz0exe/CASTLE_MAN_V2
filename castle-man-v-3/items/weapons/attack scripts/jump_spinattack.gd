extends State

func enter(_prev_state: String, v) -> void:
	actor.anim.speed_scale = 0.8
	actor.hit_box.damage = actor.weapon.damage*2
	actor.anim.play("attack 6")
	actor.anim.stop()
	actor.velocity.x = move_toward(actor.velocity.x, 0, 20)
	await Global.wait_for_seconds(0.1)
	if v != actor.state_version:
		return
	actor.anim.play()
	await Global.wait_for_seconds(0.1)
	if v != actor.state_version:
		return
	actor.velocity.y = -300
	actor.velocity.x = move_toward(actor.velocity.x, 0, 20)
	await actor.anim.animation_finished
	actor.change_state("IdleState")
	if v != actor.state_version:
		return

func update(_delta: float) -> void:
	actor.velocity.y -= 5

func exit(_v) -> void:
	actor.hit_box.damage = actor.weapon.damage
	actor.anim.speed_scale = actor.weapon.speed
