extends State

var _prev_state

@export var air_drag: float = 2

func enter(prev_state: String) -> void:
	if actor.is_in_group("player"):
		actor.coyote_timer = 0
		if not version <= 1: Global.play_sfx_pitched(load("uid://idkviefbc8p2"), Global.sfx_volume, actor, 0.8)
	_prev_state = prev_state
	if prev_state == "RunState" or prev_state == "RollState":
		actor.anim.play("run jump") 
	else:
		actor.anim.play("jump")
	
	actor.velocity.y = -actor.jump_strength * 3

func can_enter(prev_state: String) -> bool:
	if actor.is_on_floor() or prev_state == "ClimbState" or (actor.is_in_group("player") and actor.coyote_timer > 0):
		return true
	else:
		return false

func update(_delta: float) -> void:
	if actor.is_on_floor() and actor.velocity.y >= 0:
		if c.move_dir == 0:
			actor.change_state("IdleState")
		elif c.sprint_held:
			actor.change_state("RunState")
		else:
			actor.change_state("WalkState")
	if c.throw_pressed:
		actor.change_state("ThrowState")
	if c.attack_pressed:
		actor.change_state("AttackState")
	if c.jump_released and actor.velocity.y <= 0:
		actor.velocity.y = 0
	if _prev_state == "RollState": actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed*3.5, actor.acceleration/air_drag)
	elif _prev_state == "RunState": actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed*1.5, actor.acceleration/air_drag)
	else: actor.velocity.x = move_toward(actor.velocity.x, c.move_dir * actor.speed, actor.acceleration/air_drag)
