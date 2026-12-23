extends State

@export var strength = 100

func enter(_prev_state: String, v) -> void:
	actor.face_towards(Global.get_player())
	bounced = false
	actor.velocity.x = 0
	if actor.anim.has_animation("attack 1"): actor.anim.play("attack 1")
	else: actor.anim.play("attack")
	actor.velocity.x = actor.direction*30
	await actor.anim.animation_finished
	if sfx != null: Global.play_sfx(sfx, Global.sfx_volume, actor)
	if v != actor.state_version:
		return
	actor.change_state("IdleState")

var bounced: bool = false

func update(_delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 2)
	if actor.anim.get_current_animation_position() >= 0.3 and !bounced:
		bounced = true
		Global.animate_bouncing(actor.sprite)
		actor.velocity.x = actor.direction*strength
		
