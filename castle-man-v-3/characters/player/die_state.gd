#die_state.gd
extends State

func enter(_prev_state: String, _v) -> void:
	actor.connect("take_damage", hit)
	actor.dead = true
	actor.anim.play("die")

func update(_delta: float) -> void:
	actor.invincible = false
	actor.velocity.x = move_toward(actor.velocity.x, 0, 10)

func hit(_d, _k, _f):
	Global.animate_bouncing(actor.sprite, 5)
	actor.anim.play("die")
