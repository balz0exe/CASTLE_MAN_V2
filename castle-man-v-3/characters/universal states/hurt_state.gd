#hurt_state.gd
extends State

var hurt_timer: float = 0.0
@export var hurt_time: float = 0.5
@export var hurt_sfx: String = ""

var kb_timer := 0.0

func can_enter(_prev_state: String) -> bool:
	if actor.state_armor == true:
		return false
	if actor.dead and !actor.is_in_group("player"):
		return false
	else:
		return true

func enter(_prev_state: String, _v) -> void:
	kb_timer = 0.1
	
	actor.anim.play("hurt")
	hurt_timer = hurt_time
	if data.has("kb"):
		actor.velocity = data["kb"]*5
		print("v: ",str(actor.velocity)," kb: ",str(data["kb"]))

func update(delta: float) -> void:
	if kb_timer <= 0:
		actor.velocity.x = move_toward(actor.velocity.x, 0, 10)
	else:
		kb_timer -= delta

	hurt_timer -= delta
	if actor is Enemy and actor.flyer:
		if hurt_timer <= 0:
			actor.change_state("IdleState")
	elif hurt_timer <= 0 and actor.is_on_floor():
		actor.change_state("IdleState")

func can_exit(_next_state: String) -> bool:
	if hurt_timer > 0:
		return false
	else:
		return true

func exit( _version : int) -> void:
	if actor.is_in_group("player"):
		actor.give_iframes(0.2)
