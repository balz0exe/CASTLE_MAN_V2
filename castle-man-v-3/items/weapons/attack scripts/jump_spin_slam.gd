extends State

var original_damage
var original_anim_speed
var spinning: bool = false

func enter(_prev_state: String, _v) -> void:
	spinning = true
	original_damage = actor.hit_box.damage
	original_anim_speed = actor.anim.speed_scale
	actor.velocity.x = actor.c.move_dir*50
	actor.anim.speed_scale = 1
	actor.anim.play("roll")
	await actor.anim.animation_finished
	if _v != actor.state_version:
		return
	spinning = false
	while actor.velocity.y < 5:
		await actor.get_tree().process_frame
	if _v != actor.state_version:
		return
	actor.hit_box.damage = original_damage*1.8
	actor.anim.play("attack 4")
	
func exit( _version : int) -> void:
	actor.anim.speed_scale = original_anim_speed
	actor.hit_box.damage = original_damage

func update(_delta: float) -> void:
	if spinning:
		actor.velocity.y = 0
	if actor.is_on_floor() and ! actor.anim.is_playing():
		actor.change_state("IdleState")
