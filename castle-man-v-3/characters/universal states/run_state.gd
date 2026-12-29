extends State

@export var run_factor: float = 1.5
var prev_move_dir

func enter(_prev_state: String, _v) -> void:
	actor.anim.play("run")
	prev_move_dir = actor.c.move_dir

func update(delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed*run_factor, actor.acceleration)
	if actor.velocity.x > 0 and c.move_dir == -1 or actor.velocity.x < 0 and c.move_dir == 1:
		actor.velocity.x = clamp(actor.velocity.x, -0.5*actor.speed, 0.5*actor.speed)
	
	update_sfx(delta)
	
	if actor.velocity.x == 0 and c.move_dir == 0:
		actor.change_state("IdleState")
	if c.jump_pressed:
		actor.change_state("JumpState")
	if c.roll_pressed:
		actor.change_state("RollState")
	if c.throw_pressed:
		actor.change_state("ThrowState")
	if c.attack_pressed:
		actor.change_state("AttackState")
	if !c.sprint_held:
		actor.change_state("WalkState")
	if c.block_pressed:
		actor.change_state("BlockState")
	if !actor.is_on_floor():
		actor.change_state("FallState")

var playing_sfx: bool = false
var sfx_timer: float = 0.0

func update_sfx(delta):
	if !playing_sfx:
		playing_sfx = true
		sfx_timer = 0.2
		Global.play_sfx_pitched(load("uid://bes1o07yf73qd"), Global.sfx_volume-12, actor, 0.8)
	else:
		sfx_timer -= delta
		if sfx_timer <= 0:
			playing_sfx = false

func exit(_v) -> void:
	pass
