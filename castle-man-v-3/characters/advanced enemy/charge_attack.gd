extends State

var charged: bool = false
var wound_up: bool = false

@export var wind_up: float = 0.6
@export var time: float = 1.0

func enter(_prev_state: String, v) -> void:
	actor.velocity.x = 0
	charged = false
	wound_up = false
	actor.face_towards(Global.get_player())
	actor.anim.play("run")
	actor.anim.stop()
	await Global.wait_for_seconds(wind_up)
	wound_up = true
	if v != actor.state_version:
		return
	actor.anim.play()
	await Global.wait_for_seconds(time)
	if v != actor.state_version:
		return
	charged = true

func update(_delta: float) -> void:
	if charged:
		actor.change_state("IdleState")
	elif wound_up:
		actor.velocity.x = move_toward(actor.velocity.x, actor.speed*4*actor.direction, actor.acceleration)
