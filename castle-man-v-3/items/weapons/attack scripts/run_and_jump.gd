extends State

var original_damage: float

func enter(_prev_state: String, _v) -> void:
	original_damage = actor.hit_box.damage
	actor.anim.play("attack 3")
	await Global.wait_for_seconds(0.1)
	if _v != actor.state_version:
		return
	actor.velocity.y -= actor.jump_strength*3
	await actor.anim.animation_finished
	if _v != actor.state_version:
		return
	while actor.velocity.y < 5:
		await actor.get_tree().process_frame
	if _v != actor.state_version:
		return
	actor.hit_box.damage = original_damage*1.5
	actor.anim.play("attack 1")
	
func exit( _version : int) -> void:
	actor.hit_box.damage = original_damage

func update(_delta: float) -> void:
	actor.velocity.x = actor.c.move_dir*50
	if actor.is_on_floor() and ! actor.anim.is_playing():
		actor.change_state("IdleState")
		
