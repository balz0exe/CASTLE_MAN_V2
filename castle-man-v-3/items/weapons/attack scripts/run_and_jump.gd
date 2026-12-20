extends State

func enter(_prev_state: String, _v) -> void:
	actor.anim.play("attack 1")
	actor.velocity.x += actor.c.move_dir*100
	actor.velocity.y = -actor.jump_strength*2
	

func update(_delta: float) -> void:
	if ! actor.is_on_floor() and ! actor.anim.is_playing():
		actor.hit_box.activate()
	if actor.is_on_floor() and ! actor.anim.is_playing():
		actor.change_state("IdleState")
		
func exit(_v) -> void:
	actor.hit_box.deactivate()
