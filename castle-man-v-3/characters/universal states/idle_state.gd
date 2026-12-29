extends State

func update(_delta: float) -> void:
	if c.up_held:
		actor.anim.play("look up")
	else:
		actor.anim.play("idle")

	if actor.velocity.x != 0:
		actor.velocity.x = move_toward(actor.velocity.x, 0, (actor.acceleration * 0.8 + abs(actor.velocity.x) * 4.0))
	if !actor.has_gravity:
		actor.velocity.y = move_toward(actor.velocity.y, 0, (actor.acceleration * 0.8 + abs(actor.velocity.y) * 4.0))
	if !actor.is_on_floor():
		actor.change_state("FallState")
	if c.move_dir != 0 or c.move_dir_y != 0:
		if c.sprint_held:
			actor.change_state("RunState")
		else:
			actor.change_state("WalkState")
	if c.jump_pressed:
		actor.change_state("JumpState")
	if c.throw_pressed:
		actor.change_state("ThrowState")
	if c.attack_pressed:
		actor.change_state("AttackState")
	if actor.c.block_pressed:
		actor.change_state("BlockState")
