extends State

func enter(_prev_state: String, _v) -> void:
	if actor.has_gravity: actor.anim.play("walk")

func update(delta: float) -> void:
	if c.sprint_held:
		actor.change_state("RunState")
	actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed, actor.acceleration)
	
	if !actor.has_gravity:
		actor.velocity.y = move_toward(actor.velocity.y, c.move_dir_y * actor.speed, actor.acceleration)
	
	if (actor.velocity.x > 0 and c.move_dir == -1) or (actor.velocity.x < 0 and c.move_dir == 1):
		actor.velocity.x = clamp(actor.velocity.x, -1*actor.speed, actor.speed/2)
	
	if !actor.has_gravity and ((actor.velocity.y > 0 and c.move_dir_y == -1) or (actor.velocity.y < 0 and c.move_dir_y == 1)):
		actor.velocity.y = clamp(actor.velocity.y, -1*actor.speed, actor.speed/2)
	
	if actor.is_in_group("player"):
		update_sfx(delta)

	if c.move_dir == 0:
		if not (!actor.has_gravity and c.move_dir_y != 0):
			actor.change_state("IdleState")
	if c.jump_pressed:
		actor.change_state("JumpState")
	if c.roll_pressed:
		actor.change_state("RollState")
	if c.throw_pressed:
		actor.change_state("ThrowState")
	if c.attack_pressed:
		actor.change_state("AttackState")
	if c.block_pressed:
		actor.change_state("BlockState")
	if !actor.is_on_floor():
		actor.change_state("FallState")

var playing_sfx: bool = false
var sfx_timer: float = 0.0

func update_sfx(delta):
	if !playing_sfx:
		playing_sfx = true
		sfx_timer = 0.3
		Global.play_sfx_pitched(load("uid://bes1o07yf73qd"), Global.sfx_volume-12, actor, 0.8)
	else:
		sfx_timer -= delta
		if sfx_timer <= 0:
			playing_sfx = false
