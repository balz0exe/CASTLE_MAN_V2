#fall_state.gd
extends State

func can_enter(_prev_state: String) -> bool:
	if !actor.has_gravity:
		return false
	#if actor.velocity.y > 10:
		#return true
	else:
		return true

func enter(_prev_state: String, _v) -> void:
	actor.anim.play("fall")

func update(_delta: float) -> void:
	if actor.is_in_group("player"):
		if actor.wallgrab_area.has_overlapping_bodies() and c.move_dir != 0:
			actor.change_state("WallgrabState")
	if actor.is_in_group("player"): actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed, actor.acceleration)	
	if actor.is_on_floor():
		actor.change_state("IdleState")
	if c.jump_pressed:
		actor.change_state("JumpState")
	if c.throw_pressed:
		actor.change_state("ThrowState")
	if c.attack_pressed:
		actor.change_state("AttackState")
	if c.block_pressed:
		actor.change_state("ShieldDash")

func exit(v) -> void:
	if actor.is_in_group("player") and actor.is_on_floor():
		Global.camera_shake(0.1, 0.5)
	if not v <= 1 and actor.is_in_group("player"):
		Global.play_sfx(load("uid://dxodflxngvnrs"), Global.sfx_volume, actor)

func can_exit(_next_state: String) -> bool:
	if actor.is_in_group("player"):
		if actor.wallgrab_area.has_overlapping_bodies():
			return true
	if actor.is_on_floor() or (actor.is_in_group("player") and actor.coyote_timer > 0):
		return true
	else:
		return false
