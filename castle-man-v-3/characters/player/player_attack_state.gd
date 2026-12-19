#AttackState.gd
extends State

var attacked: bool = false

func can_enter(_prev_state) -> bool:
	if actor.cooldown_timer > 0 or actor.current_state_name == "AttackState":
		return false
	if actor.weapon == null or actor.interaction_overlapping:
		return false
	else:
		return true

var original_hitbox_pos

func enter(prev_state: String) -> void:
	original_hitbox_pos = actor.hit_box.position
	actor.anim.speed_scale = actor.weapon.speed
	attacked = false
	if prev_state == "RunState" and actor.weapon.running_attack != null:
		actor.change_state(actor.weapon.running_attack)
		Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
		actor.cooldown_timer = actor.combo_cooldown
		return
	
	if !actor.is_on_floor() and c.combo_count == 0:
		actor.velocity.y = -200
		
	if c.up_held: #or (c.down_held and !actor.is_on_floor()):
		if c.up_held:
			Global.animate_bouncing(actor.sprite)
			actor.anim.play("attack up")
			Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
			actor.hit_box.position = Vector2(0, -15 - actor.weapon.reach)
	else:
		if c.combo_count < actor.weapon.combo.size(): c.combo_count += 1
		else:
			c.combo_count = 0
			actor.cooldown_timer = actor.combo_cooldown
			if c.move_dir == 0:
				actor.change_state("IdleState")
			else:
				actor.change_state("WalkState")
			return
		if prev_state == "WalkState":
			actor.velocity.x = float(300*actor.direction)/(c.combo_count+1)
		elif prev_state == "IdleState":
			actor.velocity.x = float(200*actor.direction)/(c.combo_count+1)
		
		c.combo_timer = c.combo_window
		Global.animate_bouncing(actor.sprite)
		actor.anim.play("attack " + str(actor.weapon.combo.get(c.combo_count-1)))
		Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
	await actor.anim.animation_finished
	attacked = true
	if version != actor.state_version:
		return
	if !actor.is_on_floor():
		actor.change_state("FallState")
	elif c.move_dir == 0:
		actor.change_state("IdleState")
	else:
		actor.change_state("WalkState")

func exit() -> void:
	
	actor.hit_box.position = original_hitbox_pos
	actor.hit_box.get_child(0).disabled = true
	actor.anim.speed_scale = 0.5
