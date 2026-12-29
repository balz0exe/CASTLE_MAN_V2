#AttackState.gd
extends State

var attacked: bool = false
var original_speed: float

func can_enter(_prev_state) -> bool:
	if actor.cooldown_timer > 0 or actor.current_state_name == "AttackState":
		return false
	if actor.weapon == null or actor.interaction_overlapping:
		return false
	else:
		return true

var original_hitbox_pos

func enter(prev_state: String, v) -> void:
	print(str(c.combo_count))
	swung = false
	original_hitbox_pos = actor.hit_box.position
	original_speed = actor.anim.speed_scale
	actor.anim.speed_scale = actor.weapon.speed
	attacked = false
	if prev_state == "RunState" and actor.weapon.running_attack != null:
		actor.change_state(actor.weapon.running_attack)
		actor.cooldown_timer = actor.combo_cooldown
		return
	
	if !actor.is_on_floor() and !c.up_held:
		if actor.weapon.jumping_attack != null:
			actor.change_state(actor.weapon.jumping_attack)
			actor.cooldown_timer = actor.combo_cooldown
			return
		elif c.combo_count == 0:
			actor.velocity.y = -200
		
	if c.up_held: #or (c.down_held and !actor.is_on_floor()):
		if c.up_held:
			Global.animate_bouncing(actor.sprite)
			actor.anim.play("attack up")
			actor.hit_box.position = Vector2(0, -20 - actor.weapon.reach)
	else:
		if c.combo_count < actor.weapon.combo.size(): c.combo_count += 1
		else:
			c.combo_count = 0
			if c.move_dir == 0:
				actor.change_state("IdleState")
			else:
				actor.change_state("WalkState")
			return
		if prev_state == "WalkState":
			actor.velocity.x = float(300*actor.direction)/(c.combo_count+1)
		elif prev_state == "IdleState":
			actor.velocity.x = float(200*actor.direction)/(c.combo_count+1)
		
		Global.animate_bouncing(actor.sprite)
		actor.anim.play("attack " + str(actor.weapon.combo.get(c.combo_count-1)))
		move_timer = 0.05
	swung = true
	await actor.anim.animation_finished
	print(str(c.combo_count))
	if c.combo_count == actor.weapon.combo.size():
		actor.cooldown_timer = actor.combo_cooldown
	c.combo_timer = c.combo_window
	attacked = true
	if v != actor.state_version:
		return
	if !actor.is_on_floor():
		actor.change_state("FallState")
	elif c.move_dir == 0:
		actor.change_state("IdleState")
	else:
		actor.change_state("WalkState")

var move_timer: float = 0.0
var swung: bool = false

func update(delta: float) -> void:
	if move_timer > 0:
		move_timer -= delta
	elif swung:
		actor.anim.speed_scale = 2*actor.weapon.speed
		actor.velocity.x = move_toward(actor.velocity.x, 0, 10)

func exit(_v) -> void:
	actor.hit_box.position = original_hitbox_pos
	actor.hit_box.get_child(0).disabled = true
	actor.anim.speed_scale = original_speed
