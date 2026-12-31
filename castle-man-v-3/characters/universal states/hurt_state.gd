#hurt_state.gd
extends State

@export var hurt_sfx: String = ""

func can_enter(_prev_state: String) -> bool:
	if actor.state_armor == true:
		return false
	if actor.dead and !actor.is_in_group("player"):
		return false
	else:
		return true

func enter(_prev_state: String, _v) -> void:
	
	actor.anim.play("hurt")
	if data.has("kb"):
		actor.velocity = data["kb"]
		print("v: ", str(actor.velocity), " kb: ", str(data["kb"]))

func update(_delta: float) -> void:
	actor.velocity.x /= 1.1
	
	if actor.is_in_group("player"):
		if actor.c.roll_pressed:
			actor.change_state("RollState")
		if actor.c.jump_pressed:
			actor.change_state("JumpState")
	if abs(actor.velocity.x) < 11:
		actor.change_state("IdleState")

func can_exit(_next_state: String) -> bool:
	return true

func exit( _version : int) -> void:
	if actor.is_in_group("player"):
		actor.give_iframes(0.2)
