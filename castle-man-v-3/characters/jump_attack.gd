#jump_attack.gd
extends State

var jumped: bool = false

@export var wind_up: float = 0.6
@export var strength: int = 400
@export var time: float = 1.0

func enter(_prev_state: String, v) -> void:
	jumped = false
	actor.face_towards(Global.get_player())
	actor.anim.play("jump")
	actor.anim.stop()
	Global.animate_squish(actor.sprite, 1)
	await Global.wait_for_seconds(wind_up)
	if v != actor.state_version:
		return
	if actor.anim.has_animation("attack 1"): actor.anim.play("attack 1")
	actor.velocity.x = actor.direction*strength
	actor.velocity.y = -actor.jump_strength
	await Global.wait_for_seconds(time)
	if v != actor.state_version:
		return
	jumped = true

func exit(_v) -> void:
	actor.hit_box.deactivate()

func update(_delta: float) -> void:
	if actor.is_on_floor() and jumped:
		actor.change_state("IdleState")
	else:
		actor.velocity.x = move_toward(actor.velocity.x, 0, 5)
