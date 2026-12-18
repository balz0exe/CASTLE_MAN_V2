#flying_enemy_attack.gd
extends State

@export var strength: float = 10

func enter(_prev_state: String) -> void:
	actor.face_towards(Global.get_player())
	actor.anim.play("attack")
	var dir: Vector2 = (Global.get_player().global_position - actor.global_position).normalized()
	print(str(dir))
	actor.velocity = dir*strength*10
	await actor.anim.animation_finished
	actor.velocity = Vector2(dir.x, -abs(dir.y))*strength*10
	if version != actor.state_version:
		return
	await Global.wait_for_seconds(0.3)
	if version != actor.state_version:
		return
	actor.change_state("IdleState")
