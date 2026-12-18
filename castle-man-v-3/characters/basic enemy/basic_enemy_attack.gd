extends State

func enter(_prev_state: String) -> void:
	actor.face_towards(Global.get_player())
	bounced = false
	actor.velocity.x = 0
	actor.anim.play("attack")
	await actor.anim.animation_finished
	if version != actor.state_version:
		return
	actor.change_state("IdleState")

var bounced: bool = false

func update(_delta: float) -> void:
	if actor.anim.get_current_animation_position() >= 0.3 and !bounced:
		bounced = true
		Global.animate_bouncing(actor.sprite)
		actor.velocity.x = actor.direction*100
		
