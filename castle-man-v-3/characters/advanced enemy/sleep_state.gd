extends State

func enter(_prev_state: String) -> void:
	actor.anim.play("sleep")
	actor.velocity.x = 0
	actor.soft_coll.get_child(0).disabled = true

func update(_delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 5)

func exit() -> void:
	actor.soft_coll.get_child(0).disabled = false
